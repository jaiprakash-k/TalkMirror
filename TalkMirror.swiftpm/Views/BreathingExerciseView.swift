import SwiftUI

/// Animated breathing exercise: 4-7-8 technique.
/// Inhale (4s) → Hold (7s) → Exhale (8s)
struct BreathingExerciseView: View {
    let onComplete: @MainActor () -> Void

    @State private var phase: BreathPhase = .ready
    @State private var circleScale: CGFloat = 0.4
    @State private var circleOpacity: Double = 0.6
    @State private var cyclesCompleted = 0
    @State private var countdown = 3
    @State private var isSkipped = false
    @State private var breathingTask: Task<Void, Never>? = nil

    private let totalCycles = 2

    enum BreathPhase: String {
        case ready = "Get Ready"
        case inhale = "Breathe In"
        case hold = "Hold"
        case exhale = "Breathe Out"
        case done = "You're Ready"
    }

    var body: some View {
        ZStack {
            TM.bgPrimary.ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                // Phase label
                Text(phase == .ready ? "Take a moment to breathe" : phase.rawValue)
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundStyle(TM.textPrimary)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.3), value: phase)

                // Breathing circle
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [phaseColor.opacity(0.2), .clear],
                                center: .center,
                                startRadius: 40,
                                endRadius: 120
                            )
                        )
                        .frame(width: 240, height: 240)
                        .scaleEffect(circleScale * 1.3)

                    // Main circle
                    Circle()
                        .fill(phaseColor.opacity(circleOpacity))
                        .frame(width: 180, height: 180)
                        .scaleEffect(circleScale)

                    // Inner circle
                    Circle()
                        .fill(phaseColor.opacity(0.8))
                        .frame(width: 80, height: 80)
                        .scaleEffect(circleScale * 0.8)

                    if phase == .ready {
                        Text("\(countdown)")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(TM.textPrimary)
                    }
                }
                .frame(height: 260)

                // Cycle indicator
                if phase != .ready && phase != .done {
                    HStack(spacing: 8) {
                        ForEach(0..<totalCycles, id: \.self) { i in
                            Circle()
                                .fill(i < cyclesCompleted ? TM.teal : TM.textMuted)
                                .frame(width: 8, height: 8)
                        }
                    }
                }

                Spacer()

                // Skip button
                Button("Skip") {
                    isSkipped = true
                    breathingTask?.cancel()
                    breathingTask = nil
                    onComplete()
                }
                .buttonStyle(TM.SecondaryButtonStyle())
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            startBreathingSequence()
        }
        .onDisappear {
            isSkipped = true
            breathingTask?.cancel()
            breathingTask = nil
        }
    }

    private var phaseColor: Color {
        switch phase {
        case .ready: return TM.textMuted
        case .inhale: return TM.teal
        case .hold: return TM.amber
        case .exhale: return TM.coral
        case .done: return TM.success
        }
    }

    /// Runs the entire breathing sequence (countdown + cycles) in a single
    /// structured Task so cancellation is immediate and automatic.
    @MainActor
    private func startBreathingSequence() {
        breathingTask?.cancel()
        countdown = 3
        breathingTask = Task { @MainActor in
            // --- Countdown phase ---
            while countdown > 1 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard !Task.isCancelled, !isSkipped else { return }
                countdown -= 1
            }

            // --- Breathing cycles ---
            for cycle in 0..<totalCycles {
                guard !Task.isCancelled, !isSkipped else { return }

                // Inhale — 4 seconds
                phase = .inhale
                withAnimation(.easeInOut(duration: 4.0)) {
                    circleScale = 1.0
                    circleOpacity = 0.8
                }
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                guard !Task.isCancelled, !isSkipped else { return }

                // Hold — 7 seconds
                phase = .hold
                withAnimation(.easeInOut(duration: 0.5).repeatCount(14, autoreverses: true)) {
                    circleOpacity = 0.6
                }
                try? await Task.sleep(nanoseconds: 7_000_000_000)
                guard !Task.isCancelled, !isSkipped else { return }

                // Exhale — 8 seconds
                phase = .exhale
                withAnimation(.easeInOut(duration: 8.0)) {
                    circleScale = 0.4
                    circleOpacity = 0.4
                }
                try? await Task.sleep(nanoseconds: 8_000_000_000)
                guard !Task.isCancelled, !isSkipped else { return }

                cyclesCompleted = cycle + 1
            }

            // --- Done ---
            guard !Task.isCancelled, !isSkipped else { return }
            phase = .done
            try? await Task.sleep(nanoseconds: 800_000_000)
            guard !Task.isCancelled, !isSkipped else { return }
            onComplete()
        }
    }
}

