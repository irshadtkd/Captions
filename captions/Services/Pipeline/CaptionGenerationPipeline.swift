import Foundation

struct CaptionGenerationPipeline {
    let settings: SettingsStore
    let whisperKit: WhisperKitTranscriptionService
    private let validator = VideoValidationService()
    private let frameExtractor = FrameExtractionService()
    private let audioExtractor = AudioExtractionService()

    func generate(
        videoURL: URL,
        language: AppLanguage,
        cachedAnalysis: VideoAnalysis? = nil,
        cachedClassification: ContentClassification? = nil,
        cachedTranscript: String? = nil,
        onStep: @escaping @Sendable (ProcessingStep) async -> Void
    ) async throws -> GenerationResult {
        await onStep(.uploading)
        _ = try await validator.validate(url: videoURL)

        await onStep(.extractingFrames)
        let frames = try await frameExtractor.extractFrames(from: videoURL)

        await onStep(.extractingAudio)
        let audioURL = try await audioExtractor.extractAudio(from: videoURL)
        defer { try? FileManager.default.removeItem(at: audioURL) }

        var bundle = PipelineMediaBundle(videoURL: videoURL, audioURL: audioURL, frames: frames)

        if let cachedTranscript {
            bundle.transcript = cachedTranscript
        } else {
            await onStep(.transcribing)
            bundle.transcript = try await transcribeForContext(bundle: bundle, language: language)
        }

        let classifier = ContentClassifier(settings: settings, whisperKit: whisperKit)
        let service = AIServiceFactory.make(settings: settings, whisperKit: whisperKit)

        let classification: ContentClassification
        if let cachedClassification {
            classification = cachedClassification
        } else {
            await onStep(.understanding)
            classification = try await classifier.classify(bundle: bundle, language: language)
        }

        if let cachedAnalysis {
            await onStep(.generating)
            return try await regenerate(
                from: cachedAnalysis,
                bundle: bundle,
                language: language,
                classification: classification,
                service: service
            )
        }

        await onStep(.generating)
        return try await service.analyzeAndGenerate(
            bundle: bundle,
            language: language,
            classification: classification
        )
    }

    /// Builds transcript for classification — Gemini and Groq both benefit from lyrics in text.
    private func transcribeForContext(
        bundle: PipelineMediaBundle,
        language: AppLanguage
    ) async throws -> String? {
        switch settings.aiProvider {
        case .gemini:
            if let text = try? await whisperKit.transcribe(audioURL: bundle.audioURL, language: language),
               !text.isEmpty {
                return text
            }
            return nil

        case .groq:
            switch settings.sttMode {
            case .onDevice:
                return try await whisperKit.transcribe(audioURL: bundle.audioURL, language: language)
            case .cloud:
                let groq = GroqContentService(
                    apiKey: settings.groqAPIKey,
                    sttMode: settings.sttMode,
                    whisperKit: whisperKit
                )
                return try await groq.transcribe(audioURL: bundle.audioURL, language: language)
            }
        }
    }

    private func regenerate(
        from analysis: VideoAnalysis,
        bundle: PipelineMediaBundle,
        language: AppLanguage,
        classification: ContentClassification,
        service: AIContentService
    ) async throws -> GenerationResult {
        var regenBundle = bundle
        let prior = bundle.transcript ?? ""
        regenBundle.transcript = prior + "\n\nPrior analysis summary:\n" + analysis.summary
        return try await service.analyzeAndGenerate(
            bundle: regenBundle,
            language: language,
            classification: classification
        )
    }
}
