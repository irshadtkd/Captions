import AVFoundation
import UIKit

struct FrameExtractionService {
    func extractFrames(from url: URL) async throws -> [Data] {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: AppConstants.frameJPEGMaxWidth, height: AppConstants.frameJPEGMaxWidth)

        var times: [CMTime] = []
        var t = 0.0
        while t < duration {
            times.append(CMTime(seconds: t, preferredTimescale: 600))
            t += AppConstants.frameIntervalSeconds
        }
        if times.isEmpty { times = [.zero] }

        let sampled = sample(times, max: AppConstants.maxFramesForAI)
        var frames: [Data] = []
        for time in sampled {
            let image = try await image(at: time, generator: generator)
            if let data = image.jpegData(compressionQuality: 0.7) {
                frames.append(data)
            }
        }
        return frames
    }

    private func sample(_ times: [CMTime], max: Int) -> [CMTime] {
        guard times.count > max else { return times }
        let step = Double(times.count) / Double(max)
        return (0..<max).map { i in times[min(Int(Double(i) * step), times.count - 1)] }
    }

    private func image(at time: CMTime, generator: AVAssetImageGenerator) async throws -> UIImage {
        try await withCheckedThrowingContinuation { continuation in
            generator.generateCGImagesAsynchronously(forTimes: [NSValue(time: time)]) { _, cgImage, _, result, error in
                if let cgImage {
                    continuation.resume(returning: UIImage(cgImage: cgImage))
                } else if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(throwing: APIError.invalidResponse)
                }
            }
        }
    }
}
