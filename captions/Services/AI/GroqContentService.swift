import Foundation

struct GroqContentService: AIContentService {
    let apiKey: String
    let sttMode: STTMode
    let whisperKit: WhisperKitTranscriptionService
    private let client = HTTPClient()

    func classifyContent(
        bundle: PipelineMediaBundle,
        language: AppLanguage,
        heuristicHint: ContentClassification
    ) async throws -> ContentClassification {
        guard !apiKey.isEmpty else { throw APIError.missingAPIKey(provider: "Groq") }

        let prompt = PromptBuilder.classificationPrompt(
            language: language,
            transcript: bundle.transcript ?? "",
            frameCount: bundle.frames.count,
            heuristicHint: heuristicHint
        )

        let (data, _) = try await client.data(for: makeChatRequest(prompt: prompt, system: "You classify video content. Respond only with valid JSON."))
        guard let text = extractChatContent(from: data) else {
            return heuristicHint.confidence > 0 ? heuristicHint : .unknown
        }
        do {
            return try JSONResponseParser.decodeClassification(from: text)
        } catch {
            if heuristicHint.confidence > 0.4 { return heuristicHint }
            throw error
        }
    }

    func analyzeAndGenerate(
        bundle: PipelineMediaBundle,
        language: AppLanguage,
        classification: ContentClassification
    ) async throws -> GenerationResult {
        guard !apiKey.isEmpty else { throw APIError.missingAPIKey(provider: "Groq") }

        let transcript = bundle.transcript ?? ""
        guard !transcript.isEmpty else { throw APIError.emptyTranscript }

        let prompt = PromptBuilder.groqGenerationPrompt(
            language: language,
            transcript: transcript,
            frameCount: bundle.frames.count,
            classification: classification
        )

        let (data, _) = try await client.data(for: makeChatRequest(prompt: prompt, system: "You respond only with valid JSON."))
        guard let content = extractChatContent(from: data) else { throw APIError.decodingFailed("Groq response shape") }

        let payload = try JSONResponseParser.decodeAIResponse(from: content)
        return GenerationResultBuilder.build(
            from: payload,
            language: language,
            provider: .groq,
            classification: classification
        )
    }

    func transcribe(audioURL: URL, language: AppLanguage) async throws -> String {
        try await transcribeWithGroq(audioURL: audioURL, language: language)
    }

    private func makeChatRequest(prompt: String, system: String) throws -> URLRequest {
        let url = URL(string: "https://api.groq.com/openai/v1/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": AppConstants.groqLLMModel,
            "messages": [
                ["role": "system", "content": system],
                ["role": "user", "content": prompt]
            ],
            "response_format": ["type": "json_object"],
            "temperature": 0.4
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }

    private func extractChatContent(from data: Data) -> String? {
        guard
            let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let choices = root["choices"] as? [[String: Any]],
            let message = choices.first?["message"] as? [String: Any],
            let content = message["content"] as? String
        else { return nil }
        return content
    }

    private func transcribeWithGroq(audioURL: URL, language: AppLanguage) async throws -> String {
        let url = URL(string: "https://api.groq.com/openai/v1/audio/transcriptions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.httpBody = try multipartBody(boundary: boundary, audioURL: audioURL, language: language)

        let (data, _) = try await client.data(for: request)
        guard
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let text = json["text"] as? String
        else { throw APIError.decodingFailed("Groq transcription") }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func multipartBody(boundary: String, audioURL: URL, language: AppLanguage) throws -> Data {
        var body = Data()
        func append(_ string: String) { body.append(Data(string.utf8)) }

        append("--\(boundary)\r\n")
        append("Content-Disposition: form-data; name=\"model\"\r\n\r\n")
        append("\(AppConstants.groqWhisperModel)\r\n")

        append("--\(boundary)\r\n")
        append("Content-Disposition: form-data; name=\"language\"\r\n\r\n")
        append("\(language.isoCode)\r\n")

        let audioData = try Data(contentsOf: audioURL)
        append("--\(boundary)\r\n")
        append("Content-Disposition: form-data; name=\"file\"; filename=\"audio.m4a\"\r\n")
        append("Content-Type: audio/mp4\r\n\r\n")
        body.append(audioData)
        append("\r\n--\(boundary)--\r\n")
        return body
    }
}
