import Foundation
import PronunciationCore

/// Pure functions for evaluating pronunciation.
/// No state, no side effects — input in, result out.
public enum Evaluator {

    /// Evaluate pronunciation by comparing recognized text against a target.
    /// Pure function — deterministic result based solely on inputs.
    public static func evaluate(target: String, recognized: String) -> PronunciationResult {
        let similarity = StringSimilarity.similarity(target, recognized)
        return PronunciationResult(
            similarity: similarity,
            targetWord: target,
            recognizedWord: recognized
        )
    }

    /// Evaluate and produce a HistoryEntry. Pure function.
    public static func evaluateAndRecord(
        word: Word,
        recognized: String,
        id: UUID = UUID(),
        timestamp: Date = Date()
    ) -> HistoryEntry {
        let result = evaluate(target: word.english, recognized: recognized)
        return HistoryEntry(
            id: id,
            word: word,
            result: result,
            timestamp: timestamp
        )
    }

    /// Batch evaluate multiple attempts. Pure function using map.
    public static func evaluateAll(
        targets: [String],
        recognized: [String]
    ) -> [PronunciationResult] {
        zip(targets, recognized).map { target, rec in
            evaluate(target: target, recognized: rec)
        }
    }
}
