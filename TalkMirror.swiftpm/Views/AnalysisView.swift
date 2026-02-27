import SwiftUI

/// Animated "Analyzing..." transition.
struct AnalysisView: View {
    let onComplete: @MainActor () -> Void

    @State private var progress: CGFloat = 0
    @State private var ringScale: CGFloat = 0.8
    @State private var ringOpacity: Double = 0
    @State private var statusIndex: Int = 0
    @State private var pulsePhase: CGFloat = 0
    @State private var analysisTask: Task<Void, Never>? = nil

    private let statuses = [
        "Analyzing your speech...",
        "Detecting filler words...",
        "Measuring vocal energy...",
        "Generating insights..."
    ]

    var body: some View {
        ZStack {
            TM.bgPrimary.ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                ZStack {
                    Circle()
                        .stroke(TM.teal.opacity(0.15), lineWidth: 2)
                        .frame(width: 160, height: 160)
                        .scaleEffect(1 + pulsePhase * 0.3)
                        .opacity(Double(1 - pulsePhase))

                    Circle()
                        .stroke(TM.teal.opacity(0.2), lineWidth: 2)
                        .frame(width: 120, height: 120)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(TM.tealGradient, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))

                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 30))
                        .foregroundStyle(TM.teal)
                }
                .scaleEffect(ringScale)
                .opacity(ringOpacity)

                VStack(spacing: 8) {
                    Text(statuses[statusIndex])
                        .font(.system(.title3, design: .rounded, weight: .medium))
                        .foregroundStyle(TM.textPrimary)
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.3), value: statusIndex)

                    HStack(spacing: 6) {
                        ForEach(0..<4, id: \.self) { i in
                            Circle()
                                .fill(i <= statusIndex ? TM.teal : TM.textMuted)
                                .frame(width: 6, height: 6)
                        }
                    }
                }

                Spacer()
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                ringScale = 1.0
                ringOpacity = 1.0
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false)) {
                pulsePhase = 1
            }
            withAnimation(.easeInOut(duration: 2.0)) {
                progress = 1.0
            }

            analysisTask = Task { @MainActor in
                while statusIndex < statuses.count - 1 {
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    guard !Task.isCancelled else { return }
                    statusIndex += 1
                }
                // Final small delay to let the last status settle before completion
                try? await Task.sleep(nanoseconds: 300_000_000)
                guard !Task.isCancelled else { return }
                onComplete()
            }
        }
        .onDisappear {
            analysisTask?.cancel()
            analysisTask = nil
        }
    }
}
