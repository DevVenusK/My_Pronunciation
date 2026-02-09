import Foundation
import PronunciationCore
import PronunciationEvaluator
import WordRepository
import SpeechEngine

/// ViewModel that orchestrates the pronunciation practice flow.
/// State is managed through immutable value types where possible.
@MainActor
public final class PronunciationViewModel: ObservableObject {
    // MARK: - Published State (immutable value types)

    @Published public private(set) var currentWord: Word?
    @Published public private(set) var score: ScoreState = .initial
    @Published public private(set) var history: [HistoryEntry] = []
    @Published public private(set) var lastResult: PronunciationResult?
    @Published public var selectedCategory: Category = .basic

    // MARK: - Services

    public let speechRecognizer: SpeechRecognizer
    public let ttsService: TextToSpeechService

    public init(
        speechRecognizer: SpeechRecognizer = SpeechRecognizer(),
        ttsService: TextToSpeechService = TextToSpeechService()
    ) {
        self.speechRecognizer = speechRecognizer
        self.ttsService = ttsService
    }

    // MARK: - Actions

    public func initialize() async {
        await speechRecognizer.requestAuthorization()
        loadNextWord()
    }

    /// Load the next random word. Uses pure WordQuery functions.
    public func loadNextWord() {
        lastResult = nil
        currentWord = WordQuery.randomWord(
            from: selectedCategory,
            excluding: currentWord?.id
        )
    }

    /// Speak the current word using TTS.
    public func speakCurrentWord() {
        guard let word = currentWord else { return }
        ttsService.speak(word.english)
    }

    /// Speak slowly for practice.
    public func speakSlowly() {
        guard let word = currentWord else { return }
        ttsService.speakSlowly(word.english)
    }

    /// Toggle recording on/off. When stopping, evaluate the result.
    public func toggleRecording() {
        if speechRecognizer.isRecording {
            speechRecognizer.stopRecording()
            // Delay to allow final recognition result to arrive from server
            Task {
                try? await Task.sleep(for: .milliseconds(500))
                evaluateCurrentAttempt()
            }
        } else {
            ttsService.stop()
            lastResult = nil
            speechRecognizer.startRecording()

            // Auto-stop after 5 seconds
            Task {
                try? await Task.sleep(for: .seconds(5))
                if speechRecognizer.isRecording {
                    speechRecognizer.stopRecording()
                    try? await Task.sleep(for: .milliseconds(500))
                    evaluateCurrentAttempt()
                }
            }
        }
    }

    // MARK: - Private (uses pure functions for evaluation)

    private func evaluateCurrentAttempt() {
        guard let word = currentWord else { return }

        let recognition = speechRecognizer.recognitionResult

        guard recognition.hasContent else {
            lastResult = PronunciationResult(
                similarity: 0,
                confidence: 0,
                combinedScore: 0,
                targetWord: word.english,
                recognizedWord: "(인식되지 않음)"
            )
            return
        }

        // Pure function call — uses rich recognition data with segment confidence
        let result = Evaluator.evaluate(target: word.english, recognition: recognition)
        lastResult = result

        // Update score using pure ScoreState.recording
        score = score.recording(result: result)

        // Update history using pure HistoryOperations.append
        let entry = HistoryEntry(word: word, result: result)
        history = HistoryOperations.append(entry: entry, to: history)
    }
}
