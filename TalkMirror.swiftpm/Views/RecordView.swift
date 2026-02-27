import SwiftUI

/// Live recording screen with waveform, transcript, timer, and filler counter.
struct RecordView: View {
    @ObservedObject var analyzer: SpeechAnalyzer
    let mode: PracticeMode
    let prompt: String?
    let onStop: @MainActor () -> Void

    @State private var pulseScale: CGFloat = 1.0
    @State private var ringRotation: Double = 0

    var body: some View {
        ZStack {
            TM.bgPrimary.ignoresSafeArea()

            VStack(spacing: 20) {
                // Top bar
                HStack {
                    // Recording indicator
                    HStack(spacing: 8) {
                        Circle()
                            .fill(TM.coral)
                            .frame(width: 10, height: 10)
                            .scaleEffect(pulseScale)
                        Text("Recording")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .foregroundStyle(TM.coral)
                    }

                    Spacer()

                    // Timer / countdown
                    HStack(spacing: 6) {
                        if let limit = mode.duration {
                            let remaining = max(0, limit - analyzer.elapsedSeconds)
                            Image(systemName: "timer")
                                .foregroundStyle(remaining < 10 ? TM.coral : TM.textSecondary)
                            Text(formatTime(remaining))
                                .foregroundStyle(remaining < 10 ? TM.coral : TM.textPrimary)
                        } else {
                            Image(systemName: "clock")
                                .foregroundStyle(TM.textSecondary)
                            Text(formatTime(analyzer.elapsedSeconds))
                                .foregroundStyle(TM.textPrimary)
                        }
                    }
                    .font(.system(.subheadline, design: .monospaced, weight: .bold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Capsule().fill(TM.bgCard)
                    )
                }
                .padding(.horizontal)

                // Prompt (if any)
                if let prompt = prompt {
                    Text("\"\(prompt)\"")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(TM.textSecondary)
                        .italic()
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 24)
                }

                Spacer()

                // Waveform area
                VStack(spacing: 16) {
                    ZStack {
                        // Rotating ring
                        Circle()
                            .strokeBorder(
                                AngularGradient(
                                    gradient: Gradient(colors: [
                                        TM.teal.opacity(0),
                                        TM.teal.opacity(0.7),
                                        TM.mint
                                    ]),
                                    center: .center,
                                    startAngle: .degrees(ringRotation),
                                    endAngle: .degrees(ringRotation + 270)
                                ),
                                lineWidth: 3
                            )
                            .frame(width: 200, height: 200)

                        LiveWaveformView(samples: analyzer.waveformSamples)
                            .frame(width: 160, height: 80)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Text("Speak naturally...")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(TM.textMuted)
                }

                Spacer()

                // Live filler counter
                if analyzer.liveFillerCount > 0 {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.bubble.fill")
                            .foregroundStyle(TM.coral)
                        Text("\(analyzer.liveFillerCount) filler\(analyzer.liveFillerCount == 1 ? "" : "s") detected")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundStyle(TM.coral)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule().fill(TM.coral.opacity(0.1))
                    )
                }

                // Live transcript
                VStack(alignment: .leading, spacing: 6) {
                    Label("Live Transcript", systemImage: "text.cursor")
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundStyle(TM.textMuted)

                    ScrollView {
                        ScrollViewReader { proxy in
                            VStack(alignment: .leading) {
                                Text(analyzer.liveTranscript.isEmpty ? "Listening..." : analyzer.liveTranscript)
                                    .font(.system(.body, design: .rounded))
                                    .foregroundStyle(analyzer.liveTranscript.isEmpty ? TM.textMuted : TM.textPrimary.opacity(0.85))
                                    .lineSpacing(4)
                                    .id("transcript")
                            }
                            .onChange(of: analyzer.liveTranscript) { _, _ in
                                withAnimation {
                                    proxy.scrollTo("transcript", anchor: .bottom)
                                }
                            }
                        }
                    }
                    .frame(maxHeight: 100)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(TM.bgCard)
                    )
                }
                .padding(.horizontal)

                // Stop button
                Button(action: onStop) {
                    HStack(spacing: 8) {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 14, weight: .bold))
                        Text("Stop Recording")
                    }
                }
                .buttonStyle(TM.PrimaryButtonStyle(color: TM.coral))
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                pulseScale = 1.3
            }
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                ringRotation = 360
            }
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
