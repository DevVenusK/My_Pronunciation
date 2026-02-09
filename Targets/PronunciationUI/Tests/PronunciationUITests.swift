import XCTest
@testable import PronunciationUI
@testable import PronunciationCore
@testable import PronunciationEvaluator
@testable import WordRepository

final class PronunciationUITests: XCTestCase {

    // MARK: - ViewModel Logic Tests (testing pure function usage)

    @MainActor
    func test_viewModel_initialState() {
        let viewModel = PronunciationViewModel()

        XCTAssertNil(viewModel.currentWord)
        XCTAssertEqual(viewModel.score, .initial)
        XCTAssertTrue(viewModel.history.isEmpty)
        XCTAssertNil(viewModel.lastResult)
        XCTAssertEqual(viewModel.selectedCategory, .basic)
    }

    @MainActor
    func test_viewModel_loadNextWord() {
        let viewModel = PronunciationViewModel()

        viewModel.loadNextWord()

        XCTAssertNotNil(viewModel.currentWord)
        XCTAssertEqual(viewModel.currentWord?.category, .basic)
    }

    @MainActor
    func test_viewModel_loadNextWord_clearsLastResult() {
        let viewModel = PronunciationViewModel()
        viewModel.loadNextWord()

        XCTAssertNil(viewModel.lastResult)
    }

    @MainActor
    func test_viewModel_loadNextWord_respectsCategory() {
        let viewModel = PronunciationViewModel()
        viewModel.selectedCategory = .advanced

        viewModel.loadNextWord()

        XCTAssertEqual(viewModel.currentWord?.category, .advanced)
    }

    // MARK: - Integration with pure functions

    func test_evaluatorIntegration_exactMatch() {
        let result = Evaluator.evaluate(target: "Apple", recognized: "Apple")
        let score = ScoreState.initial.recording(result: result)

        XCTAssertEqual(score.attempts, 1)
        XCTAssertEqual(score.correctCount, 1)
        XCTAssertEqual(score.accuracyPercent, 100)
    }

    func test_historyIntegration_appendAndQuery() {
        let word = Word(english: "Test", phonetic: "", meaning: "", category: .basic)
        let result = Evaluator.evaluate(target: "Test", recognized: "Test")
        let entry = HistoryEntry(word: word, result: result)

        let history = HistoryOperations.append(entry: entry, to: [])
        let recent = HistoryOperations.recent(5, from: history)

        XCTAssertEqual(recent.count, 1)
        XCTAssertEqual(recent.first?.word.english, "Test")
    }
}
