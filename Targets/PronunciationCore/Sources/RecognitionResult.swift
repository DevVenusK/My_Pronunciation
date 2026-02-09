import Foundation

/// Segment-level recognition detail — captures per-word confidence from the speech engine.
public struct RecognitionSegment: Equatable, Sendable {
    public let text: String
    public let confidence: Float
    public let duration: TimeInterval
    public let timestamp: TimeInterval

    public init(text: String, confidence: Float, duration: TimeInterval, timestamp: TimeInterval) {
        self.text = text
        self.confidence = confidence
        self.duration = duration
        self.timestamp = timestamp
    }
}

/// Rich speech recognition result — carries confidence data alongside the recognized text.
public struct RecognitionResult: Equatable, Sendable {
    public let text: String
    public let segments: [RecognitionSegment]
    public let alternativeTexts: [String]

    public init(text: String, segments: [RecognitionSegment], alternativeTexts: [String] = []) {
        self.text = text
        self.segments = segments
        self.alternativeTexts = alternativeTexts
    }

    /// Empty result when nothing was recognized.
    public static let empty = RecognitionResult(text: "", segments: [], alternativeTexts: [])
}

// MARK: - Pure computed properties

public extension RecognitionResult {
    /// Average confidence across all segments. Pure.
    var averageConfidence: Float {
        guard !segments.isEmpty else { return 0 }
        return segments.reduce(Float(0)) { $0 + $1.confidence } / Float(segments.count)
    }

    /// Lowest confidence segment — the weakest pronunciation point. Pure.
    var weakestSegment: RecognitionSegment? {
        segments.min(by: { $0.confidence < $1.confidence })
    }

    /// Whether the engine recognized any speech at all. Pure.
    var hasContent: Bool { !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}

// MARK: - Pure helper functions

public enum RecognitionAnalysis {
    /// Identify segments below a confidence threshold. Pure function.
    public static func weakSegments(
        in result: RecognitionResult,
        threshold: Float = 0.5
    ) -> [RecognitionSegment] {
        result.segments.filter { $0.confidence < threshold }
    }

    /// Build a per-segment confidence summary string. Pure function.
    public static func confidenceSummary(of result: RecognitionResult) -> String {
        result.segments
            .map { "\($0.text): \(Int($0.confidence * 100))%" }
            .joined(separator: ", ")
    }
}
