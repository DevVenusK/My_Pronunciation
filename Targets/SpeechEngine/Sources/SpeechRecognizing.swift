import Foundation
import PronunciationCore

/// Protocol abstracting speech recognition for testability.
/// Implementations handle the side effects; consumers depend only on the protocol.
@MainActor
public protocol SpeechRecognizing: AnyObject {
    var recognizedText: String { get }
    var recognitionResult: RecognitionResult { get }
    var isRecording: Bool { get }
    var errorMessage: String? { get }
    var isAuthorized: Bool { get }

    func requestAuthorization() async
    func startRecording()
    func stopRecording()
}
