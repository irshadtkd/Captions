import Foundation

/// High-level content bucket used to steer caption generation.
enum ContentCategory: String, Codable, CaseIterable {
    case islamicNasheedMadheena = "islamic_nasheed_madheena"
    case islamicQuranRecitation = "islamic_quran_recitation"
    case islamicLectureDua = "islamic_lecture_dua"
    case islamicGeneral = "islamic_general"
    case musicSong = "music_song"
    case educationTutorial = "education_tutorial"
    case comedyEntertainment = "comedy_entertainment"
    case lifestyleVlog = "lifestyle_vlog"
    case natureEnvironment = "nature_environment"
    case foodCooking = "food_cooking"
    case sportsFitness = "sports_fitness"
    case newsInformation = "news_information"
    case gaming
    case other

    var displayName: String {
        switch self {
        case .islamicNasheedMadheena: "Islamic Nasheed / Madheena"
        case .islamicQuranRecitation: "Quran Recitation"
        case .islamicLectureDua: "Islamic Lecture / Dua"
        case .islamicGeneral: "Islamic / Religious"
        case .musicSong: "Music / Song"
        case .educationTutorial: "Education / Tutorial"
        case .comedyEntertainment: "Comedy / Entertainment"
        case .lifestyleVlog: "Lifestyle / Vlog"
        case .natureEnvironment: "Nature / Environment"
        case .foodCooking: "Food / Cooking"
        case .sportsFitness: "Sports / Fitness"
        case .newsInformation: "News / Information"
        case .gaming: "Gaming"
        case .other: "General"
        }
    }

    var isIslamic: Bool {
        switch self {
        case .islamicNasheedMadheena, .islamicQuranRecitation, .islamicLectureDua, .islamicGeneral:
            true
        default:
            false
        }
    }
}

struct ContentClassification: Codable, Equatable {
    let category: ContentCategory
    let confidence: Double
    let subcategory: String
    let contentSummary: String
    let primaryTheme: String
    let audioSignals: [String]
    let visualSignals: [String]
    let avoidMisclassification: [String]
    let keywords: [String]
    let source: String

    static let unknown = ContentClassification(
        category: .other,
        confidence: 0,
        subcategory: "Unknown",
        contentSummary: "",
        primaryTheme: "",
        audioSignals: [],
        visualSignals: [],
        avoidMisclassification: [],
        keywords: [],
        source: "default"
    )
}

struct ClassificationResponse: Codable {
    let classification: ContentClassificationPayload
}

struct ContentClassificationPayload: Codable {
    let category: String
    let confidence: Double
    let subcategory: String
    let contentSummary: String
    let primaryTheme: String
    let audioSignals: [String]
    let visualSignals: [String]
    let avoidMisclassification: [String]
    let keywords: [String]

    func toClassification(source: String) -> ContentClassification {
        ContentClassification(
            category: ContentCategory(rawValue: category) ?? .other,
            confidence: min(max(confidence, 0), 1),
            subcategory: subcategory,
            contentSummary: contentSummary,
            primaryTheme: primaryTheme,
            audioSignals: audioSignals,
            visualSignals: visualSignals,
            avoidMisclassification: avoidMisclassification,
            keywords: keywords,
            source: source
        )
    }
}
