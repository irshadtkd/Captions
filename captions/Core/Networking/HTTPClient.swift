import Foundation

struct HTTPClient {
    func data(for request: URLRequest, maxRetries: Int = 3) async throws -> (Data, HTTPURLResponse) {
        var attempt = 0
        while attempt <= maxRetries {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }

            if http.statusCode == 429 {
                let retryAfter = http.value(forHTTPHeaderField: "Retry-After").flatMap(TimeInterval.init) ?? pow(2.0, Double(attempt + 1))
                if attempt < maxRetries {
                    try await Task.sleep(nanoseconds: UInt64(retryAfter * 1_000_000_000))
                    attempt += 1
                    continue
                }
                throw APIError.rateLimited(retryAfter: retryAfter)
            }

            guard (200 ... 299).contains(http.statusCode) else {
                let message = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw APIError.httpError(statusCode: http.statusCode, message: message)
            }
            return (data, http)
        }
        throw APIError.invalidResponse
    }
}
