import XCTest
@testable import PronunciationCore

final class HistoryEntryTests: XCTestCase {

    private func makeWord(_ english: String = "Hello") -> Word {
        Word(english: english, phonetic: "/heˈloʊ/", meaning: "안녕", category: .basic)
    }

    private func makeResult(similarity: Double = 0.9) -> PronunciationResult {
        PronunciationResult(
            similarity: similarity,
            confidence: similarity,
            combinedScore: similarity,
            targetWord: "Hello",
            recognizedWord: "Hello"
        )
    }

    // MARK: - HistoryOperations pure function tests

    func test_append_addsEntry() {
        let entry = HistoryEntry(word: makeWord(), result: makeResult())
        let history = HistoryOperations.append(entry: entry, to: [])

        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history.first?.word.english, "Hello")
    }

    func test_append_doesNotMutateOriginal() {
        let original: [HistoryEntry] = []
        let entry = HistoryEntry(word: makeWord(), result: makeResult())

        _ = HistoryOperations.append(entry: entry, to: original)

        XCTAssertTrue(original.isEmpty)
    }

    func test_filter_byCategory() {
        let basicEntry = HistoryEntry(
            word: Word(english: "A", phonetic: "", meaning: "", category: .basic),
            result: makeResult()
        )
        let advancedEntry = HistoryEntry(
            word: Word(english: "B", phonetic: "", meaning: "", category: .advanced),
            result: makeResult()
        )
        let history = [basicEntry, advancedEntry]

        let filtered = HistoryOperations.filter(history: history, by: .basic)

        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.word.english, "A")
    }

    func test_recent_returnsLastN() {
        let entries = (1...5).map { i in
            HistoryEntry(word: makeWord("Word\(i)"), result: makeResult())
        }

        let recent = HistoryOperations.recent(3, from: entries)

        XCTAssertEqual(recent.count, 3)
        XCTAssertEqual(recent.first?.word.english, "Word3")
        XCTAssertEqual(recent.last?.word.english, "Word5")
    }

    func test_recent_lessEntriesThanRequested() {
        let entries = [HistoryEntry(word: makeWord(), result: makeResult())]
        let recent = HistoryOperations.recent(5, from: entries)

        XCTAssertEqual(recent.count, 1)
    }

    func test_averageSimilarity_emptyHistory() {
        XCTAssertEqual(HistoryOperations.averageSimilarity(of: []), 0)
    }

    func test_averageSimilarity_multipleEntries() {
        let entries = [0.8, 0.6, 1.0].map { sim in
            HistoryEntry(word: makeWord(), result: makeResult(similarity: sim))
        }

        let avg = HistoryOperations.averageSimilarity(of: entries)
        XCTAssertEqual(avg, 0.8, accuracy: 0.001)
    }
}
