import Foundation

class TextMatcher {

    struct Phrase {
        let original: String
        let normalized: String
        let category: String
        let tokenCount: Int
    }

    static func normalize(_ text: String) -> String {
        return text.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }

    static func createPhrase(original: String, category: String) -> Phrase? {
        let trimmed = original.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return nil }

        let norm = normalize(trimmed)
        let tokens = norm.components(separatedBy: " ").filter { !$0.isEmpty }

        return Phrase(
            original: trimmed,
            normalized: norm,
            category: category.isEmpty ? "sos" : category,
            tokenCount: tokens.count
        )
    }

    // MARK: - Word Boundary Match (Exact)

    static func wordBoundaryMatch(text: String, phrase: Phrase) -> Bool {
        let pattern = "\\b\(NSRegularExpression.escapedPattern(for: phrase.normalized))\\b"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else {
            return false
        }
        let range = NSRange(text.startIndex..., in: text)
        return regex.firstMatch(in: text, range: range) != nil
    }

    // MARK: - Fuzzy Match (Levenshtein Distance)

    static func minDistanceToPhrase(text: String, phrase: Phrase) -> Int {
        let words = text.components(separatedBy: " ").filter { !$0.isEmpty }
        let target = phrase.normalized

        guard !words.isEmpty else { return Int.max }

        // Single word phrase
        if phrase.tokenCount <= 1 {
            return words.map { levenshtein($0, target) }.min() ?? Int.max
        }

        // Multi-word phrase
        guard words.count >= phrase.tokenCount else { return Int.max }

        var best = Int.max
        for i in 0...(words.count - phrase.tokenCount) {
            let window = words[i..<(i + phrase.tokenCount)].joined(separator: " ")
            let distance = levenshtein(window, target)
            if distance < best {
                best = distance
            }
        }
        return best
    }

    static func fuzzyThreshold(for phrase: Phrase) -> Int {
        let length = phrase.normalized.count
        let base: Int

        switch length {
        case 0...4:
            base = 1
        case 5...7:
            base = 2
        case 8...10:
            base = 3
        default:
            base = 4
        }

        return base + (phrase.tokenCount - 1)
    }

    // MARK: - Levenshtein Distance Algorithm

    static func levenshtein(_ a: String, _ b: String) -> Int {
        guard a != b else { return 0 }
        guard !a.isEmpty else { return b.count }
        guard !b.isEmpty else { return a.count }

        let aChars = Array(a)
        let bChars = Array(b)

        var prev = Array(0...bChars.count)
        var curr = Array(repeating: 0, count: bChars.count + 1)

        for i in 0..<aChars.count {
            curr[0] = i + 1

            for j in 0..<bChars.count {
                let cost = aChars[i] == bChars[j] ? 0 : 1
                curr[j + 1] = min(
                    curr[j] + 1,        // insertion
                    prev[j + 1] + 1,    // deletion
                    prev[j] + cost      // substitution
                )
            }

            prev = curr
        }

        return prev[bChars.count]
    }
}