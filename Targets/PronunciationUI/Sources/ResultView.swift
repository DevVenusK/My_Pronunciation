import SwiftUI
import PronunciationCore

public struct ResultView: View {
    public let result: PronunciationResult

    public init(result: PronunciationResult) {
        self.result = result
    }

    public var body: some View {
        VStack(spacing: 16) {
            // Grade icon and label
            Text(gradeEmoji)
                .font(.system(size: 48))

            Text(result.grade.label)
                .font(.title2.weight(.bold))
                .foregroundStyle(gradeColor)

            // Recognized text
            VStack(spacing: 4) {
                Text("인식된 발음")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(result.recognizedWord)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.primary)
            }

            // Similarity bar
            VStack(spacing: 8) {
                HStack {
                    Text("유사도")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(result.similarityPercent)%")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(gradeColor)
                }

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.gray.opacity(0.2))

                        RoundedRectangle(cornerRadius: 6)
                            .fill(gradeColor)
                            .frame(width: geometry.size.width * result.similarity)
                    }
                }
                .frame(height: 12)
            }

            // Feedback text
            Text(result.feedback)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        )
        .padding(.horizontal)
    }

    // MARK: - Pure computed properties (derived from result)

    private var gradeEmoji: String {
        switch result.grade {
        case .excellent: return "🎉"
        case .good: return "👍"
        case .fair: return "💪"
        case .needsPractice: return "📝"
        }
    }

    private var gradeColor: Color {
        switch result.grade {
        case .excellent: return .green
        case .good: return .blue
        case .fair: return .orange
        case .needsPractice: return .red
        }
    }
}
