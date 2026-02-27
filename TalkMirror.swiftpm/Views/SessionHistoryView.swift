import SwiftUI
import Charts

/// Session history with progress chart.
struct SessionHistoryView: View {
    @ObservedObject var store: SessionStore
    let onDismiss: @MainActor () -> Void

    var body: some View {
        ZStack {
            TM.bgPrimary.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your Progress")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(TM.textPrimary)
                        Text("\(store.sessions.count) sessions recorded")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(TM.textSecondary)
                    }
                    Spacer()
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(TM.textMuted)
                    }
                }
                .padding()

                if store.sessions.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 48))
                            .foregroundStyle(TM.textMuted)
                        Text("No sessions yet")
                            .font(.system(.title3, design: .rounded, weight: .medium))
                            .foregroundStyle(TM.textSecondary)
                        Text("Complete a speech practice to see your progress here")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(TM.textMuted)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            // Score trend chart
                            if store.sessions.count > 1 {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Score Trend")
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(TM.textPrimary)

                                    Chart(Array(store.sessions.prefix(10).reversed().enumerated()), id: \.offset) { i, session in
                                        LineMark(
                                            x: .value("Session", i + 1),
                                            y: .value("Score", session.score)
                                        )
                                        .foregroundStyle(TM.teal)
                                        .lineStyle(StrokeStyle(lineWidth: 2.5))

                                        PointMark(
                                            x: .value("Session", i + 1),
                                            y: .value("Score", session.score)
                                        )
                                        .foregroundStyle(TM.teal)
                                        .symbolSize(30)

                                        AreaMark(
                                            x: .value("Session", i + 1),
                                            y: .value("Score", session.score)
                                        )
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [TM.teal.opacity(0.2), .clear],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                    }
                                    .chartYScale(domain: 0...100)
                                    .chartXAxis {
                                        AxisMarks { _ in
                                            AxisValueLabel()
                                                .foregroundStyle(TM.textMuted)
                                        }
                                    }
                                    .chartYAxis {
                                        AxisMarks { _ in
                                            AxisGridLine()
                                                .foregroundStyle(Color.white.opacity(0.05))
                                            AxisValueLabel()
                                                .foregroundStyle(TM.textMuted)
                                        }
                                    }
                                    .frame(height: 180)
                                }
                                .padding()
                                .background(TM.card())
                            }

                            // Session list
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Recent Sessions")
                                    .font(.system(.headline, design: .rounded))
                                    .foregroundStyle(TM.textPrimary)

                                ForEach(store.sessions) { session in
                                    SessionRow(session: session)
                                }
                            }
                            .padding()
                            .background(TM.card())
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 32)
                    }
                }
            }
        }
    }
}

struct SessionRow: View {
    let session: SessionSummary

    var body: some View {
        HStack(spacing: 14) {
            // Score badge
            ZStack {
                Circle()
                    .fill(scoreColor.opacity(0.15))
                    .frame(width: 44, height: 44)
                Text("\(session.score)")
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(scoreColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(session.mode ?? "Free Practice")
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(TM.textPrimary)

                HStack(spacing: 12) {
                    Label("\(Int(session.wpm)) WPM", systemImage: "speedometer")
                    Label("\(session.fillerCount) fillers", systemImage: "exclamationmark.bubble")
                }
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(TM.textMuted)
            }

            Spacer()

            Text(formatDate(session.date))
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(TM.textMuted)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(TM.bgSecondary)
        )
    }

    private var scoreColor: Color {
        switch session.score {
        case 80...100: return TM.success
        case 60..<80: return TM.amber
        default: return TM.coral
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
