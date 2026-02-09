import Foundation

/// Immutable score state value type.
public struct ScoreState: Equatable, Sendable {
    public let attempts: Int
    public let correctCount: Int

    public init(attempts: Int = 0, correctCount: Int = 0) {
        self.attempts = attempts
        self.correctCount = correctCount
    }
}

// MARK: - Pure functions for score manipulation

public extension ScoreState {
    var accuracyPercent: Int {
        attempts > 0 ? Int(Double(correctCount) / Double(attempts) * 100) : 0
    }

    /// Returns a new ScoreState after recording a result. Pure — no mutation.
    func recording(result: PronunciationResult) -> ScoreState {
        ScoreState(
            attempts: attempts + 1,
            correctCount: correctCount + (result.isCorrect ? 1 : 0)
        )
    }

    /// Returns a fresh ScoreState. Pure function.
    static var initial: ScoreState { ScoreState() }
}
