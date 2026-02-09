import Foundation
import AVFoundation

@MainActor
public final class TextToSpeechService: NSObject, ObservableObject, TextToSpeaking {
    @Published public private(set) var isSpeaking: Bool = false

    private let synthesizer = AVSpeechSynthesizer()

    public override init() {
        super.init()
        synthesizer.delegate = self
    }

    public func speak(_ text: String) {
        performSpeak(text, rate: 0.4)
    }

    public func speakSlowly(_ text: String) {
        performSpeak(text, rate: 0.25)
    }

    public func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    // MARK: - Private

    /// Build an utterance from parameters. Factored out as a pure-ish helper.
    private static func makeUtterance(text: String, rate: Float) -> AVSpeechUtterance {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = rate
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        return utterance
    }

    private func performSpeak(_ text: String, rate: Float) {
        synthesizer.stopSpeaking(at: .immediate)
        configureAudioSession()
        let utterance = Self.makeUtterance(text: text, rate: rate)
        synthesizer.speak(utterance)
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: .duckOthers)
            try session.setActive(true)
        } catch {
            print("Audio session configuration failed: \(error)")
        }
    }
}

// MARK: - AVSpeechSynthesizerDelegate

extension TextToSpeechService: AVSpeechSynthesizerDelegate {
    nonisolated public func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didStart utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in self.isSpeaking = true }
    }

    nonisolated public func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in self.isSpeaking = false }
    }
}
