import SwiftUI

struct SettingsView: View {
    @Environment(SettingsStore.self) private var settings

    @State private var geminiKeyDraft = ""
    @State private var groqKeyDraft = ""
    @State private var geminiKeySaved = false
    @State private var groqKeySaved = false

    @State private var showSaveAlert = false
    @State private var saveAlertTitle = ""
    @State private var saveAlertMessage = ""

    private let maskedKeyLength = 20

    var body: some View {
        @Bindable var settings = settings

        Form {
            Section("AI Provider") {
                Picker("Provider", selection: $settings.aiProvider) {
                    ForEach(AIProvider.allCases) { provider in
                        Text(provider.displayName).tag(provider)
                    }
                }
                .pickerStyle(.segmented)

                Text("Both providers offer free tiers. No credit card required.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Gemini (Google AI Studio)") {
                Link("Get free API key", destination: AIProvider.gemini.setupURL)

                if geminiKeySaved {
                    maskedKeyRow
                } else {
                    SecureField("Paste Gemini API Key", text: $geminiKeyDraft)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                HStack {
                    if !geminiKeySaved {
                        Button("Save") { saveGemini() }
                            .disabled(geminiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }

                    Button("Clear", role: .destructive) { clearGemini() }
                        .disabled(!geminiKeySaved)
                }
            }

            Section("Groq") {
                Link("Get free API key", destination: AIProvider.groq.setupURL)

                if groqKeySaved {
                    maskedKeyRow
                } else {
                    SecureField("Paste Groq API Key", text: $groqKeyDraft)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                HStack {
                    if !groqKeySaved {
                        Button("Save") { saveGroq() }
                            .disabled(groqKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }

                    Button("Clear", role: .destructive) { clearGroq() }
                        .disabled(!groqKeySaved)
                }
            }

            if settings.aiProvider == .groq {
                Section("Speech-to-Text") {
                    Picker("STT Mode", selection: $settings.sttMode) {
                        ForEach(STTMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    TextField("WhisperKit Model", text: $settings.whisperKitModel)
                        .textInputAutocapitalization(.never)
                    Text("On-device STT is free and works offline. Cloud uses Groq Whisper free tier.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Defaults") {
                Picker("Default Language", selection: $settings.defaultLanguage) {
                    ForEach(AppLanguage.allCases) { lang in
                        Text(lang.displayName).tag(lang)
                    }
                }
            }

            Section("Privacy") {
                Text("API keys are saved on this device only. Clear a key to enter a new one. Video and audio are sent only to the AI provider you choose.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings")
        .onAppear { refreshSavedState() }
        .alert(saveAlertTitle, isPresented: $showSaveAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveAlertMessage)
        }
    }

    private var maskedKeyRow: some View {
        HStack(spacing: 2) {
            Text(String(repeating: "•", count: maskedKeyLength))
                .font(.body.monospaced())
                .foregroundStyle(.primary)
                .accessibilityLabel("API key saved")
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 4)
    }

    private func refreshSavedState() {
        geminiKeySaved = settings.hasAPIKey(for: .gemini)
        groqKeySaved = settings.hasAPIKey(for: .groq)
        if geminiKeySaved { geminiKeyDraft = "" }
        if groqKeySaved { groqKeyDraft = "" }
    }

    private func saveGemini() {
        guard !geminiKeySaved else { return }

        let trimmed = geminiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard settings.saveAPIKey(trimmed, for: .gemini) else { return }

        geminiKeyDraft = ""
        geminiKeySaved = true

        saveAlertTitle = "Gemini Key Saved"
        saveAlertMessage = "Your Gemini API key is saved on this device. Tap Clear before you can add a new key."
        showSaveAlert = true
    }

    private func saveGroq() {
        guard !groqKeySaved else { return }

        let trimmed = groqKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard settings.saveAPIKey(trimmed, for: .groq) else { return }

        groqKeyDraft = ""
        groqKeySaved = true

        saveAlertTitle = "Groq Key Saved"
        saveAlertMessage = "Your Groq API key is saved on this device. Tap Clear before you can add a new key."
        showSaveAlert = true
    }

    private func clearGemini() {
        settings.clearAPIKey(for: .gemini)
        geminiKeyDraft = ""
        geminiKeySaved = false
    }

    private func clearGroq() {
        settings.clearAPIKey(for: .groq)
        groqKeyDraft = ""
        groqKeySaved = false
    }
}
