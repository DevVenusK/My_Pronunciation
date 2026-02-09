import XCTest
@testable import PronunciationCore

final class WordTests: XCTestCase {

    func test_wordInitialization() {
        let word = Word(english: "Hello", phonetic: "/heˈloʊ/", meaning: "안녕", category: .basic)

        XCTAssertEqual(word.english, "Hello")
        XCTAssertEqual(word.phonetic, "/heˈloʊ/")
        XCTAssertEqual(word.meaning, "안녕")
        XCTAssertEqual(word.category, .basic)
        XCTAssertNotNil(word.id)
    }

    func test_wordEquality_sameId() {
        let id = UUID()
        let a = Word(id: id, english: "Hello", phonetic: "/heˈloʊ/", meaning: "안녕", category: .basic)
        let b = Word(id: id, english: "Hello", phonetic: "/heˈloʊ/", meaning: "안녕", category: .basic)

        XCTAssertEqual(a, b)
    }

    func test_wordEquality_differentId() {
        let a = Word(english: "Hello", phonetic: "/heˈloʊ/", meaning: "안녕", category: .basic)
        let b = Word(english: "Hello", phonetic: "/heˈloʊ/", meaning: "안녕", category: .basic)

        XCTAssertNotEqual(a, b)
    }

    func test_categoryAllCases() {
        let cases = Category.allCases
        XCTAssertEqual(cases.count, 4)
        XCTAssertTrue(cases.contains(.basic))
        XCTAssertTrue(cases.contains(.intermediate))
        XCTAssertTrue(cases.contains(.advanced))
        XCTAssertTrue(cases.contains(.sentences))
    }

    func test_categoryRawValues() {
        XCTAssertEqual(Category.basic.rawValue, "기본 단어")
        XCTAssertEqual(Category.intermediate.rawValue, "중급 단어")
        XCTAssertEqual(Category.advanced.rawValue, "고급 단어")
        XCTAssertEqual(Category.sentences.rawValue, "문장")
    }
}
