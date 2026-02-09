import Foundation

/// Result of a pronunciation evaluation — an immutable value type.
/// Combines text similarity with speech engine confidence for accurate scoring.
public struct PronunciationResult: Equatable, Sendable {
    public let similarity: Double
    public let confidence: Double
    public let combinedScore: Double
    public let targetWord: String
    public let recognizedWord: String
    public let segmentDetails: [SegmentDetail]

    public init(
        similarity: Double,
        confidence: Double,
        combinedScore: Double,
        targetWord: String,
        recognizedWord: String,
        segmentDetails: [SegmentDetail] = []
    ) {
        self.similarity = similarity
        self.confidence = confidence
        self.combinedScore = combinedScore
        self.targetWord = targetWord
        self.recognizedWord = recognizedWord
        self.segmentDetails = segmentDetails
    }

    /// Per-word confidence detail for UI display.
    public struct SegmentDetail: Equatable, Sendable {
        public let word: String
        public let confidence: Double

        public init(word: String, confidence: Double) {
            self.word = word
            self.confidence = confidence
        }
    }
}

// MARK: - Pure computed properties (derived from data, no side effects)

public extension PronunciationResult {
    var combinedScorePercent: Int { Int(combinedScore * 100) }
    var similarityPercent: Int { Int(similarity * 100) }
    var confidencePercent: Int { Int(confidence * 100) }
    var isCorrect: Bool { combinedScore >= 0.7 }
    var grade: Grade { Grade.from(similarity: combinedScore) }
    var feedback: String { Feedback.generate(grade: grade, confidence: confidence, segmentDetails: segmentDetails) }

    /// Segment with lowest confidence — the weakest spot to practice. Pure.
    var weakestSegment: SegmentDetail? {
        segmentDetails.min(by: { $0.confidence < $1.confidence })
    }
}

// MARK: - Grade

public enum Grade: String, Equatable, Sendable {
    case excellent
    case good
    case fair
    case needsPractice

    public var label: String {
        switch self {
        case .excellent: return "훌륭해요!"
        case .good: return "잘했어요!"
        case .fair: return "괜찮아요!"
        case .needsPractice: return "더 연습해봐요!"
        }
    }

    /// Pure function — deterministic mapping from similarity to grade.
    public static func from(similarity: Double) -> Grade {
        switch similarity {
        case 0.9...1.0: return .excellent
        case 0.7..<0.9: return .good
        case 0.5..<0.7: return .fair
        default: return .needsPractice
        }
    }
}

// MARK: - Feedback (pure functions)

public enum Feedback {
    /// Generate detailed feedback based on grade, confidence, and segment details. Pure function.
    public static func generate(
        grade: Grade,
        confidence: Double,
        segmentDetails: [PronunciationResult.SegmentDetail]
    ) -> String {
        let baseFeedback = baseFeedback(for: grade)
        let weakHint = weakSegmentHint(segmentDetails: segmentDetails)
        let confidenceHint = confidenceHint(confidence: confidence, grade: grade)

        return [baseFeedback, confidenceHint, weakHint]
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    static func baseFeedback(for grade: Grade) -> String {
        switch grade {
        case .excellent: return "완벽한 발음입니다!"
        case .good: return "좋은 발음이에요."
        case .fair: return "괜찮아요!"
        case .needsPractice: return "다시 한번 도전해보세요!"
        }
    }

    static func confidenceHint(confidence: Double, grade: Grade) -> String {
        guard grade != .excellent else { return "" }
        if confidence < 0.4 {
            return "음성이 불명확하게 들렸어요. 좀 더 또렷하게 발음해보세요."
        } else if confidence < 0.6 {
            return "발음 듣기를 활용해서 원어민 발음을 확인해보세요."
        }
        return ""
    }

    static func weakSegmentHint(segmentDetails: [PronunciationResult.SegmentDetail]) -> String {
        guard let weakest = segmentDetails.min(by: { $0.confidence < $1.confidence }),
              weakest.confidence < 0.5,
              segmentDetails.count > 1 else { return "" }
        return "'\(weakest.word)' 부분을 집중적으로 연습해보세요."
    }
}
