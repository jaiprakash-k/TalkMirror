import SwiftUI

/// Vocal energy visualization — monotone vs dynamic indicator.
struct VocalEnergyView: View {
    let energy: Double  // 0–1
    let label: String
    @State private var animatedEnergy: Double = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Vocal Energy", systemImage: "waveform.badge.magnifyingglass")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(TM.textPrimary)

            HStack(spacing: 16) {
                // Energy bar visualization
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        // Background
                        RoundedRectangle(cornerRadius: 8)
                            .fill(TM.bgSecondary)

                        // Filled portion
                        RoundedRectangle(cornerRadius: 8)
                            .fill(energyGradient)
                            .frame(width: geo.size.width * CGFloat(animatedEnergy))

                        // Level markers
                        HStack {
                            ForEach(0..<4, id: \.self) { i in
                                if i > 0 { Spacer() }
                                Rectangle()
                                    .fill(Color.white.opacity(0.1))
                                    .frame(width: 1)
                            }
                        }
                    }
                }
                .frame(height: 28)

                // Label
                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "%.0f%%", energy * 100))
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .foregroundStyle(energyColor)
                    Text(label)
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(TM.textSecondary)
                }
                .frame(width: 80)
            }

            // Energy scale labels
            HStack {
                Text("Monotone")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(TM.textMuted)
                Spacer()
                Text("Dynamic")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(TM.textMuted)
            }
        }
        .padding()
        .background(TM.card())
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
                animatedEnergy = energy
            }
        }
    }

    private var energyColor: Color {
        switch energy {
        case ..<0.15: return TM.coral
        case 0.15..<0.35: return TM.amber
        default: return TM.teal
        }
    }

    private var energyGradient: LinearGradient {
        LinearGradient(
            colors: [energyColor.opacity(0.8), energyColor],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
