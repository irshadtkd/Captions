import AVFoundation
import Foundation
import UniformTypeIdentifiers

struct VideoValidationService {
    func validate(url: URL) async throws -> (duration: Double, hasAudio: Bool) {
        let values = try url.resourceValues(forKeys: [.fileSizeKey, .contentTypeKey])
        if let size = values.fileSize, Int64(size) > AppConstants.maxVideoBytes {
            throw APIError.videoValidation("Video must be 200 MB or smaller.")
        }

        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        guard duration.isFinite, duration > 0 else {
            throw APIError.videoValidation("Could not read video duration.")
        }
        if duration > AppConstants.maxVideoDurationSeconds {
            throw APIError.videoValidation("Video must be \(Int(AppConstants.maxVideoDurationSeconds)) seconds or shorter for free tier.")
        }

        let tracks = try await asset.loadTracks(withMediaType: .audio)
        return (duration, !tracks.isEmpty)
    }
}
