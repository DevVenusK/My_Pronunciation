import SwiftUI
import PronunciationCore

public struct WordCardView: View {
    public let word: Word?

    public init(word: Word?) {
        self.word = word
    }

    public var body: some View {
        VStack(spacing: 12) {
            if let word {
                Text(word.english)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)

                Text(word.phonetic)
                    .font(.system(size: 18, design: .monospaced))
                    .foregroundStyle(.secondary)

                Text(word.meaning)
                    .font(.system(size: 16))
                    .foregroundStyle(.secondary)
            } else {
                Text("시작하려면 '다음' 버튼을 눌러주세요")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        )
        .padding(.horizontal)
    }
}
