import Foundation
import WhisperKit

@MainActor
final class WhisperKitTranscriptionService {
    private var whisperKit: WhisperKit?
    private var modelName: String

    init(modelName: String) {
        self.modelName = modelName
    }

    func updateModel(_ name: String) {
        modelName = name
        whisperKit = nil
    }

    func transcribe(audioURL: URL, language: AppLanguage) async throws -> String {
        if whisperKit == nil {
            whisperKit = try await WhisperKit(WhisperKitConfig(model: modelName))
        }
        guard let whisperKit else { throw APIError.invalidResponse }

        let results = try await whisperKit.transcribe(
            audioPath: audioURL.path,
            decodeOptions: DecodingOptions(language: language.isoCode)
        )
        let text = results.map(\.text).joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw APIError.emptyTranscript }
        return text
    }
}
