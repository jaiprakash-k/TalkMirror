import Foundation
@preconcurrency import Speech
@preconcurrency import AVFoundation
import Combine
#if canImport(UIKit)
import UIKit
#endif

/// Speech analyzer — NOT @MainActor so audio callbacks work without isolation crashes.
/// All @Published updates are dispatched to main thread via DispatchQueue.main.async.
class SpeechAnalyzer: ObservableObject, @unchecked Sendable {

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    @Published var liveTranscript: String = ""
    @Published var waveformSamples: [Float] = Array(repeating: 0.05, count: 80)
    @Published var isRecording = false
    @Published var elapsedSeconds: Int = 0
    @Published var permissionGranted = false
    @Published var liveFillerCount: Int = 0

    // Session context
    @Published var practiceMode: String?
    @Published var speechPrompt: String?

    // Optional time limit (in seconds) and callback when reached
    @Published var timeLimit: Int?
    var onTimeLimitReached: (() -> Void)?

    var wordTimeline: [(word: String, timestamp: TimeInterval)] = []
    var wordConfidences: [WordConfidence] = []

    private var recordingTimer: Timer?
    private var allWaveformSamples: [Float] = []
    private var rollingBuffer: [[Float]] = []
    private var volumeSamples: [Float] = []
    private var isStopping = false

    // Accumulates transcript across recognition resets
    private var accumulatedTranscript = ""
    private var accumulatedTimeline: [(word: String, timestamp: TimeInterval)] = []
    private var accumulatedConfidences: [WordConfidence] = []
    private var peakWordCount = 0
    private var isRestartingRecognition = false

    #if canImport(UIKit)
    private var hapticGenerator: UIImpactFeedbackGenerator?
    #endif
    private var lastFillerCount = 0
    private var didNotifyTimeLimit = false

    func requestPermissions() async {
        do {
            let currentStatus = SFSpeechRecognizer.authorizationStatus()
            let isSpeechAuthorized: Bool

            if currentStatus == .authorized {
                isSpeechAuthorized = true
            } else if currentStatus == .notDetermined {
                let status = await withCheckedContinuation { continuation in
                    SFSpeechRecognizer.requestAuthorization { s in
                        continuation.resume(returning: s)
                    }
                }
                isSpeechAuthorized = (status == .authorized)
            } else {
                isSpeechAuthorized = false
            }

            guard isSpeechAuthorized else { return }

            #if os(iOS)
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

            if await AVAudioApplication.requestRecordPermission() {
                await MainActor.run { permissionGranted = true }
            }
            #endif
        } catch {
            print("Permission request error: \(error)")
        }
    }

    func startRecording() throws {

        forceCleanUp()

        guard permissionGranted else {
            throw NSError(
                domain: "SpeechAnalyzer",
                code: 1001,
                userInfo: [NSLocalizedDescriptionKey: "Microphone and Speech permissions not granted."]
            )
        }

        isStopping = false
        liveTranscript = ""
        wordTimeline = []
        wordConfidences = []
        waveformSamples = Array(repeating: 0.05, count: 80)
        allWaveformSamples = []
        rollingBuffer = []
        volumeSamples = []
        elapsedSeconds = 0
        liveFillerCount = 0
        lastFillerCount = 0
        didNotifyTimeLimit = false
        accumulatedTranscript = ""
        accumulatedTimeline = []
        accumulatedConfidences = []
        peakWordCount = 0

        #if os(iOS)
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        #endif

        audioEngine.inputNode.removeTap(onBus: 0)

        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            throw NSError(
                domain: "SpeechAnalyzer",
                code: 1002,
                userInfo: [NSLocalizedDescriptionKey: "Speech recognizer not available."]
            )
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        guard format.sampleRate > 0, format.channelCount > 0 else {
            throw NSError(
                domain: "SpeechAnalyzer",
                code: 1003,
                userInfo: [NSLocalizedDescriptionKey: "Audio hardware is not available (sample rate is 0)."]
            )
        }

        // Audio tap callback — runs on audio render thread
        // Reads self.recognitionRequest dynamically so it feeds the latest request
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] (buffer, _) in
            guard let self = self, !self.isStopping else { return }

            // Append to current recognition request (may be replaced on restart)
            self.recognitionRequest?.append(buffer)

            // Extract waveform data on audio thread
            guard let channelData = buffer.floatChannelData?[0] else { return }
            let frameLength = Int(buffer.frameLength)
            guard frameLength > 0 else { return }

            let sampleCount = 80
            let strideVal = max(1, frameLength / sampleCount)
            var samples: [Float] = []
            var idx = 0
            while idx < frameLength && samples.count < sampleCount {
                samples.append(abs(channelData[idx]))
                idx += strideVal
            }
            while samples.count < sampleCount { samples.append(0.05) }

            var rms: Float = 0
            for k in 0..<frameLength { rms += channelData[k] * channelData[k] }
            rms = sqrt(rms / Float(frameLength))

            DispatchQueue.main.async { [weak self] in
                self?.processExtractedAudio(samples: samples, rms: rms)
            }
        }

        audioEngine.prepare()
        try audioEngine.start()
        isRecording = true

        #if canImport(UIKit)
        Task { @MainActor in
            if self.hapticGenerator == nil {
                self.hapticGenerator = UIImpactFeedbackGenerator(style: .medium)
            }
            self.hapticGenerator?.prepare()
        }
        #endif

        recordingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, self.isRecording else { return }
            self.elapsedSeconds += 1
            if let limit = self.timeLimit, self.elapsedSeconds >= limit, !self.didNotifyTimeLimit {
                self.didNotifyTimeLimit = true
                self.onTimeLimitReached?()
            }
        }

        // Start the first recognition task
        startRecognitionTask()
    }

    /// Starts (or restarts) a speech recognition task.
    /// When the task ends (final result or error), it saves accumulated transcript
    /// and automatically starts a new task to continue capturing speech.
    private func startRecognitionTask() {
        guard let recognizer = speechRecognizer, recognizer.isAvailable,
              !isStopping, isRecording else { return }

        // Create a fresh recognition request
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        recognitionRequest = request

        isRestartingRecognition = false

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }

            if let result = result {
                // Extract data on callback thread
                let transcript = result.bestTranscription.formattedString
                let isFinal = result.isFinal
                let segments: [(String, TimeInterval, Float)] =
                    result.bestTranscription.segments.map {
                        ($0.substring, $0.timestamp, $0.confidence)
                    }

                DispatchQueue.main.async { [weak self] in
                    guard let self = self, !self.isStopping else { return }

                    // Build full transcript: accumulated + current session
                    if self.accumulatedTranscript.isEmpty {
                        self.liveTranscript = transcript
                    } else {
                        self.liveTranscript = self.accumulatedTranscript + " " + transcript
                    }

                    // Build full timeline with offset
                    let timeOffset = self.accumulatedTimeline.last?.timestamp ?? 0
                    let currentTimeline = segments.map {
                        (word: $0.0, timestamp: $0.1 + timeOffset)
                    }
                    self.wordTimeline = self.accumulatedTimeline + currentTimeline

                    // Build full confidences with position offset
                    let posOffset = self.accumulatedConfidences.count
                    let currentConfidences = segments.enumerated().map { i, seg in
                        WordConfidence(word: seg.0, confidence: Double(seg.2), position: i + posOffset)
                    }
                    self.wordConfidences = self.accumulatedConfidences + currentConfidences

                    let fillers = FillerWordDetector.detect(in: self.liveTranscript)

                    if fillers.count > self.lastFillerCount {
                        #if canImport(UIKit)
                        self.hapticGenerator?.impactOccurred()
                        self.hapticGenerator?.prepare()
                        #endif
                    }

                    self.lastFillerCount = fillers.count
                    self.liveFillerCount = fillers.count

                    // When this task finishes, save and restart (only once)
                    if isFinal && !self.isRestartingRecognition {
                        self.isRestartingRecognition = true
                        self.saveAndRestartRecognition()
                    }
                }
            }

            // If error occurred (task timed out) and we haven't restarted yet
            if error != nil && !self.isRestartingRecognition {
                self.isRestartingRecognition = true
                DispatchQueue.main.async { [weak self] in
                    self?.saveAndRestartRecognition()
                }
            }
        }
    }

    /// Saves current transcript into accumulated storage and restarts recognition.
    private func saveAndRestartRecognition() {
        guard !isStopping, isRecording else { return }

        // Save current full transcript as the new accumulated base
        accumulatedTranscript = liveTranscript
        accumulatedTimeline = wordTimeline
        accumulatedConfidences = wordConfidences

        // Don't cancel the old task — it already ended naturally.
        // Just nil out the references and start fresh.
        recognitionTask = nil
        recognitionRequest = nil

        // Start fresh recognition task — audio engine stays running
        startRecognitionTask()
    }

    func stopRecording() -> SpeechMetrics {

        guard !isStopping else {
            return generateMetrics()
        }

        isStopping = true
        isRecording = false

        recordingTimer?.invalidate()
        recordingTimer = nil

        let inputNode = audioEngine.inputNode
        inputNode.removeTap(onBus: 0)

        if audioEngine.isRunning {
            audioEngine.stop()
        }

        recognitionRequest?.endAudio()
        recognitionTask?.cancel()

        recognitionTask = nil
        recognitionRequest = nil

        return generateMetrics()
    }

    private func generateMetrics() -> SpeechMetrics {
        SpeechMetrics.analyze(
            transcript: liveTranscript,
            wordTimeline: wordTimeline,
            duration: TimeInterval(elapsedSeconds),
            waveformSamples: normalizedAllSamples(),
            vocalEnergy: computeVocalEnergy(),
            wordConfidences: wordConfidences,
            practiceMode: practiceMode,
            speechPrompt: speechPrompt
        )
    }

    private func forceCleanUp() {
        isStopping = true
        isRecording = false
        didNotifyTimeLimit = false

        recordingTimer?.invalidate()
        recordingTimer = nil

        audioEngine.inputNode.removeTap(onBus: 0)
        if audioEngine.isRunning { audioEngine.stop() }

        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest?.endAudio()
        recognitionRequest = nil
    }

    private func processExtractedAudio(samples: [Float], rms: Float) {
        guard !isStopping else { return }

        let sampleCount = 80

        rollingBuffer.append(samples)
        if rollingBuffer.count > 5 { rollingBuffer.removeFirst() }

        var smoothed = [Float](repeating: 0, count: sampleCount)
        for frame in rollingBuffer {
            for j in 0..<sampleCount { smoothed[j] += frame[j] }
        }
        let divisor = Float(rollingBuffer.count)
        smoothed = smoothed.map { min(1.0, ($0 / divisor) * 3.0 + 0.05) }

        waveformSamples = smoothed
        allWaveformSamples.append(rms)
        volumeSamples.append(rms)
    }

    private func computeVocalEnergy() -> Double {
        guard volumeSamples.count > 1 else { return 0 }
        let mean = volumeSamples.reduce(0, +) / Float(volumeSamples.count)
        let variance = volumeSamples.reduce(0) {
            $0 + ($1 - mean) * ($1 - mean)
        } / Float(volumeSamples.count)
        return Double(min(1.0, sqrt(variance) * 10))
    }

    private func normalizedAllSamples() -> [Float] {
        let targetCount = 80
        guard !allWaveformSamples.isEmpty else {
            return Array(repeating: 0.05, count: targetCount)
        }
        let strideVal = max(1, allWaveformSamples.count / targetCount)
        var result: [Float] = []
        var i = 0
        while i < allWaveformSamples.count && result.count < targetCount {
            result.append(allWaveformSamples[i])
            i += strideVal
        }
        while result.count < targetCount { result.append(0.05) }
        let maxVal = result.max() ?? 1.0
        if maxVal > 0 { result = result.map { min(1.0, $0 / maxVal) } }
        return result
    }
}

