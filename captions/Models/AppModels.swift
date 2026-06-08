import Foundation

enum AppLanguage: String, CaseIterable, Codable, Identifiable {
    case english, malayalam, tamil, hindi
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .english: "English"
        case .malayalam: "Malayalam"
        case .tamil: "Tamil"
        case .hindi: "Hindi"
        }
    }
    var isoCode: String {
        switch self {
        case .english: "en"
        case .malayalam: "ml"
        case .tamil: "ta"
        case .hindi: "hi"
        }
    }
}

enum AIProvider: String, CaseIterable, Codable, Identifiable {
    case gemini, groq
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .gemini: "Gemini (AI Studio)"
        case .groq: "Groq"
        }
    }
    var setupURL: URL {
        switch self {
        case .gemini: URL(string: "https://aistudio.google.com/apikey")!
        case .groq: URL(string: "https://console.groq.com/keys")!
        }
    }
}

enum STTMode: String, CaseIterable, Codable, Identifiable {
    case onDevice, cloud
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .onDevice: "On-Device (WhisperKit)"
        case .cloud: "Cloud (Groq Whisper)"
        }
    }
}

enum ProcessingStep: Int, CaseIterable, Identifiable {
    case uploading, extractingFrames, extractingAudio, transcribing, understanding, generating
    var id: Int { rawValue }
    var title: String {
        switch self {
        case .uploading: "Uploading Video"
        case .extractingFrames: "Extracting Frames"
        case .extractingAudio: "Extracting Audio"
        case .transcribing: "Converting Speech to Text"
        case .understanding: "Understanding Content"
        case .generating: "Generating Captions"
        }
    }

    var inProgressMessage: String {
        switch self {
        case .uploading:
            "Preparing your video…"
        case .extractingFrames:
            "Capturing key frames from the video…"
        case .extractingAudio:
            "Extracting audio track — this can take a moment…"
        case .transcribing:
            "Listening and converting speech to text — please wait…"
        case .understanding:
            "Detecting content type and theme (Islamic, music, etc.)…"
        case .generating:
            "Writing 10 click-worthy video titles and hashtags…"
        }
    }
}

struct VideoAnalysis: Codable, Equatable {
    let summary: String
    let mainTopic: String
    let targetAudience: String
    let emotionalTone: String
    let viralHooks: [String]
    let keywords: [String]
}

struct GenerationResult: Codable, Identifiable, Equatable {
    let id: UUID
    let createdAt: Date
    let language: AppLanguage
    let provider: AIProvider
    let contentClassification: ContentClassification?
    let analysis: VideoAnalysis
    let titles: [String]
    let captions: [String]
    let description: String
    let hashtags: [String]

    var hashtagsFormatted: String {
        hashtags.map { $0.hasPrefix("#") ? $0 : "#\($0)" }.joined(separator: " ")
    }

    var shareText: String {
        """
        YOUTUBE VIDEO TITLES:
        \(titles.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n"))

        HASHTAGS:
        \(hashtagsFormatted)
        """
    }
}

struct AIResponsePayload: Codable {
    let analysis: VideoAnalysis
    let titles: [String]
    let captions: [String]?
    let description: String?
    let hashtags: [String]
}

struct PipelineMediaBundle {
    let videoURL: URL
    let audioURL: URL
    let frames: [Data]
    var transcript: String?
}
