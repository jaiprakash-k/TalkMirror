import SwiftUI

/// Centralized design system — warm, handcrafted palette.
/// No purple. Teal + Coral + Amber on deep charcoal.
enum TM {

    // MARK: - Colors

    /// Deep charcoal backgrounds
    static let bgPrimary = Color(red: 0.05, green: 0.05, blue: 0.06)
    static let bgSecondary = Color(red: 0.10, green: 0.10, blue: 0.14)
    static let bgCard = Color(red: 0.12, green: 0.12, blue: 0.17)

    /// Accent colors
    static let teal = Color(red: 0.18, green: 0.83, blue: 0.75)      // #2DD4BF
    static let coral = Color(red: 0.98, green: 0.44, blue: 0.40)      // #F97066
    static let amber = Color(red: 0.98, green: 0.75, blue: 0.15)      // #FBBF24
    static let mint = Color(red: 0.42, green: 0.90, blue: 0.72)       // #6BE6B8

    /// Text
    static let textPrimary = Color(red: 0.96, green: 0.94, blue: 0.92)   // warm white
    static let textSecondary = Color(red: 0.65, green: 0.63, blue: 0.62)
    static let textMuted = Color(red: 0.45, green: 0.43, blue: 0.42)

    /// Semantic
    static let success = Color(red: 0.30, green: 0.85, blue: 0.55)
    static let warning = amber
    static let danger = coral

    // MARK: - Gradients

    static let bgGradient = LinearGradient(
        colors: [bgPrimary, bgSecondary, bgPrimary],
        startPoint: .top,
        endPoint: .bottom
    )

    static let tealGradient = LinearGradient(
        colors: [teal, mint],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let coralGradient = LinearGradient(
        colors: [coral, Color(red: 1.0, green: 0.58, blue: 0.42)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let amberGradient = LinearGradient(
        colors: [amber, Color(red: 1.0, green: 0.85, blue: 0.35)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Card Style

    static func card() -> some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(bgCard)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
            )
    }

    // MARK: - Button Styles

    struct PrimaryButtonStyle: ButtonStyle {
        var color: Color = TM.teal

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundStyle(TM.bgPrimary)
                .padding(.horizontal, 36)
                .padding(.vertical, 16)
                .background(
                    Capsule().fill(color)
                )
                .shadow(color: color.opacity(0.35), radius: 16, y: 6)
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
        }
    }

    struct SecondaryButtonStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(TM.textSecondary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    Capsule().fill(TM.bgCard)
                )
                .overlay(
                    Capsule().strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
        }
    }
}
