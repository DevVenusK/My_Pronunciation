import SwiftUI
import PronunciationCore

public struct ScoreBoardView: View {
    public let score: ScoreState

    public init(score: ScoreState) {
        self.score = score
    }

    public var body: some View {
        HStack(spacing: 0) {
            scoreItem(label: "시도", value: "\(score.attempts)")
            divider
            scoreItem(label: "정답", value: "\(score.correctCount)")
            divider
            scoreItem(label: "정확도", value: "\(score.accuracyPercent)%")
        }
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
        )
        .padding(.horizontal)
    }

    // MARK: - Subviews

    private func scoreItem(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2.weight(.bold).monospacedDigit())
                .foregroundStyle(.primary)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .frame(width: 1, height: 36)
    }
}
