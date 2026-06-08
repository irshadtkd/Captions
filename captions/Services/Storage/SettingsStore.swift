import Foundation
import Observation

@Observable
final class SettingsStore {
    private enum StorageKey {
        static let aiProvider = "aiProvider"
        static let sttMode = "sttMode"
        static let defaultLanguage = "defaultLanguage"
        static let whisperKitModel = "whisperKitModel"
        static let geminiAPIKey = "gemini_api_key"
        static let groqAPIKey = "groq_api_key"
    }

    var aiProvider: AIProvider {
        didSet { UserDefaults.standard.set(aiProvider.rawValue, forKey: StorageKey.aiProvider) }
    }
    var sttMode: STTMode {
        didSet { UserDefaults.standard.set(sttMode.rawValue, forKey: StorageKey.sttMode) }
    }
    var defaultLanguage: AppLanguage {
        didSet { UserDefaults.standard.set(defaultLanguage.rawValue, forKey: StorageKey.defaultLanguage) }
    }
    var whisperKitModel: String {
        didSet { UserDefaults.standard.set(whisperKitModel, forKey: StorageKey.whisperKitModel) }
    }

    init() {
        let defaults = UserDefaults.standard
        let providerRaw = defaults.string(forKey: StorageKey.aiProvider) ?? AIProvider.gemini.rawValue
        aiProvider = AIProvider(rawValue: providerRaw) ?? .gemini
        let sttRaw = defaults.string(forKey: StorageKey.sttMode) ?? STTMode.onDevice.rawValue
        sttMode = STTMode(rawValue: sttRaw) ?? .onDevice
        let langRaw = defaults.string(forKey: StorageKey.defaultLanguage) ?? AppLanguage.english.rawValue
        defaultLanguage = AppLanguage(rawValue: langRaw) ?? .english
        whisperKitModel = defaults.string(forKey: StorageKey.whisperKitModel) ?? AppConstants.defaultWhisperKitModel
    }

    var geminiAPIKey: String {
        UserDefaults.standard.string(forKey: StorageKey.geminiAPIKey) ?? ""
    }

    var groqAPIKey: String {
        UserDefaults.standard.string(forKey: StorageKey.groqAPIKey) ?? ""
    }

    func hasAPIKey(for provider: AIProvider) -> Bool {
        switch provider {
        case .gemini: !geminiAPIKey.isEmpty
        case .groq: !groqAPIKey.isEmpty
        }
    }

    /// Saves only when no key exists yet. Returns false if a key is already stored.
    @discardableResult
    func saveAPIKey(_ key: String, for provider: AIProvider) -> Bool {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        guard !hasAPIKey(for: provider) else { return false }

        switch provider {
        case .gemini:
            UserDefaults.standard.set(trimmed, forKey: StorageKey.geminiAPIKey)
        case .groq:
            UserDefaults.standard.set(trimmed, forKey: StorageKey.groqAPIKey)
        }
        return true
    }

    func clearAPIKey(for provider: AIProvider) {
        switch provider {
        case .gemini:
            UserDefaults.standard.removeObject(forKey: StorageKey.geminiAPIKey)
        case .groq:
            UserDefaults.standard.removeObject(forKey: StorageKey.groqAPIKey)
        }
    }
}
