import Foundation

/// Protocol abstracting text-to-speech for testability.
@MainActor
public protocol TextToSpeaking: AnyObject {
    var isSpeaking: Bool { get }

    func speak(_ text: String)
    func speakSlowly(_ text: String)
    func stop()
}
