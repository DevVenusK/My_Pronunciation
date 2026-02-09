import Foundation

/// Result of a pronunciation evaluation — an immutable value type.
public struct PronunciationResult: Equatable, Sendable {
    public let similarity: Double
    public let targetWord: String
    public let recognizedWord: String

    public init(similarity: Double, targetWord: String, recognizedWord: String) {
        self.similarity = similarity
        self.targetWord = targetWord
        self.recognizedWord = recognizedWord
    }
}

// MARK: - Pure computed properties (derived from data, no side effects)

public extension PronunciationResult {
    var similarityPercent: Int { Int(similarity * 100) }
    var isCorrect: Bool { similarity >= 0.7 }
    var grade: Grade { Grade.from(similarity: similarity) }
    var feedback: String { grade.feedback }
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

    public var feedback: String {
        switch self {
        case .excellent: return "완벽한 발음입니다!"
        case .good: return "좋은 발음이에요. 조금만 더 연습하면 완벽해질 거예요!"
        case .fair: return "괜찮아요! 발음 듣기를 활용해서 원어민 발음을 들어보세요."
        case .needsPractice: return "다시 한번 도전해보세요! 발음 듣기로 정확한 발음을 확인해보세요."
        }
    }
}
