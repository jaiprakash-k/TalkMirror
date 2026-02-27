import SwiftUI

/// Practice mode selection — Elevator Pitch, Quick Talk, Presentation, or Free.
struct PracticeModeSelector: View {
    let onSelect: @MainActor (PracticeMode) -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            TM.bgPrimary.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                VStack(spacing: 8) {
                    Text("Choose Your Mode")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(TM.textPrimary)
                    Text("Pick a format that fits your practice goal")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(TM.textSecondary)
                }

                VStack(spacing: 14) {
                    ForEach(PracticeMode.allCases) { mode in
                        Button { onSelect(mode) } label: {
                            HStack(spacing: 16) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(mode.color.opacity(0.15))
                                        .frame(width: 50, height: 50)
                                    Image(systemName: mode.icon)
                                        .font(.system(size: 22))
                                        .foregroundStyle(mode.color)
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(mode.title)
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(TM.textPrimary)
                                    Text(mode.subtitle)
                                        .font(.system(.caption, design: .rounded))
                                        .foregroundStyle(TM.textSecondary)
                                }

                                Spacer()

                                if let time = mode.timeLabel {
                                    Text(time)
                                        .font(.system(.caption, design: .monospaced, weight: .bold))
                                        .foregroundStyle(mode.color)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(
                                            Capsule().fill(mode.color.opacity(0.12))
                                        )
                                }

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(TM.textMuted)
                            }
                            .padding(16)
                            .background(TM.card())
                        }
                        .offset(y: appeared ? 0 : 20)
                        .opacity(appeared ? 1 : 0)
                    }
                }
                .padding(.horizontal)

                Spacer()
                Spacer()
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appeared = true
            }
        }
    }
}

enum PracticeMode: String, CaseIterable, Identifiable {
    case elevator = "elevator"
    case quickTalk = "quick"
    case presentation = "presentation"
    case free = "free"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .elevator: return "Elevator Pitch"
        case .quickTalk: return "Quick Talk"
        case .presentation: return "Presentation"
        case .free: return "Free Practice"
        }
    }

    var subtitle: String {
        switch self {
        case .elevator: return "Short & punchy — sell your idea"
        case .quickTalk: return "Casual speaking practice"
        case .presentation: return "Extended delivery & pacing"
        case .free: return "No time limit — speak freely"
        }
    }

    var icon: String {
        switch self {
        case .elevator: return "bolt.fill"
        case .quickTalk: return "bubble.left.and.bubble.right.fill"
        case .presentation: return "person.wave.2.fill"
        case .free: return "infinity"
        }
    }

    var color: Color {
        switch self {
        case .elevator: return TM.amber
        case .quickTalk: return TM.teal
        case .presentation: return TM.coral
        case .free: return TM.mint
        }
    }

    /// Duration in seconds, nil for free mode
    var duration: Int? {
        switch self {
        case .elevator: return 30
        case .quickTalk: return 60
        case .presentation: return 120
        case .free: return nil
        }
    }

    var timeLabel: String? {
        switch self {
        case .elevator: return "0:30"
        case .quickTalk: return "1:00"
        case .presentation: return "2:00"
        case .free: return nil
        }
    }
}
