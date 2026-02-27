import SwiftUI

/// Scrollable transcript with filler words highlighted.
struct TranscriptView: View {
    let transcript: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Transcript", systemImage: "text.quote")
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(TM.textPrimary)

            if transcript.isEmpty {
                Text("No transcript available")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(TM.textMuted)
                    .padding()
            } else {
                ScrollView {
                    Text(highlightedTranscript)
                        .font(.system(.body, design: .rounded))
                        .lineSpacing(6)
                        .padding()
                }
                .frame(maxHeight: 200)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(TM.bgSecondary)
                )
            }
        }
        .padding()
        .background(TM.card())
    }

    private var highlightedTranscript: AttributedString {
        var attributed = AttributedString(transcript)
        attributed.foregroundColor = TM.textPrimary.opacity(0.85)

        let lowered = transcript.lowercased()
        let allFillers = FillerWordDetector.singleFillers.union(Set(FillerWordDetector.multiWordFillers))

        for filler in allFillers {
            var searchStart = lowered.startIndex
            while let range = lowered.range(of: filler, range: searchStart..<lowered.endIndex) {
                if let attrStart = AttributedString.Index(range.lowerBound, within: attributed),
                   let attrEnd = AttributedString.Index(range.upperBound, within: attributed) {
                    attributed[attrStart..<attrEnd].foregroundColor = TM.coral
                    attributed[attrStart..<attrEnd].backgroundColor = TM.coral.opacity(0.12)
                    attributed[attrStart..<attrEnd].font = .system(.body, design: .rounded, weight: .bold)
                }
                searchStart = range.upperBound
            }
        }

        return attributed
    }
}
