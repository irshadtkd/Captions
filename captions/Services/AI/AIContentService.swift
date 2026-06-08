import Foundation

protocol AIContentService {
    func classifyContent(
        bundle: PipelineMediaBundle,
        language: AppLanguage,
        heuristicHint: ContentClassification
    ) async throws -> ContentClassification

    func analyzeAndGenerate(
        bundle: PipelineMediaBundle,
        language: AppLanguage,
        classification: ContentClassification
    ) async throws -> GenerationResult
}
