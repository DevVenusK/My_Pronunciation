import Foundation
import PronunciationCore

/// Pure functions for evaluating pronunciation.
/// No state, no side effects — input in, result out.
public enum Evaluator {

    /// Weight for text similarity vs. speech engine confidence in combined score.
    /// Text similarity is weighted higher because it directly reflects pronunciation accuracy.
    private static let similarityWeight: Double = 0.6
    private static let confidenceWeight: Double = 0.4

    /// Evaluate pronunciation using rich recognition data.
    /// Combines text similarity with speech engine confidence for accurate scoring.
    /// Pure function — deterministic result based solely on inputs.
    public static func evaluate(
        target: String,
        recognition: RecognitionResult
    ) -> PronunciationResult {
        // 1) Find best text match across primary + alternative transcriptions
        let bestMatch = findBestMatch(target: target, recognition: recognition)

        // 2) Extract per-segment confidence as SegmentDetails
        let segmentDetails = recognition.segments.map { seg in
            PronunciationResult.SegmentDetail(
                word: seg.text,
                confidence: Double(seg.confidence)
            )
        }

        // 3) Compute average confidence from speech engine
        let avgConfidence = Double(recognition.averageConfidence)

        // 4) Compute combined score: weighted blend of similarity + confidence
        let combined = combineScores(
            similarity: bestMatch.similarity,
            confidence: avgConfidence
        )

        return PronunciationResult(
            similarity: bestMatch.similarity,
            confidence: avgConfidence,
            combinedScore: combined,
            targetWord: target,
            recognizedWord: bestMatch.text,
            segmentDetails: segmentDetails
        )
    }

    /// Simple evaluation using just text (backward-compatible convenience).
    /// Pure function.
    public static func evaluate(target: String, recognized: String) -> PronunciationResult {
        let similarity = StringSimilarity.similarity(target, recognized)
        return PronunciationResult(
            similarity: similarity,
            confidence: similarity,
            combinedScore: similarity,
            targetWord: target,
            recognizedWord: recognized
        )
    }

    /// Evaluate and produce a HistoryEntry from rich recognition. Pure function.
    public static func evaluateAndRecord(
        word: Word,
        recognition: RecognitionResult,
        id: UUID = UUID(),
        timestamp: Date = Date()
    ) -> HistoryEntry {
        let result = evaluate(target: word.english, recognition: recognition)
        return HistoryEntry(id: id, word: word, result: result, timestamp: timestamp)
    }

    /// Evaluate and produce a HistoryEntry from text only. Pure function.
    public static func evaluateAndRecord(
        word: Word,
        recognized: String,
        id: UUID = UUID(),
        timestamp: Date = Date()
    ) -> HistoryEntry {
        let result = evaluate(target: word.english, recognized: recognized)
        return HistoryEntry(id: id, word: word, result: result, timestamp: timestamp)
    }

    /// Batch evaluate multiple attempts. Pure function using map.
    public static func evaluateAll(
        targets: [String],
        recognized: [String]
    ) -> [PronunciationResult] {
        zip(targets, recognized).map { evaluate(target: $0, recognized: $1) }
    }

    // MARK: - Private pure helpers

    /// Find the best-matching transcription among primary + alternatives. Pure function.
    private static func findBestMatch(
        target: String,
        recognition: RecognitionResult
    ) -> (text: String, similarity: Double) {
        let candidates = [recognition.text] + recognition.alternativeTexts

        let scored = candidates.map { text in
            (text: text, similarity: StringSimilarity.similarity(target, text))
        }

        return scored.max(by: { $0.similarity < $1.similarity })
            ?? (text: recognition.text, similarity: 0)
    }

    /// Weighted combination of text similarity and engine confidence. Pure function.
    public static func combineScores(similarity: Double, confidence: Double) -> Double {
        let raw = similarity * similarityWeight + confidence * confidenceWeight
        return min(max(raw, 0), 1)
    }
}
