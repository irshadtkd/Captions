import AVFoundation
import Foundation

struct AudioExtractionService {
    func extractAudio(from videoURL: URL) async throws -> URL {
        let asset = AVURLAsset(url: videoURL)
        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("m4a")

        guard let session = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            throw APIError.invalidResponse
        }
        session.outputURL = outputURL
        session.outputFileType = .m4a

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            session.exportAsynchronously {
                if let error = session.error {
                    continuation.resume(throwing: error)
                } else if session.status == .completed {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: APIError.invalidResponse)
                }
            }
        }
        return outputURL
    }
}
