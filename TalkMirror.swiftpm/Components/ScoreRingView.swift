import SwiftUI

/// Animated circular score ring with gradient stroke.
struct ScoreRingView: View {
    let score: Int
    @State private var animatedProgress: Double = 0

    private var progress: Double { Double(score) / 100.0 }

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(TM.bgSecondary, lineWidth: 14)
                    .frame(width: 140, height: 140)

                Circle()
                    .trim(from: 0, to: animatedProgress)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: scoreColors),
                            center: .center,
                            startAngle: .degrees(-90),
                            endAngle: .degrees(270)
                        ),
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))

                Circle()
                    .trim(from: 0, to: animatedProgress)
                    .stroke(scoreColors.last ?? TM.teal, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))
                    .blur(radius: 8)
                    .opacity(0.3)

                VStack(spacing: 2) {
                    Text("\(score)")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(TM.textPrimary)
                    Text("out of 100")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(TM.textSecondary)
                }
            }

            Text(scoreGrade)
                .font(.system(.headline, design: .rounded, weight: .semibold))
                .foregroundStyle(mainColor)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2).delay(0.2)) {
                animatedProgress = progress
            }
        }
    }

    private var scoreColors: [Color] {
        switch score {
        case 80...100: return [TM.teal, TM.mint]
        case 60..<80:  return [TM.amber, TM.teal]
        case 40..<60:  return [TM.coral, TM.amber]
        default:       return [TM.coral, TM.coral]
        }
    }

    private var mainColor: Color {
        switch score {
        case 80...100: return TM.teal
        case 60..<80:  return TM.amber
        default:       return TM.coral
        }
    }

    private var scoreGrade: String {
        switch score {
        case 90...100: return "Outstanding!"
        case 80..<90:  return "Great Job!"
        case 70..<80:  return "Good"
        case 60..<70:  return "Getting There"
        case 50..<60:  return "Needs Practice"
        default:       return "Keep Practicing"
        }
    }
}
