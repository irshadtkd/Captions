import Foundation

enum JSONResponseParser {
    static func decodeClassification(from text: String) throws -> ContentClassification {
        let jsonString = extractJSONObject(from: text.trimmingCharacters(in: .whitespacesAndNewlines))
        guard let data = jsonString.data(using: .utf8) else {
            throw APIError.decodingFailed("Invalid UTF-8")
        }
        let response = try JSONDecoder().decode(ClassificationResponse.self, from: data)
        return response.classification.toClassification(source: "ai")
    }

    static func decodeAIResponse(from text: String) throws -> AIResponsePayload {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let jsonString = extractJSONObject(from: trimmed)
        guard let data = jsonString.data(using: .utf8) else {
            throw APIError.decodingFailed("Invalid UTF-8")
        }
        return try JSONDecoder().decode(AIResponsePayload.self, from: data)
    }

    private static func extractJSONObject(from text: String) -> String {
        if text.hasPrefix("{") { return text }
        if let start = text.firstIndex(of: "{"), let end = text.lastIndex(of: "}") {
            return String(text[start ... end])
        }
        return text
    }
}
