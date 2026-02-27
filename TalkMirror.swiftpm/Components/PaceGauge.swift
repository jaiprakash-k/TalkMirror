import SwiftUI

/// Animated semicircular WPM gauge with color zones.
struct PaceGauge: View {
    let wordsPerMinute: Double
    let label: String
    @State private var animatedProgress: Double = 0

    private var progress: Double {
        let clamped = min(max(wordsPerMinute, 60), 220)
        return (clamped - 60) / 160
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                SemiCircle()
                    .stroke(TM.bgSecondary, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .frame(width: 140, height: 70)

                SemiCircle()
                    .trim(from: 0, to: animatedProgress)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [TM.coral, TM.amber, TM.teal, TM.amber, TM.coral]),
                            center: .bottom,
                            startAngle: .degrees(180),
                            endAngle: .degrees(360)
                        ),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 140, height: 70)

                VStack(spacing: 2) {
                    Spacer()
                    Text("\(Int(wordsPerMinute))")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(TM.textPrimary)
                    Text("WPM")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(TM.textSecondary)
                }
                .frame(height: 70)
            }
            .frame(height: 80)

            Text(label)
                .font(.system(.caption, design: .rounded, weight: .medium))
                .foregroundStyle(labelColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(labelColor.opacity(0.12)))
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
                animatedProgress = progress
            }
        }
    }

    private var labelColor: Color {
        switch wordsPerMinute {
        case 130..<170: return TM.teal
        case 100..<130, 170..<185: return TM.amber
        default: return TM.coral
        }
    }
}

struct SemiCircle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(center: CGPoint(x: rect.midX, y: rect.maxY), radius: rect.width / 2, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        return path
    }
}
