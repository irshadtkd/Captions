import SwiftUI

enum AppRoute: Hashable {
    case processing
    case results
    case settings
}

struct RootView: View {
    @State private var settings = SettingsStore()
    @State private var whisperKit = WhisperKitTranscriptionService(modelName: AppConstants.defaultWhisperKitModel)
    @State private var showSplash = true
    @State private var path: [AppRoute] = []
    @State private var selectedVideoURL: URL?
    @State private var selectedLanguage: AppLanguage = .english
    @State private var currentStep: ProcessingStep = .uploading
    @State private var processingError: String?
    @State private var latestResult: GenerationResult?
    @State private var cachedAnalysis: VideoAnalysis?
    @State private var cachedClassification: ContentClassification?
    @State private var cachedTranscript: String?
    @State private var isProcessing = false

    private let history = HistoryStorageService()

    var body: some View {
        Group {
            if showSplash {
                SplashView {
                    showSplash = false
                    if !settings.hasAPIKey(for: settings.aiProvider) {
                        path = [.settings]
                    }
                }
            } else {
                NavigationStack(path: $path) {
                    HomeView(
                        selectedVideoURL: $selectedVideoURL,
                        selectedLanguage: $selectedLanguage,
                        onGenerate: startGeneration
                    )
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                path.append(.settings)
                            } label: {
                                Image(systemName: "gearshape")
                            }
                        }
                    }
                    .navigationDestination(for: AppRoute.self) { route in
                        switch route {
                        case .processing:
                            ProcessingView(
                                currentStep: currentStep,
                                isRunning: isProcessing,
                                errorMessage: processingError,
                                onCancel: cancelProcessing,
                                onRetry: processingError != nil ? { retryAfterError() } : nil
                            )
                        case .results:
                            if let latestResult {
                                ResultsView(
                                    result: latestResult,
                                    onRegenerate: regenerate,
                                    onDone: { path.removeAll() }
                                )
                            }
                        case .settings:
                            SettingsView()
                        }
                    }
                }
                .environment(settings)
            }
        }
        .onAppear {
            selectedLanguage = settings.defaultLanguage
            whisperKit.updateModel(settings.whisperKitModel)
        }
    }

    private func startGeneration() {
        guard let videoURL = selectedVideoURL else { return }
        guard settings.hasAPIKey(for: settings.aiProvider) else {
            path = [.settings]
            return
        }
        processingError = nil
        cachedAnalysis = nil
        cachedClassification = nil
        cachedTranscript = nil
        currentStep = .uploading
        path = [.processing]
        isProcessing = true

        Task {
            await runPipeline(videoURL: videoURL, regenerate: false)
        }
    }

    private func regenerate() {
        guard let videoURL = selectedVideoURL, let cachedAnalysis else { return }
        processingError = nil
        currentStep = .uploading
        isProcessing = true
        path = [.processing]
        Task {
            await runPipeline(videoURL: videoURL, regenerate: true, analysis: cachedAnalysis)
        }
    }

    private func runPipeline(videoURL: URL, regenerate: Bool, analysis: VideoAnalysis? = nil) async {
        let pipeline = CaptionGenerationPipeline(settings: settings, whisperKit: whisperKit)
        do {
            let result = try await pipeline.generate(
                videoURL: videoURL,
                language: selectedLanguage,
                cachedAnalysis: regenerate ? analysis : nil,
                cachedClassification: regenerate ? cachedClassification : nil,
                cachedTranscript: cachedTranscript,
                onStep: { step in
                    await MainActor.run {
                        currentStep = step
                        processingError = nil
                    }
                }
            )

            await MainActor.run {
                latestResult = result
                cachedAnalysis = result.analysis
                cachedClassification = result.contentClassification
                history.save(result)
                path = [.results]
                isProcessing = false
            }
        } catch {
            await MainActor.run {
                processingError = error.localizedDescription
                isProcessing = false
            }
        }
    }

    private func cancelProcessing() {
        isProcessing = false
        path.removeAll()
    }

    private func retryAfterError() {
        guard let videoURL = selectedVideoURL else { return }
        processingError = nil
        currentStep = .uploading
        isProcessing = true
        Task { await runPipeline(videoURL: videoURL, regenerate: false) }
    }
}
