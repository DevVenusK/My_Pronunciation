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

            // Combined score bar
            scoreBar(label: "종합 점수", value: result.combinedScore, percent: result.combinedScorePercent)

            // Detailed breakdown
            HStack(spacing: 16) {
                miniScore(label: "텍스트 유사도", percent: result.similarityPercent)
                miniScore(label: "음성 신뢰도", percent: result.confidencePercent)
            }

            // Per-segment confidence (word-by-word breakdown)
            if !result.segmentDetails.isEmpty {
                segmentBreakdown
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

    // MARK: - Subviews

    private func scoreBar(label: String, value: Double, percent: Int) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(percent)%")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(gradeColor)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gray.opacity(0.2))

                    RoundedRectangle(cornerRadius: 6)
                        .fill(gradeColor)
                        .frame(width: geometry.size.width * value)
                }
            }
            .frame(height: 12)
        }
    }

    private func miniScore(label: String, percent: Int) -> some View {
        VStack(spacing: 4) {
            Text("\(percent)%")
                .font(.headline.weight(.bold).monospacedDigit())
                .foregroundStyle(colorForPercent(percent))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.gray.opacity(0.08))
        )
    }

    private var segmentBreakdown: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("단어별 신뢰도")
                .font(.caption)
                .foregroundStyle(.secondary)

            FlowLayout(spacing: 6) {
                ForEach(Array(result.segmentDetails.enumerated()), id: \.offset) { _, segment in
                    segmentChip(segment)
                }
            }
        }
    }

    private func segmentChip(_ segment: PronunciationResult.SegmentDetail) -> some View {
        let percent = Int(segment.confidence * 100)
        return HStack(spacing: 4) {
            Text(segment.word)
                .font(.caption.weight(.medium))
            Text("\(percent)%")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(colorForPercent(percent))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(colorForPercent(percent).opacity(0.12))
        )
    }

    // MARK: - Pure computed properties

    private var gradeEmoji: String {
        switch result.grade {
        case .excellent: return "🎉"
        case .good: return "👍"
        case .fair: return "💪"
        case .needsPractice: return "📝"
        }
    }

    private var gradeColor: Color {
        colorForPercent(result.combinedScorePercent)
    }

    private func colorForPercent(_ percent: Int) -> Color {
        switch percent {
        case 90...100: return .green
        case 70..<90: return .blue
        case 50..<70: return .orange
        default: return .red
        }
    }
}

// MARK: - FlowLayout (simple wrapping layout for segment chips)

struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        var height: CGFloat = 0
        for (index, row) in rows.enumerated() {
            let rowHeight = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            height += rowHeight
            if index < rows.count - 1 { height += spacing }
        }
        return CGSize(width: proposal.width ?? 0, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        var y = bounds.minY
        for row in rows {
            let rowHeight = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            var x = bounds.minX
            for subview in row {
                let size = subview.sizeThatFits(.unspecified)
                subview.place(at: CGPoint(x: x, y: y), proposal: .init(width: size.width, height: size.height))
                x += size.width + spacing
            }
            y += rowHeight + spacing
        }
    }

    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[LayoutSubviews.Element]] {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[LayoutSubviews.Element]] = [[]]
        var currentWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentWidth + size.width + spacing > maxWidth, !rows[rows.count - 1].isEmpty {
                rows.append([])
                currentWidth = 0
            }
            rows[rows.count - 1].append(subview)
            currentWidth += size.width + spacing
        }
        return rows
    }
}
