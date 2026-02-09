import Foundation
import PronunciationCore

/// Pure query functions for word lookups. No state, no side effects.
public enum WordQuery {

    /// Filter words by category. Pure function.
    public static func words(for category: Category) -> [Word] {
        WordData.allWords.filter { $0.category == category }
    }

    /// Get a random word from a category. Uses a provided random generator for purity.
    public static func randomWord(
        from category: Category,
        excluding currentId: UUID? = nil,
        using generator: inout some RandomNumberGenerator
    ) -> Word? {
        let candidates = words(for: category).filter { $0.id != currentId }
        return candidates.randomElement(using: &generator)
    }

    /// Get a random word (convenience using system random).
    public static func randomWord(
        from category: Category,
        excluding currentId: UUID? = nil
    ) -> Word? {
        var rng = SystemRandomNumberGenerator()
        return randomWord(from: category, excluding: currentId, using: &rng)
    }

    /// Search words by English text. Pure function.
    public static func search(query: String, in words: [Word]) -> [Word] {
        let lowered = query.lowercased()
        return words.filter { $0.english.lowercased().contains(lowered) }
    }

    /// Get word count per category. Pure function.
    public static func countByCategory(_ words: [Word]) -> [Category: Int] {
        Dictionary(grouping: words, by: \.category)
            .mapValues(\.count)
    }

    /// Get all available categories from a word list. Pure function.
    public static func availableCategories(from words: [Word]) -> [Category] {
        Array(Set(words.map(\.category))).sorted { $0.rawValue < $1.rawValue }
    }
}
