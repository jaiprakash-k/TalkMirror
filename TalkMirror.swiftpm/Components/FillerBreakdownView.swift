import SwiftUI
import Charts

/// Filler word bar chart with badges.
struct FillerBreakdownView: View {
    let fillerWords: [String: Int]

    private var grouped: [(word: String, count: Int)] {
        fillerWords.map { (word: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Filler Breakdown", systemImage: "chart.bar.fill")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(TM.textPrimary)

            if grouped.isEmpty {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(TM.teal)
                    Text("No filler words detected!")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(TM.textSecondary)
                }
                .padding()
            } else {
                Chart(grouped, id: \.word) { item in
                    BarMark(
                        x: .value("Count", item.count),
                        y: .value("Word", item.word)
                    )
                    .foregroundStyle(TM.coralGradient)
                    .cornerRadius(4)
                    .annotation(position: .trailing, alignment: .leading, spacing: 4) {
                        Text("\(item.count)")
                            .font(.system(.caption, design: .monospaced, weight: .bold))
                            .foregroundStyle(TM.coral)
                    }
                }
                .chartXAxis(.hidden)
                .chartYAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(TM.textSecondary)
                    }
                }
                .frame(height: CGFloat(grouped.count) * 36 + 20)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(grouped, id: \.word) { item in
                            FillerBadge(word: item.word, count: item.count)
                        }
                    }
                }
            }
        }
        .padding()
        .background(TM.card())
    }
}
