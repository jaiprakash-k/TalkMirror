import SwiftUI
import Charts

/// Full results dashboard.
struct ResultsView: View {
    let metrics: SpeechMetrics
    let onTryAgain: @MainActor () -> Void
    let onHistory: @MainActor () -> Void

    var body: some View {
        ZStack {
            TM.bgPrimary.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header
                    Text("Your Results")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(TM.textPrimary)
                        .padding(.top, 8)

                    // Score
                    ScoreRingView(score: metrics.overallScore)
                        .padding(.vertical, 4)

                    // Pace gauge
                    VStack(spacing: 8) {
                        Label("Speaking Pace", systemImage: "speedometer")
                            .font(.system(.headline, design: .rounded))
                            .foregroundStyle(TM.textPrimary)
                        PaceGauge(wordsPerMinute: metrics.wordsPerMinute, label: metrics.paceLabel)
                    }
                    .padding()
                    .background(TM.card())

                    // Waveform
                    WaveformView(
                        samples: metrics.waveformSamples,
                        silenceGapCount: metrics.silenceGapCount,
                        duration: metrics.duration,
                        fillerCount: metrics.totalFillers
                    )

                    // Metrics row
                    HStack(spacing: 10) {
                        MetricCard(
                            icon: "speedometer",
                            value: "\(Int(metrics.wordsPerMinute))",
                            unit: "WPM",
                            label: metrics.paceLabel,
                            color: paceColor
                        )
                        MetricCard(
                            icon: "exclamationmark.bubble.fill",
                            value: "\(metrics.totalFillers)",
                            unit: "fillers",
                            label: metrics.fillerLabel,
                            color: fillerColor
                        )
                        MetricCard(
                            icon: "pause.circle.fill",
                            value: "\(metrics.silenceGapCount)",
                            unit: "pauses",
                            label: pauseLabel,
                            color: TM.amber
                        )
                    }

                    // Vocal energy
                    VocalEnergyView(
                        energy: metrics.vocalEnergy,
                        label: metrics.energyLabel
                    )

                    // Word clarity
                    WordConfidenceView(
                        wordConfidences: metrics.wordConfidences,
                        clarityScore: metrics.clarityScore
                    )

                    // Filler breakdown
                    FillerBreakdownView(fillerWords: metrics.fillerWords)

                    // Transcript
                    TranscriptView(transcript: metrics.transcript)

                    // Tips
                    ImprovementTipsView(metrics: metrics)

                    // Actions
                    VStack(spacing: 12) {
                        Button(action: onTryAgain) {
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.counterclockwise")
                                Text("Try Again")
                            }
                        }
                        .buttonStyle(TM.PrimaryButtonStyle())

                        Button(action: onHistory) {
                            HStack(spacing: 6) {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                Text("View Progress")
                            }
                        }
                        .buttonStyle(TM.SecondaryButtonStyle())
                    }
                    .padding(.vertical, 12)

                    // Duration
                    Text("Duration: \(formatDuration(metrics.duration)) • \(metrics.wordCount) words")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(TM.textMuted)
                        .padding(.bottom, 32)
                }
                .padding(.horizontal)
            }
        }
    }

    // MARK: - Computed

    private var paceColor: Color {
        switch metrics.wordsPerMinute {
        case 130..<170: return TM.teal
        case 100..<130, 170..<185: return TM.amber
        default: return TM.coral
        }
    }

    private var fillerColor: Color {
        switch metrics.fillerFrequency {
        case ..<3: return TM.teal
        case 3..<7: return TM.amber
        default: return TM.coral
        }
    }

    private var pauseLabel: String {
        switch metrics.silenceGapCount {
        case 0: return "None"
        case 1...2: return "Good"
        case 3...4: return "Some"
        default: return "Many"
        }
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let mins = Int(duration) / 60
        let secs = Int(duration) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}
