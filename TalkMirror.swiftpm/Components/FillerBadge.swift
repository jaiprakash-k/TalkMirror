import SwiftUI

/// Capsule badge for filler word with count.
struct FillerBadge: View {
    let word: String
    let count: Int

    var body: some View {
        HStack(spacing: 6) {
            Text(word)
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .foregroundStyle(TM.bgPrimary)
            Text("×\(count)")
                .font(.system(.caption2, design: .monospaced, weight: .bold))
                .foregroundStyle(TM.bgPrimary.opacity(0.7))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule().fill(badgeColor)
        )
    }

    private var badgeColor: Color {
        switch count {
        case 1...2: return TM.amber
        case 3...5: return TM.coral.opacity(0.85)
        default: return TM.coral
        }
    }
}
