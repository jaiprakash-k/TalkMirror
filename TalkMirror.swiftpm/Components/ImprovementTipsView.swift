import SwiftUI

/// Contextual improvement tips based on speech metrics.
struct ImprovementTipsView: View {
    let metrics: SpeechMetrics

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Tips to Improve", systemImage: "lightbulb.fill")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(TM.amber)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(tips.enumerated()), id: \.offset) { _, tip in
                    TipRow(icon: tip.icon, text: tip.text, color: tip.color)
                }
            }
        }
        .padding()
        .background(TM.card())
    }

    private var tips: [(icon: String, text: String, color: Color)] {
        var result: [(icon: String, text: String, color: Color)] = []

        // Pace
        if metrics.wordsPerMinute < 100 {
            result.append(("tortoise.fill", "Try speaking a bit faster. Aim for 130–170 WPM for engagement.", TM.teal))
        } else if metrics.wordsPerMinute > 185 {
            result.append(("hare.fill", "Slow down slightly. 130–170 WPM is the sweet spot.", TM.coral))
        } else if metrics.wordsPerMinute >= 130 && metrics.wordsPerMinute <= 170 {
            result.append(("checkmark.circle.fill", "Great pace! You're in the ideal range.", TM.teal))
        }

        // Fillers
        if metrics.fillerFrequency > 7 {
            result.append(("exclamationmark.bubble.fill", "Practice pausing silently instead of filler words. Try counting each one.", TM.coral))
        } else if metrics.fillerFrequency > 3 {
            result.append(("bubble.left.fill", "Good job! Try replacing 'um' and 'uh' with brief pauses.", TM.amber))
        } else {
            result.append(("star.fill", "Excellent filler control! Your speech sounds polished.", TM.teal))
        }

        // Energy
        if metrics.vocalEnergy < 0.1 {
            result.append(("speaker.wave.2.fill", "Try varying your volume more. A dynamic voice keeps listeners engaged.", TM.amber))
        } else if metrics.vocalEnergy > 0.3 {
            result.append(("waveform.path", "Great vocal variety! You sound engaging and dynamic.", TM.teal))
        }

        // Pauses
        if metrics.silenceGapCount > 4 {
            result.append(("pause.circle.fill", "You had \(metrics.silenceGapCount) long pauses. Some are good, but too many break flow.", TM.amber))
        }

        // Score
        if metrics.overallScore >= 80 {
            result.append(("trophy.fill", "Strong performance! Keep practicing to maintain this level.", TM.amber))
        }

        return result
    }
}

struct TipRow: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(color)
                .frame(width: 24)
            Text(text)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(TM.textPrimary.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.06))
        )
    }
}
