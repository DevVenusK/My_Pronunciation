import Foundation
import PronunciationCore

/// Static word data. All access is through pure functions — no mutable state.
public enum WordData {

    // MARK: - Basic Words

    public static let basicWords: [Word] = [
        Word(english: "Apple", phonetic: "/ˈæp.əl/", meaning: "사과", category: .basic),
        Word(english: "Water", phonetic: "/ˈwɔː.tər/", meaning: "물", category: .basic),
        Word(english: "Hello", phonetic: "/heˈloʊ/", meaning: "안녕하세요", category: .basic),
        Word(english: "Thank you", phonetic: "/θæŋk juː/", meaning: "감사합니다", category: .basic),
        Word(english: "School", phonetic: "/skuːl/", meaning: "학교", category: .basic),
        Word(english: "Book", phonetic: "/bʊk/", meaning: "책", category: .basic),
        Word(english: "Friend", phonetic: "/frend/", meaning: "친구", category: .basic),
        Word(english: "Family", phonetic: "/ˈfæm.əl.i/", meaning: "가족", category: .basic),
        Word(english: "Music", phonetic: "/ˈmjuː.zɪk/", meaning: "음악", category: .basic),
        Word(english: "Happy", phonetic: "/ˈhæp.i/", meaning: "행복한", category: .basic),
        Word(english: "Beautiful", phonetic: "/ˈbjuː.tɪ.fəl/", meaning: "아름다운", category: .basic),
        Word(english: "Student", phonetic: "/ˈstuː.dənt/", meaning: "학생", category: .basic),
        Word(english: "Teacher", phonetic: "/ˈtiː.tʃər/", meaning: "선생님", category: .basic),
        Word(english: "Computer", phonetic: "/kəmˈpjuː.tər/", meaning: "컴퓨터", category: .basic),
        Word(english: "Morning", phonetic: "/ˈmɔːr.nɪŋ/", meaning: "아침", category: .basic),
    ]

    // MARK: - Intermediate Words

    public static let intermediateWords: [Word] = [
        Word(english: "Environment", phonetic: "/ɪnˈvaɪ.rən.mənt/", meaning: "환경", category: .intermediate),
        Word(english: "Experience", phonetic: "/ɪkˈspɪr.i.əns/", meaning: "경험", category: .intermediate),
        Word(english: "Restaurant", phonetic: "/ˈres.tə.rɑːnt/", meaning: "식당", category: .intermediate),
        Word(english: "Comfortable", phonetic: "/ˈkʌm.fər.tə.bəl/", meaning: "편안한", category: .intermediate),
        Word(english: "Necessary", phonetic: "/ˈnes.ə.ser.i/", meaning: "필요한", category: .intermediate),
        Word(english: "Temperature", phonetic: "/ˈtem.prə.tʃər/", meaning: "온도", category: .intermediate),
        Word(english: "Interesting", phonetic: "/ˈɪn.trəs.tɪŋ/", meaning: "흥미로운", category: .intermediate),
        Word(english: "Opportunity", phonetic: "/ˌɑː.pərˈtuː.nə.ti/", meaning: "기회", category: .intermediate),
        Word(english: "Vocabulary", phonetic: "/voʊˈkæb.jə.ler.i/", meaning: "어휘", category: .intermediate),
        Word(english: "Wednesday", phonetic: "/ˈwenz.deɪ/", meaning: "수요일", category: .intermediate),
        Word(english: "Photograph", phonetic: "/ˈfoʊ.tə.ɡræf/", meaning: "사진", category: .intermediate),
        Word(english: "Determine", phonetic: "/dɪˈtɜːr.mɪn/", meaning: "결정하다", category: .intermediate),
        Word(english: "Appreciate", phonetic: "/əˈpriː.ʃi.eɪt/", meaning: "감사하다", category: .intermediate),
        Word(english: "Imagine", phonetic: "/ɪˈmædʒ.ɪn/", meaning: "상상하다", category: .intermediate),
        Word(english: "Knowledge", phonetic: "/ˈnɑː.lɪdʒ/", meaning: "지식", category: .intermediate),
    ]

    // MARK: - Advanced Words

    public static let advancedWords: [Word] = [
        Word(english: "Entrepreneur", phonetic: "/ˌɑːn.trə.prəˈnɜːr/", meaning: "기업가", category: .advanced),
        Word(english: "Phenomenon", phonetic: "/fəˈnɑː.mə.nɑːn/", meaning: "현상", category: .advanced),
        Word(english: "Sophisticated", phonetic: "/səˈfɪs.tɪ.keɪ.tɪd/", meaning: "세련된", category: .advanced),
        Word(english: "Pronunciation", phonetic: "/prəˌnʌn.siˈeɪ.ʃən/", meaning: "발음", category: .advanced),
        Word(english: "Particularly", phonetic: "/pərˈtɪk.jə.lər.li/", meaning: "특히", category: .advanced),
        Word(english: "Exaggerate", phonetic: "/ɪɡˈzædʒ.ə.reɪt/", meaning: "과장하다", category: .advanced),
        Word(english: "Conscience", phonetic: "/ˈkɑːn.ʃəns/", meaning: "양심", category: .advanced),
        Word(english: "Hierarchy", phonetic: "/ˈhaɪ.rɑːr.ki/", meaning: "계층", category: .advanced),
        Word(english: "Thoroughly", phonetic: "/ˈθɜːr.oʊ.li/", meaning: "철저히", category: .advanced),
        Word(english: "Archaeology", phonetic: "/ˌɑːr.kiˈɑː.lə.dʒi/", meaning: "고고학", category: .advanced),
        Word(english: "Miscellaneous", phonetic: "/ˌmɪs.əˈleɪ.ni.əs/", meaning: "다양한", category: .advanced),
        Word(english: "Onomatopoeia", phonetic: "/ˌɑː.nə.mæt.əˈpiː.ə/", meaning: "의성어", category: .advanced),
        Word(english: "Simultaneously", phonetic: "/ˌsaɪ.məlˈteɪ.ni.əs.li/", meaning: "동시에", category: .advanced),
        Word(english: "Unequivocally", phonetic: "/ˌʌn.ɪˈkwɪv.ə.kəl.i/", meaning: "명백하게", category: .advanced),
        Word(english: "Quintessential", phonetic: "/ˌkwɪn.tɪˈsen.ʃəl/", meaning: "전형적인", category: .advanced),
    ]

    // MARK: - Sentences

    public static let sentenceWords: [Word] = [
        Word(english: "How are you?", phonetic: "/haʊ ɑːr juː/", meaning: "어떻게 지내세요?", category: .sentences),
        Word(english: "Nice to meet you.", phonetic: "/naɪs tuː miːt juː/", meaning: "만나서 반갑습니다.", category: .sentences),
        Word(english: "What time is it?", phonetic: "/wɑːt taɪm ɪz ɪt/", meaning: "몇 시인가요?", category: .sentences),
        Word(english: "I appreciate your help.", phonetic: "/aɪ əˈpriːʃieɪt jɔːr help/", meaning: "도움에 감사드립니다.", category: .sentences),
        Word(english: "Could you repeat that?", phonetic: "/kʊd juː rɪˈpiːt ðæt/", meaning: "다시 말씀해 주시겠어요?", category: .sentences),
        Word(english: "Where is the nearest station?", phonetic: "/wɛr ɪz ðə nɪrɪst ˈsteɪʃən/", meaning: "가장 가까운 역이 어디인가요?", category: .sentences),
        Word(english: "I would like to order.", phonetic: "/aɪ wʊd laɪk tuː ˈɔːrdər/", meaning: "주문하고 싶습니다.", category: .sentences),
        Word(english: "The weather is beautiful today.", phonetic: "/ðə ˈwɛðər ɪz ˈbjuːtɪfəl təˈdeɪ/", meaning: "오늘 날씨가 아름답습니다.", category: .sentences),
        Word(english: "Practice makes perfect.", phonetic: "/ˈpræktɪs meɪks ˈpɜːrfɪkt/", meaning: "연습이 완벽을 만든다.", category: .sentences),
        Word(english: "Let me think about it.", phonetic: "/lɛt miː θɪŋk əˈbaʊt ɪt/", meaning: "생각해 볼게요.", category: .sentences),
    ]

    /// All words combined. Pure computed property.
    public static let allWords: [Word] = basicWords + intermediateWords + advancedWords + sentenceWords
}
