import XCTest
@testable import PronunciationCore

final class RecognitionResultTests: XCTestCase {

    // MARK: - RecognitionResult

    func test_empty() {
        let result = RecognitionResult.empty
        XCTAssertEqual(result.text, "")
        XCTAssertTrue(result.segments.isEmpty)
        XCTAssertTrue(result.alternativeTexts.isEmpty)
        XCTAssertFalse(result.hasContent)
    }

    func test_hasContent_true() {
        let result = RecognitionResult(text: "Hello", segments: [])
        XCTAssertTrue(result.hasContent)
    }

    func test_hasContent_whitespaceOnly() {
        let result = RecognitionResult(text: "   ", segments: [])
        XCTAssertFalse(result.hasContent)
    }

    func test_averageConfidence_noSegments() {
        let result = RecognitionResult(text: "Hello", segments: [])
        XCTAssertEqual(result.averageConfidence, 0)
    }

    func test_averageConfidence_multipleSegments() {
        let segments = [
            RecognitionSegment(text: "Hello", confidence: 0.8, duration: 0.5, timestamp: 0),
            RecognitionSegment(text: "World", confidence: 0.6, duration: 0.5, timestamp: 0.5),
        ]
        let result = RecognitionResult(text: "Hello World", segments: segments)
        XCTAssertEqual(result.averageConfidence, 0.7, accuracy: 0.001)
    }

    func test_weakestSegment() {
        let segments = [
            RecognitionSegment(text: "Hello", confidence: 0.9, duration: 0.5, timestamp: 0),
            RecognitionSegment(text: "World", confidence: 0.3, duration: 0.5, timestamp: 0.5),
        ]
        let result = RecognitionResult(text: "Hello World", segments: segments)
        XCTAssertEqual(result.weakestSegment?.text, "World")
        XCTAssertEqual(result.weakestSegment?.confidence, 0.3)
    }

    // MARK: - RecognitionAnalysis pure functions

    func test_weakSegments_belowThreshold() {
        let segments = [
            RecognitionSegment(text: "A", confidence: 0.8, duration: 0.3, timestamp: 0),
            RecognitionSegment(text: "B", confidence: 0.3, duration: 0.3, timestamp: 0.3),
            RecognitionSegment(text: "C", confidence: 0.1, duration: 0.3, timestamp: 0.6),
        ]
        let result = RecognitionResult(text: "A B C", segments: segments)

        let weak = RecognitionAnalysis.weakSegments(in: result, threshold: 0.5)
        XCTAssertEqual(weak.count, 2)
        XCTAssertEqual(weak.map(\.text), ["B", "C"])
    }

    func test_confidenceSummary() {
        let segments = [
            RecognitionSegment(text: "Hello", confidence: 0.9, duration: 0.5, timestamp: 0),
            RecognitionSegment(text: "World", confidence: 0.6, duration: 0.5, timestamp: 0.5),
        ]
        let result = RecognitionResult(text: "Hello World", segments: segments)

        let summary = RecognitionAnalysis.confidenceSummary(of: result)
        XCTAssertEqual(summary, "Hello: 90%, World: 60%")
    }
}
