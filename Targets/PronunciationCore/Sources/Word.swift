import Foundation

/// A word or sentence to practice pronunciation.
public struct Word: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let english: String
    public let phonetic: String
    public let meaning: String
    public let category: Category

    public init(
        id: UUID = UUID(),
        english: String,
        phonetic: String,
        meaning: String,
        category: Category
    ) {
        self.id = id
        self.english = english
        self.phonetic = phonetic
        self.meaning = meaning
        self.category = category
    }
}

// MARK: - Category

public enum Category: String, CaseIterable, Sendable {
    case basic = "기본 단어"
    case intermediate = "중급 단어"
    case advanced = "고급 단어"
    case sentences = "문장"
}
