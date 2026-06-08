import Foundation
import CoreGraphics

enum AppConstants {
    static let maxVideoBytes: Int64 = 200 * 1024 * 1024
    static let maxVideoDurationSeconds: Double = 90
    static let frameIntervalSeconds: Double = 2
    static let maxFramesForAI = 12
    static let frameJPEGMaxWidth: CGFloat = 512
    static let geminiModel = "gemini-2.0-flash"
    static let groqWhisperModel = "whisper-large-v3-turbo"
    static let groqLLMModel = "llama-3.3-70b-versatile"
    static let defaultWhisperKitModel = "base"
    static let splashDurationSeconds: Double = 1.8
    static let maxHistoryItems = 10
    static let titleCount = 10
    static let hashtagCount = 20
}
