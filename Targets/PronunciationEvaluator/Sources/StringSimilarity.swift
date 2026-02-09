import Foundation

/// Pure functions for string similarity computation.
/// All functions are static, side-effect free, and deterministic.
public enum StringSimilarity {

    /// Normalize a string for comparison: lowercase, remove punctuation, collapse whitespace.
    /// Pure function — same input always produces same output.
    public static func normalize(_ text: String) -> String {
        text
            .lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .unicodeScalars
            .filter { CharacterSet.alphanumerics.contains($0) || CharacterSet.whitespaces.contains($0) }
            .reduce(into: "") { $0.unicodeScalars.append($1) }
            .split(separator: " ")
            .joined(separator: " ")
    }

    /// Compute the Levenshtein edit distance between two strings.
    /// Pure function — O(m*n) time, O(n) space.
    public static func levenshteinDistance(_ a: String, _ b: String) -> Int {
        let aChars = Array(a)
        let bChars = Array(b)
        let m = aChars.count
        let n = bChars.count

        guard m > 0 else { return n }
        guard n > 0 else { return m }

        var previousRow = Array(0...n)
        var currentRow = Array(repeating: 0, count: n + 1)

        for i in 1...m {
            currentRow[0] = i
            for j in 1...n {
                let cost = aChars[i - 1] == bChars[j - 1] ? 0 : 1
                currentRow[j] = min(
                    previousRow[j] + 1,       // deletion
                    currentRow[j - 1] + 1,    // insertion
                    previousRow[j - 1] + cost // substitution
                )
            }
            swap(&previousRow, &currentRow)
        }

        return previousRow[n]
    }

    /// Calculate similarity ratio (0.0 to 1.0) between two strings.
    /// Pure function — combines normalization and distance calculation.
    public static func similarity(_ a: String, _ b: String) -> Double {
        let normalizedA = normalize(a)
        let normalizedB = normalize(b)

        guard !normalizedA.isEmpty || !normalizedB.isEmpty else { return 1.0 }
        guard !normalizedA.isEmpty, !normalizedB.isEmpty else { return 0.0 }

        if normalizedA == normalizedB { return 1.0 }

        let distance = levenshteinDistance(normalizedA, normalizedB)
        let maxLength = max(normalizedA.count, normalizedB.count)
        return 1.0 - (Double(distance) / Double(maxLength))
    }
}
