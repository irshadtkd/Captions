import Foundation

struct GeminiContentService: AIContentService {
    let apiKey: String
    private let client = HTTPClient()

    func classifyContent(
        bundle: PipelineMediaBundle,
        language: AppLanguage,
        heuristicHint: ContentClassification
    ) async throws -> ContentClassification {
        guard !apiKey.isEmpty else { throw APIError.missingAPIKey(provider: "Gemini") }

        let prompt = PromptBuilder.classificationPrompt(
            language: language,
            transcript: bundle.transcript ?? "",
            frameCount: bundle.frames.count,
            heuristicHint: heuristicHint
        )

        let (data, _) = try await client.data(for: makeRequest(prompt: prompt, bundle: bundle))
        return try parseClassification(data: data, fallback: heuristicHint)
    }

    func analyzeAndGenerate(
        bundle: PipelineMediaBundle,
        language: AppLanguage,
        classification: ContentClassification
    ) async throws -> GenerationResult {
        guard !apiKey.isEmpty else { throw APIError.missingAPIKey(provider: "Gemini") }

        let prompt = PromptBuilder.generationPrompt(
            language: language,
            transcript: bundle.transcript ?? "",
            frameCount: bundle.frames.count,
            classification: classification
        )

        let (data, _) = try await client.data(for: makeRequest(prompt: prompt, bundle: bundle))
        return try parseGeneration(data: data, language: language, classification: classification)
    }

    private func makeRequest(prompt: String, bundle: PipelineMediaBundle) throws -> URLRequest {
        let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(AppConstants.geminiModel):generateContent?key=\(apiKey)")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var parts: [[String: Any]] = [["text": prompt]]
        for frame in bundle.frames {
            parts.append([
                "inline_data": [
                    "mime_type": "image/jpeg",
                    "data": frame.base64EncodedString()
                ]
            ])
        }
        if let audioData = try? Data(contentsOf: bundle.audioURL) {
            parts.append([
                "inline_data": [
                    "mime_type": "audio/mp4",
                    "data": audioData.base64EncodedString()
                ]
            ])
        }

        let body: [String: Any] = [
            "contents": [["parts": parts]],
            "generationConfig": ["responseMimeType": "application/json"]
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }

    private func parseClassification(data: Data, fallback: ContentClassification) throws -> ContentClassification {
        guard let text = extractText(from: data) else {
            return fallback.confidence > 0 ? fallback : .unknown
        }
        do {
            return try JSONResponseParser.decodeClassification(from: text)
        } catch {
            if fallback.confidence > 0.4 { return fallback }
            throw error
        }
    }

    private func parseGeneration(
        data: Data,
        language: AppLanguage,
        classification: ContentClassification
    ) throws -> GenerationResult {
        guard let text = extractText(from: data) else { throw APIError.decodingFailed("Gemini response shape") }
        let payload = try JSONResponseParser.decodeAIResponse(from: text)
        return GenerationResultBuilder.build(
            from: payload,
            language: language,
            provider: .gemini,
            classification: classification
        )
    }

    private func extractText(from data: Data) -> String? {
        guard
            let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let candidates = root["candidates"] as? [[String: Any]],
            let content = candidates.first?["content"] as? [String: Any],
            let parts = content["parts"] as? [[String: Any]],
            let text = parts.first?["text"] as? String
        else { return nil }
        return text
    }
}
