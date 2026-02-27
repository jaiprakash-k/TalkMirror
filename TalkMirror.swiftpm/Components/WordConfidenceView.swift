import SwiftUI

/// Per-word clarity display — words colored by recognition confidence.
struct WordConfidenceView: View {
    let wordConfidences: [WordConfidence]
    let clarityScore: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Word Clarity", systemImage: "textformat.abc")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(TM.textPrimary)

                Spacer()

                Text(String(format: "%.0f%%", clarityScore * 100))
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .foregroundStyle(clarityColor)
            }

            if wordConfidences.isEmpty {
                Text("No confidence data available")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(TM.textMuted)
                    .padding()
            } else {
                // Colored word flow
                FlowLayout(spacing: 4) {
                    ForEach(wordConfidences) { wc in
                        Text(wc.word)
                            .font(.system(.subheadline, design: .rounded, weight: wc.confidence < 0.5 ? .bold : .regular))
                            .foregroundStyle(colorFor(confidence: wc.confidence))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(colorFor(confidence: wc.confidence).opacity(wc.confidence < 0.5 ? 0.12 : 0.05))
                            )
                    }
                }

                // Legend
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Circle().fill(TM.teal).frame(width: 6, height: 6)
                        Text("Clear").font(.system(.caption2, design: .rounded)).foregroundStyle(TM.textMuted)
                    }
                    HStack(spacing: 4) {
                        Circle().fill(TM.amber).frame(width: 6, height: 6)
                        Text("Okay").font(.system(.caption2, design: .rounded)).foregroundStyle(TM.textMuted)
                    }
                    HStack(spacing: 4) {
                        Circle().fill(TM.coral).frame(width: 6, height: 6)
                        Text("Unclear").font(.system(.caption2, design: .rounded)).foregroundStyle(TM.textMuted)
                    }
                }
            }
        }
        .padding()
        .background(TM.card())
    }

    private func colorFor(confidence: Double) -> Color {
        switch confidence {
        case 0.8...1.0: return TM.teal
        case 0.5..<0.8: return TM.amber
        default: return TM.coral
        }
    }

    private var clarityColor: Color {
        switch clarityScore {
        case 0.8...1.0: return TM.teal
        case 0.6..<0.8: return TM.amber
        default: return TM.coral
        }
    }
}

/// Simple flow layout for wrapping words.
struct FlowLayout: Layout {
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        for (index, subview) in subviews.enumerated() {
            if index < result.positions.count {
                let pos = result.positions[index]
                subview.place(at: CGPoint(x: bounds.minX + pos.x, y: bounds.minY + pos.y), proposal: .unspecified)
            }
        }
    }

    private func computeLayout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }

        return (CGSize(width: maxX, height: y + rowHeight), positions)
    }
}
