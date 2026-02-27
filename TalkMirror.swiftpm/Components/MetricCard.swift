import SwiftUI

/// Metric card with icon, value, unit, and label.
struct MetricCard: View {
    let icon: String
    let value: String
    let unit: String
    let label: String
    let color: Color

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)

            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(TM.textPrimary)

            Text(unit)
                .font(.system(.caption2, design: .rounded))
                .foregroundStyle(TM.textSecondary)

            Text(label)
                .font(.system(.caption, design: .rounded, weight: .medium))
                .foregroundStyle(color)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(
                    Capsule().fill(color.opacity(0.12))
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(TM.card())
    }
}
