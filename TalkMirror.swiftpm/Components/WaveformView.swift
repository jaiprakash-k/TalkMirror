import SwiftUI

/// Waveform timeline with filler/silence markers for results.
struct WaveformView: View {
    let samples: [Float]
    let silenceGapCount: Int
    let duration: TimeInterval
    let fillerCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Waveform", systemImage: "waveform")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(TM.textPrimary)

            GeometryReader { geo in
                HStack(alignment: .center, spacing: 1.5) {
                    ForEach(Array(samples.enumerated()), id: \.offset) { i, sample in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(barColor(for: i))
                            .frame(
                                width: max(2, (geo.size.width - CGFloat(samples.count) * 1.5) / CGFloat(samples.count)),
                                height: max(3, CGFloat(sample) * 60 + 3)
                            )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 70)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(TM.bgSecondary)
            )

            // Stats
            HStack(spacing: 20) {
                HStack(spacing: 4) {
                    Circle().fill(TM.coral).frame(width: 7, height: 7)
                    Text("\(fillerCount) fillers").font(.system(.caption2, design: .rounded)).foregroundStyle(TM.textMuted)
                }
                HStack(spacing: 4) {
                    Circle().fill(TM.amber).frame(width: 7, height: 7)
                    Text("\(silenceGapCount) pauses").font(.system(.caption2, design: .rounded)).foregroundStyle(TM.textMuted)
                }
            }
        }
        .padding()
        .background(TM.card())
    }

    func barColor(for index: Int) -> Color {
        let normalizedIndex = Double(index) / Double(max(1, samples.count))
        // Gradient from teal to mint
        return Color(
            red: 0.18 + normalizedIndex * 0.24,
            green: 0.83 - normalizedIndex * 0.07,
            blue: 0.75 - normalizedIndex * 0.03
        )
    }
}

/// Live waveform during recording.
struct LiveWaveformView: View {
    let samples: [Float]

    var body: some View {
        Canvas { context, size in
            let barWidth: CGFloat = max(2, (size.width - CGFloat(samples.count) * 1.5) / CGFloat(samples.count))
            let spacing: CGFloat = 1.5
            let totalWidth = (barWidth + spacing) * CGFloat(samples.count)
            let startX = (size.width - totalWidth) / 2

            for i in 0..<samples.count {
                let x = startX + CGFloat(i) * (barWidth + spacing)
                let height = max(3, CGFloat(samples[i]) * size.height * 0.85)
                let y = (size.height - height) / 2

                let rect = CGRect(x: x, y: y, width: barWidth, height: height)
                let path = Path(roundedRect: rect, cornerRadius: barWidth / 2)

                // Teal to mint gradient per bar
                let t = Double(i) / Double(samples.count)
                let color = Color(
                    red: 0.18 + t * 0.24,
                    green: 0.83 - t * 0.07,
                    blue: 0.75 - t * 0.03
                )
                context.fill(path, with: .color(color))
            }
        }
        .frame(height: 100)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(TM.bgCard)
        )
    }
}
