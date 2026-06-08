import Foundation

/// Classifies video content using heuristics + AI for accurate caption steering.
struct ContentClassifier {
    let settings: SettingsStore
    let whisperKit: WhisperKitTranscriptionService
    private let heuristicThreshold: Double = 0.72

    func classify(
        bundle: PipelineMediaBundle,
        language: AppLanguage
    ) async throws -> ContentClassification {
        let transcript = bundle.transcript ?? ""
        let heuristic = ContentClassificationHeuristics.classify(
            transcript: transcript,
            frameCount: bundle.frames.count
        )

        if heuristic.confidence >= heuristicThreshold {
            return heuristic
        }

        let service = AIServiceFactory.make(settings: settings, whisperKit: whisperKit)
        return try await service.classifyContent(
            bundle: bundle,
            language: language,
            heuristicHint: heuristic
        )
    }
}
