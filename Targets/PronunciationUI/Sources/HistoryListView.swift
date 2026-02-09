import SwiftUI
import PronunciationCore

public struct HistoryListView: View {
    public let entries: [HistoryEntry]

    public init(entries: [HistoryEntry]) {
        self.entries = entries
    }

    public var body: some View {
        if entries.isEmpty {
            emptyState
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("연습 기록")
                    .font(.headline)
                    .padding(.horizontal)

                ForEach(entries.reversed()) { entry in
                    historyRow(entry)
                }
            }
        }
    }

    // MARK: - Subviews

    private var emptyState: some View {
        Text("아직 연습 기록이 없습니다")
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity)
            .padding()
    }

    private func historyRow(_ entry: HistoryEntry) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.word.english)
                    .font(.subheadline.weight(.medium))
                Text(entry.result.recognizedWord)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(entry.result.similarityPercent)%")
                .font(.subheadline.weight(.bold).monospacedDigit())
                .foregroundStyle(colorForGrade(entry.result.grade))

            gradeIcon(entry.result.grade)
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }

    // MARK: - Pure helper functions

    private func colorForGrade(_ grade: Grade) -> Color {
        switch grade {
        case .excellent: return .green
        case .good: return .blue
        case .fair: return .orange
        case .needsPractice: return .red
        }
    }

    private func gradeIcon(_ grade: Grade) -> some View {
        Image(systemName: grade == .excellent || grade == .good ? "checkmark.circle.fill" : "xmark.circle.fill")
            .foregroundStyle(colorForGrade(grade))
    }
}
