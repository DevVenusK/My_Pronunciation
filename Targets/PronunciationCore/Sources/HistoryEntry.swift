import Foundation

/// An immutable record of a single pronunciation attempt.
public struct HistoryEntry: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let word: Word
    public let result: PronunciationResult
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        word: Word,
        result: PronunciationResult,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.word = word
        self.result = result
        self.timestamp = timestamp
    }
}

// MARK: - Pure functions for history operations

/// All history operations are pure functions — they take input and return new output.
public enum HistoryOperations {
    /// Append a new entry. Returns a new array — does not mutate.
    public static func append(
        entry: HistoryEntry,
        to history: [HistoryEntry]
    ) -> [HistoryEntry] {
        history + [entry]
    }

    /// Filter history by category. Pure function.
    public static func filter(
        history: [HistoryEntry],
        by category: Category
    ) -> [HistoryEntry] {
        history.filter { $0.word.category == category }
    }

    /// Get the most recent N entries. Pure function.
    public static func recent(
        _ count: Int,
        from history: [HistoryEntry]
    ) -> [HistoryEntry] {
        Array(history.suffix(count))
    }

    /// Calculate average similarity across entries. Pure function.
    public static func averageSimilarity(of history: [HistoryEntry]) -> Double {
        guard !history.isEmpty else { return 0 }
        let total = history.reduce(0.0) { $0 + $1.result.similarity }
        return total / Double(history.count)
    }
}
