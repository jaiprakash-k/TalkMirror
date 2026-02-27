import Foundation

/// Holds all computed metrics from a speech analysis session.
struct SpeechMetrics: Codable {
    let transcript: String
    let duration: TimeInterval
    let wordCount: Int
    let wordsPerMinute: Double
    let fillerWords: [String: Int]          // word → count
    let totalFillers: Int
    let fillerFrequency: Double             // fillers per 100 words
    let silenceGapCount: Int
    let longestPause: TimeInterval
    let waveformSamples: [Float]
    let vocalEnergy: Double                 // 0–1, variance of volume
    let wordConfidences: [WordConfidence]   // per-word clarity
    let practiceMode: String?
    let speechPrompt: String?
    let date: Date

    // Computed score 0–100
    var overallScore: Int {
        var score = 100

        // Pace penalty
        if wordsPerMinute < 100 { score -= 10 }
        if wordsPerMinute > 185 { score -= 15 }

        // Filler penalty
        if fillerFrequency > 5 { score -= Int(fillerFrequency * 2) }

        // Pause penalty
        if silenceGapCount > 4 { score -= 10 }

        // Vocal energy bonus/penalty
        if vocalEnergy < 0.1 { score -= 10 }  // monotone
        if vocalEnergy > 0.3 { score += 5 }   // dynamic

        // Confidence penalty
        let avgConfidence = wordConfidences.isEmpty ? 1.0 :
            wordConfidences.reduce(0.0) { $0 + $1.confidence } / Double(wordConfidences.count)
        if avgConfidence < 0.7 { score -= 10 }

        return max(0, min(100, score))
    }

    var paceLabel: String {
        switch wordsPerMinute {
        case ..<100: return "Too Slow"
        case 100..<130: return "Slightly Slow"
        case 130..<170: return "Ideal"
        case 170..<185: return "Slightly Fast"
        default: return "Too Fast"
        }
    }

    var fillerLabel: String {
        switch fillerFrequency {
        case ..<3:  return "Excellent"
        case 3..<7: return "Good"
        case 7..<12: return "Needs Work"
        default:    return "High"
        }
    }

    var energyLabel: String {
        switch vocalEnergy {
        case ..<0.1: return "Monotone"
        case 0.1..<0.25: return "Steady"
        case 0.25..<0.5: return "Dynamic"
        default: return "Very Expressive"
        }
    }

    var clarityScore: Double {
        guard !wordConfidences.isEmpty else { return 1.0 }
        return wordConfidences.reduce(0.0) { $0 + $1.confidence } / Double(wordConfidences.count)
    }

    static func analyze(
        transcript: String,
        wordTimeline: [(word: String, timestamp: TimeInterval)],
        duration: TimeInterval,
        waveformSamples: [Float] = [],
        vocalEnergy: Double = 0,
        wordConfidences: [WordConfidence] = [],
        practiceMode: String? = nil,
        speechPrompt: String? = nil
    ) -> SpeechMetrics {
        let words = transcript.split(separator: " ").count
        let wpm = duration > 0 ? (Double(words) / duration) * 60 : 0
        let fillers = FillerWordDetector.detect(in: transcript)

        // Group fillers by word
        var fillerMap: [String: Int] = [:]
        for filler in fillers {
            fillerMap[filler.word, default: 0] += 1
        }
        let fillerFreq = words > 0 ? (Double(fillers.count) / Double(words)) * 100 : 0

        // Detect silence gaps
        var gapCount = 0
        var longest: TimeInterval = 0
        for i in 1..<wordTimeline.count {
            let gap = wordTimeline[i].timestamp - wordTimeline[i - 1].timestamp
            if gap > 1.5 {
                gapCount += 1
                longest = max(longest, gap)
            }
        }

        return SpeechMetrics(
            transcript: transcript,
            duration: duration,
            wordCount: words,
            wordsPerMinute: wpm,
            fillerWords: fillerMap,
            totalFillers: fillers.count,
            fillerFrequency: fillerFreq,
            silenceGapCount: gapCount,
            longestPause: longest,
            waveformSamples: waveformSamples,
            vocalEnergy: vocalEnergy,
            wordConfidences: wordConfidences,
            practiceMode: practiceMode,
            speechPrompt: speechPrompt,
            date: Date()
        )
    }
}

struct WordConfidence: Codable, Identifiable {
    var id: String { "\(word)-\(position)" }
    let word: String
    let confidence: Double    // 0.0 – 1.0
    let position: Int
}

/// Summary for session history storage
struct SessionSummary: Codable, Identifiable {
    let id: String
    let date: Date
    let score: Int
    let wpm: Double
    let fillerCount: Int
    let wordCount: Int
    let duration: TimeInterval
    let mode: String?

    init(from metrics: SpeechMetrics) {
        self.id = UUID().uuidString
        self.date = metrics.date
        self.score = metrics.overallScore
        self.wpm = metrics.wordsPerMinute
        self.fillerCount = metrics.totalFillers
        self.wordCount = metrics.wordCount
        self.duration = metrics.duration
        self.mode = metrics.practiceMode
    }
}
