import SwiftUI

/// Animated onboarding with warm, handcrafted aesthetic.
struct OnboardingView: View {
    let onStart: @MainActor () -> Void

    @State private var titleOpacity: Double = 0
    @State private var titleOffset: CGFloat = 20
    @State private var featuresOpacity: Double = 0
    @State private var buttonOpacity: Double = 0
    @State private var buttonScale: CGFloat = 0.85
    @State private var breathePhase: CGFloat = 0

    var body: some View {
        ZStack {
            TM.bgPrimary.ignoresSafeArea()

            // Organic background shapes
            GeometryReader { geo in
                Circle()
                    .fill(TM.teal.opacity(0.04))
                    .frame(width: 300, height: 300)
                    .offset(x: -80, y: -40)
                    .blur(radius: 60)

                Circle()
                    .fill(TM.coral.opacity(0.03))
                    .frame(width: 250, height: 250)
                    .offset(x: geo.size.width - 100, y: geo.size.height - 200)
                    .blur(radius: 50)

                Circle()
                    .fill(TM.amber.opacity(0.03))
                    .frame(width: 200, height: 200)
                    .offset(x: 40, y: geo.size.height - 350)
                    .blur(radius: 40)
            }

            VStack(spacing: 0) {
                Spacer()

                // Icon
                ZStack {
                    Circle()
                        .fill(TM.teal.opacity(0.08))
                        .frame(width: 120, height: 120)
                        .scaleEffect(1 + breathePhase * 0.08)

                    Circle()
                        .fill(TM.teal.opacity(0.04))
                        .frame(width: 160, height: 160)
                        .scaleEffect(1 + breathePhase * 0.12)

                    Image(systemName: "mic.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(TM.teal)
                }
                .padding(.bottom, 28)

                // Title
                VStack(spacing: 6) {
                    Text("TalkMirror")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(TM.textPrimary)

                    Text("Your Speech Coach")
                        .font(.system(.title3, design: .rounded, weight: .medium))
                        .foregroundStyle(TM.textSecondary)
                }
                .offset(y: titleOffset)
                .opacity(titleOpacity)
                .padding(.bottom, 32)

                // Features
                VStack(spacing: 10) {
                    OnboardingFeature(icon: "waveform", text: "Real-time speech analysis", color: TM.teal)
                    OnboardingFeature(icon: "exclamationmark.bubble", text: "Filler word detection", color: TM.coral)
                    OnboardingFeature(icon: "speedometer", text: "Pace & clarity scoring", color: TM.amber)
                    OnboardingFeature(icon: "lungs.fill", text: "Breathing exercises", color: TM.mint)
                    OnboardingFeature(icon: "chart.line.uptrend.xyaxis", text: "Track your progress", color: TM.teal)
                }
                .opacity(featuresOpacity)
                .padding(.horizontal, 44)

                Spacer()

                // CTA
                Button(action: onStart) {
                    HStack(spacing: 8) {
                        Text("Get Started")
                        Image(systemName: "arrow.right")
                    }
                }
                .buttonStyle(TM.PrimaryButtonStyle())
                .scaleEffect(buttonScale)
                .opacity(buttonOpacity)

                Spacer().frame(height: 50)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) {
                titleOffset = 0
                titleOpacity = 1
            }
            withAnimation(.easeOut(duration: 0.7).delay(0.25)) {
                featuresOpacity = 1
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.5)) {
                buttonScale = 1
                buttonOpacity = 1
            }
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                breathePhase = 1
            }
        }
    }
}

struct OnboardingFeature: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(color)
                .frame(width: 22)
            Text(text)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(TM.textSecondary)
            Spacer()
        }
    }
}
