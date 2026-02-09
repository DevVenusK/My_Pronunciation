import XCTest
@testable import WordRepository
import PronunciationCore

final class WordQueryTests: XCTestCase {

    // MARK: - words(for:) pure function

    func test_wordsForCategory_basic() {
        let words = WordQuery.words(for: .basic)
        XCTAssertFalse(words.isEmpty)
        XCTAssertTrue(words.allSatisfy { $0.category == .basic })
    }

    func test_wordsForCategory_intermediate() {
        let words = WordQuery.words(for: .intermediate)
        XCTAssertFalse(words.isEmpty)
        XCTAssertTrue(words.allSatisfy { $0.category == .intermediate })
    }

    func test_wordsForCategory_advanced() {
        let words = WordQuery.words(for: .advanced)
        XCTAssertFalse(words.isEmpty)
        XCTAssertTrue(words.allSatisfy { $0.category == .advanced })
    }

    func test_wordsForCategory_sentences() {
        let words = WordQuery.words(for: .sentences)
        XCTAssertFalse(words.isEmpty)
        XCTAssertTrue(words.allSatisfy { $0.category == .sentences })
    }

    // MARK: - randomWord (deterministic with seeded RNG)

    func test_randomWord_returnsWordFromCategory() {
        let word = WordQuery.randomWord(from: .basic)
        XCTAssertNotNil(word)
        XCTAssertEqual(word?.category, .basic)
    }

    func test_randomWord_excludesCurrent() {
        let words = WordQuery.words(for: .basic)
        guard let first = words.first else {
            XCTFail("No basic words available")
            return
        }

        // Try multiple times — excluded word should never be returned
        for _ in 0..<20 {
            let word = WordQuery.randomWord(from: .basic, excluding: first.id)
            XCTAssertNotEqual(word?.id, first.id)
        }
    }

    func test_randomWord_deterministicWithSameRNG() {
        struct FixedRNG: RandomNumberGenerator {
            var state: UInt64 = 42
            mutating func next() -> UInt64 {
                state &+= 1
                return state
            }
        }

        var rng1 = FixedRNG()
        var rng2 = FixedRNG()

        let word1 = WordQuery.randomWord(from: .basic, using: &rng1)
        let word2 = WordQuery.randomWord(from: .basic, using: &rng2)

        XCTAssertEqual(word1?.english, word2?.english)
    }

    // MARK: - search (pure function)

    func test_search_findsMatches() {
        let results = WordQuery.search(query: "app", in: WordData.allWords)
        XCTAssertTrue(results.contains { $0.english == "Apple" })
    }

    func test_search_caseInsensitive() {
        let results = WordQuery.search(query: "APPLE", in: WordData.allWords)
        XCTAssertTrue(results.contains { $0.english == "Apple" })
    }

    func test_search_noMatch() {
        let results = WordQuery.search(query: "zzzzzzz", in: WordData.allWords)
        XCTAssertTrue(results.isEmpty)
    }

    func test_search_emptyQuery() {
        let results = WordQuery.search(query: "", in: WordData.allWords)
        XCTAssertEqual(results.count, WordData.allWords.count)
    }

    // MARK: - countByCategory (pure function)

    func test_countByCategory() {
        let counts = WordQuery.countByCategory(WordData.allWords)
        XCTAssertEqual(counts[.basic], WordData.basicWords.count)
        XCTAssertEqual(counts[.intermediate], WordData.intermediateWords.count)
        XCTAssertEqual(counts[.advanced], WordData.advancedWords.count)
        XCTAssertEqual(counts[.sentences], WordData.sentenceWords.count)
    }

    // MARK: - WordData integrity

    func test_allWords_containsAllCategories() {
        let categories = Set(WordData.allWords.map(\.category))
        XCTAssertEqual(categories.count, Category.allCases.count)
    }

    func test_allWords_totalCount() {
        let expected = WordData.basicWords.count
            + WordData.intermediateWords.count
            + WordData.advancedWords.count
            + WordData.sentenceWords.count
        XCTAssertEqual(WordData.allWords.count, expected)
    }

    func test_allWords_haveNonEmptyFields() {
        for word in WordData.allWords {
            XCTAssertFalse(word.english.isEmpty, "Word should have English text")
            XCTAssertFalse(word.phonetic.isEmpty, "Word should have phonetic")
            XCTAssertFalse(word.meaning.isEmpty, "Word should have meaning")
        }
    }
}
