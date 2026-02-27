import Foundation
import NaturalLanguage

/// Detects filler words in a transcript using NLTokenizer and string matching.
struct FillerWordDetector {
    static let singleFillers: Set<String> = [
        "um", "uh", "like", "so", "basically", "literally",
        "actually", "right", "okay", "well", "just"
    ]

    static let multiWordFillers: [String] = [
        "you know", "i mean", "kind of", "sort of"
    ]

    static func detect(in transcript: String) -> [FillerOccurrence] {
        var results: [FillerOccurrence] = []
        let lowered = transcript.lowercased()

        // Single-word fillers via NLTokenizer
        let tokenizer = NLTokenizer(unit: .word)
        tokenizer.string = lowered

        tokenizer.enumerateTokens(in: lowered.startIndex..<lowered.endIndex) { range, _ in
            let word = String(lowered[range])
            if singleFillers.contains(word) {
                results.append(FillerOccurrence(word: word, position: lowered.distance(from: lowered.startIndex, to: range.lowerBound)))
            }
            return true
        }

        // Multi-word fillers via string search
        for phrase in multiWordFillers {
            var searchStart = lowered.startIndex
            while let range = lowered.range(of: phrase, range: searchStart..<lowered.endIndex) {
                results.append(FillerOccurrence(word: phrase, position: lowered.distance(from: lowered.startIndex, to: range.lowerBound)))
                searchStart = range.upperBound
            }
        }

        return results.sorted { $0.position < $1.position }
    }
}

struct FillerOccurrence: Identifiable {
    let id = UUID()
    let word: String
    let position: Int  // character offset in transcript
}
