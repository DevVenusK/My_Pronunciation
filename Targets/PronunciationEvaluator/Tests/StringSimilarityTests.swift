import XCTest
@testable import PronunciationEvaluator

final class StringSimilarityTests: XCTestCase {

    // MARK: - normalize (pure function)

    func test_normalize_lowercases() {
        XCTAssertEqual(StringSimilarity.normalize("HELLO"), "hello")
    }

    func test_normalize_trimWhitespace() {
        XCTAssertEqual(StringSimilarity.normalize("  hello  "), "hello")
    }

    func test_normalize_removesPunctuation() {
        XCTAssertEqual(StringSimilarity.normalize("hello!"), "hello")
        XCTAssertEqual(StringSimilarity.normalize("what's up?"), "whats up")
    }

    func test_normalize_collapsesWhitespace() {
        XCTAssertEqual(StringSimilarity.normalize("hello   world"), "hello world")
    }

    func test_normalize_emptyString() {
        XCTAssertEqual(StringSimilarity.normalize(""), "")
    }

    func test_normalize_pureFunction_sameInputSameOutput() {
        let input = "Hello, World!"
        let result1 = StringSimilarity.normalize(input)
        let result2 = StringSimilarity.normalize(input)
        XCTAssertEqual(result1, result2)
    }

    // MARK: - levenshteinDistance (pure function)

    func test_levenshteinDistance_identicalStrings() {
        XCTAssertEqual(StringSimilarity.levenshteinDistance("hello", "hello"), 0)
    }

    func test_levenshteinDistance_emptyAndNonEmpty() {
        XCTAssertEqual(StringSimilarity.levenshteinDistance("", "hello"), 5)
        XCTAssertEqual(StringSimilarity.levenshteinDistance("hello", ""), 5)
    }

    func test_levenshteinDistance_bothEmpty() {
        XCTAssertEqual(StringSimilarity.levenshteinDistance("", ""), 0)
    }

    func test_levenshteinDistance_singleSubstitution() {
        XCTAssertEqual(StringSimilarity.levenshteinDistance("cat", "bat"), 1)
    }

    func test_levenshteinDistance_singleInsertion() {
        XCTAssertEqual(StringSimilarity.levenshteinDistance("cat", "cats"), 1)
    }

    func test_levenshteinDistance_singleDeletion() {
        XCTAssertEqual(StringSimilarity.levenshteinDistance("cats", "cat"), 1)
    }

    func test_levenshteinDistance_completelyDifferent() {
        XCTAssertEqual(StringSimilarity.levenshteinDistance("abc", "xyz"), 3)
    }

    func test_levenshteinDistance_symmetric() {
        let d1 = StringSimilarity.levenshteinDistance("kitten", "sitting")
        let d2 = StringSimilarity.levenshteinDistance("sitting", "kitten")
        XCTAssertEqual(d1, d2)
    }

    // MARK: - similarity (pure function)

    func test_similarity_identicalStrings() {
        XCTAssertEqual(StringSimilarity.similarity("hello", "hello"), 1.0)
    }

    func test_similarity_identicalAfterNormalization() {
        XCTAssertEqual(StringSimilarity.similarity("Hello!", "hello"), 1.0)
    }

    func test_similarity_completelyDifferent() {
        let sim = StringSimilarity.similarity("abc", "xyz")
        XCTAssertEqual(sim, 0.0)
    }

    func test_similarity_emptyStrings() {
        XCTAssertEqual(StringSimilarity.similarity("", ""), 1.0)
    }

    func test_similarity_oneEmpty() {
        XCTAssertEqual(StringSimilarity.similarity("hello", ""), 0.0)
        XCTAssertEqual(StringSimilarity.similarity("", "hello"), 0.0)
    }

    func test_similarity_partialMatch() {
        let sim = StringSimilarity.similarity("hello", "helo")
        XCTAssertGreaterThan(sim, 0.5)
        XCTAssertLessThan(sim, 1.0)
    }

    func test_similarity_rangeAlwaysZeroToOne() {
        let pairs = [("a", "b"), ("hello", "world"), ("test", "testing"), ("", "x")]
        for (a, b) in pairs {
            let sim = StringSimilarity.similarity(a, b)
            XCTAssertGreaterThanOrEqual(sim, 0.0, "Similarity of \(a) and \(b) should be >= 0")
            XCTAssertLessThanOrEqual(sim, 1.0, "Similarity of \(a) and \(b) should be <= 1")
        }
    }
}
