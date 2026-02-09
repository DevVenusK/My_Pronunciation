import XCTest
@testable import SpeechEngine
import PronunciationCore

/// Tests for SpeechEngine module.
/// Since actual speech recognition requires hardware, we test the protocol conformance
/// and mock behavior.
final class SpeechEngineProtocolTests: XCTestCase {

    // MARK: - Mock for testing protocol

    @MainActor
    final class MockSpeechRecognizer: SpeechRecognizing {
        var recognizedText: String = ""
        var recognitionResult: RecognitionResult = .empty
        var isRecording: Bool = false
        var errorMessage: String?
        var isAuthorized: Bool = false

        var requestAuthorizationCallCount = 0
        var startRecordingCallCount = 0
        var stopRecordingCallCount = 0

        func requestAuthorization() async {
            requestAuthorizationCallCount += 1
            isAuthorized = true
        }

        func startRecording() {
            startRecordingCallCount += 1
            isRecording = true
        }

        func stopRecording() {
            stopRecordingCallCount += 1
            isRecording = false
        }

        /// Simulate recognition result for testing.
        func simulateRecognition(text: String, confidence: Float) {
            recognizedText = text
            recognitionResult = RecognitionResult(
                text: text,
                segments: [RecognitionSegment(text: text, confidence: confidence, duration: 0.5, timestamp: 0)],
                alternativeTexts: []
            )
        }
    }

    @MainActor
    final class MockTTS: TextToSpeaking {
        var isSpeaking: Bool = false
        var lastSpokenText: String?
        var speakCallCount = 0
        var speakSlowlyCallCount = 0

        func speak(_ text: String) {
            speakCallCount += 1
            lastSpokenText = text
            isSpeaking = true
        }

        func speakSlowly(_ text: String) {
            speakSlowlyCallCount += 1
            lastSpokenText = text
            isSpeaking = true
        }

        func stop() {
            isSpeaking = false
        }
    }

    // MARK: - SpeechRecognizing Tests

    @MainActor
    func test_mockSpeechRecognizer_authorization() async {
        let mock = MockSpeechRecognizer()
        XCTAssertFalse(mock.isAuthorized)

        await mock.requestAuthorization()

        XCTAssertTrue(mock.isAuthorized)
        XCTAssertEqual(mock.requestAuthorizationCallCount, 1)
    }

    @MainActor
    func test_mockSpeechRecognizer_recordingLifecycle() {
        let mock = MockSpeechRecognizer()

        mock.startRecording()
        XCTAssertTrue(mock.isRecording)

        mock.stopRecording()
        XCTAssertFalse(mock.isRecording)
    }

    @MainActor
    func test_mockSpeechRecognizer_initialRecognitionResult() {
        let mock = MockSpeechRecognizer()
        XCTAssertEqual(mock.recognitionResult, .empty)
        XCTAssertFalse(mock.recognitionResult.hasContent)
    }

    @MainActor
    func test_mockSpeechRecognizer_simulateRecognition() {
        let mock = MockSpeechRecognizer()

        mock.simulateRecognition(text: "Hello", confidence: 0.95)

        XCTAssertEqual(mock.recognizedText, "Hello")
        XCTAssertTrue(mock.recognitionResult.hasContent)
        XCTAssertEqual(mock.recognitionResult.averageConfidence, 0.95)
        XCTAssertEqual(mock.recognitionResult.segments.count, 1)
    }

    // MARK: - TextToSpeaking Tests

    @MainActor
    func test_mockTTS_speakSetsState() {
        let mock = MockTTS()

        mock.speak("Hello")

        XCTAssertTrue(mock.isSpeaking)
        XCTAssertEqual(mock.lastSpokenText, "Hello")
        XCTAssertEqual(mock.speakCallCount, 1)
    }

    @MainActor
    func test_mockTTS_speakSlowly() {
        let mock = MockTTS()

        mock.speakSlowly("Apple")

        XCTAssertTrue(mock.isSpeaking)
        XCTAssertEqual(mock.lastSpokenText, "Apple")
        XCTAssertEqual(mock.speakSlowlyCallCount, 1)
    }

    @MainActor
    func test_mockTTS_stop() {
        let mock = MockTTS()
        mock.speak("Hello")

        mock.stop()

        XCTAssertFalse(mock.isSpeaking)
    }
}
