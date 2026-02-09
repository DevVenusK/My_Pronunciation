import XCTest
@testable import PronunciationUI
@testable import PronunciationCore
@testable import PronunciationEvaluator
@testable import WordRepository

final class PronunciationUITests: XCTestCase {

    // MARK: - ViewModel Logic Tests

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

    // MARK: - Integration with pure functions (confidence-aware)

    func test_evaluatorIntegration_exactMatch() {
        let result = Evaluator.evaluate(target: "Apple", recognized: "Apple")
        let score = ScoreState.initial.recording(result: result)

        XCTAssertEqual(score.attempts, 1)
        XCTAssertEqual(score.correctCount, 1)
        XCTAssertEqual(score.accuracyPercent, 100)
    }

    func test_evaluatorIntegration_withRecognition() {
        let recognition = RecognitionResult(
            text: "Apple",
            segments: [RecognitionSegment(text: "Apple", confidence: 0.9, duration: 0.5, timestamp: 0)]
        )
        let result = Evaluator.evaluate(target: "Apple", recognition: recognition)

        XCTAssertEqual(result.similarity, 1.0)
        XCTAssertGreaterThan(result.confidence, 0.8)
        XCTAssertGreaterThan(result.combinedScore, 0.9)
        XCTAssertEqual(result.segmentDetails.count, 1)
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

    func test_fullPipeline_evaluateAndRecord() {
        let word = Word(english: "Hello", phonetic: "/heˈloʊ/", meaning: "안녕", category: .basic)
        let recognition = RecognitionResult(
            text: "Hello",
            segments: [RecognitionSegment(text: "Hello", confidence: 0.95, duration: 0.5, timestamp: 0)]
        )

        let entry = Evaluator.evaluateAndRecord(word: word, recognition: recognition)
        let score = ScoreState.initial.recording(result: entry.result)
        let history = HistoryOperations.append(entry: entry, to: [])

        XCTAssertTrue(entry.result.isCorrect)
        XCTAssertEqual(score.correctCount, 1)
        XCTAssertEqual(history.count, 1)
    }
}
