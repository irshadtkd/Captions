import Foundation

enum AIServiceFactory {
    static func make(settings: SettingsStore, whisperKit: WhisperKitTranscriptionService) -> AIContentService {
        switch settings.aiProvider {
        case .gemini:
            return GeminiContentService(apiKey: settings.geminiAPIKey)
        case .groq:
            return GroqContentService(
                apiKey: settings.groqAPIKey,
                sttMode: settings.sttMode,
                whisperKit: whisperKit
            )
        }
    }
}
