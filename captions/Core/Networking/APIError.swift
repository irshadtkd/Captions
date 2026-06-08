import Foundation

enum APIError: LocalizedError {
    case missingAPIKey(provider: String)
    case invalidResponse
    case httpError(statusCode: Int, message: String)
    case rateLimited(retryAfter: TimeInterval?)
    case decodingFailed(String)
    case emptyTranscript
    case videoValidation(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey(let provider):
            return "Add your free \(provider) API key in Settings."
        case .invalidResponse:
            return "The AI service returned an unexpected response."
        case .httpError(let code, let message):
            return "Request failed (\(code)): \(message)"
        case .rateLimited(let retryAfter):
            if let retryAfter {
                return "Free tier rate limit reached. Try again in \(Int(retryAfter)) seconds or switch provider."
            }
            return "Free tier rate limit reached. Try again later or switch provider."
        case .decodingFailed(let detail):
            return "Could not read AI response: \(detail)"
        case .emptyTranscript:
            return "No speech detected. Try Gemini mode for visual Shorts."
        case .videoValidation(let message):
            return message
        }
    }
}
