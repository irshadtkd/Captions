import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

struct HomeView: View {
    @Binding var selectedVideoURL: URL?
    @Binding var selectedLanguage: AppLanguage
    let onGenerate: () -> Void

    @State private var pickerItem: PhotosPickerItem?
    @State private var showDocumentPicker = false
    @State private var validationMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Upload your vlog or Short and get 10 catchy YouTube video titles plus trending hashtags.")
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Video").font(.headline)
                    HStack {
                        PhotosPicker(selection: $pickerItem, matching: .videos) {
                            Label("Photo Library", systemImage: "photo.on.rectangle")
                        }
                        .buttonStyle(.borderedProminent)

                        Button {
                            showDocumentPicker = true
                        } label: {
                            Label("Browse Files", systemImage: "folder")
                        }
                        .buttonStyle(.bordered)
                    }

                    if let url = selectedVideoURL {
                        VideoPreviewView(url: url)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Language").font(.headline)
                    LanguagePickerView(selection: $selectedLanguage)
                }

                if let validationMessage {
                    Text(validationMessage).foregroundStyle(.red).font(.footnote)
                }

                Button(action: onGenerate) {
                    Label("Generate Titles", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(selectedVideoURL == nil)
            }
            .padding()
        }
        .navigationTitle("Home")
        .onChange(of: pickerItem) { _, newItem in
            Task { await loadVideo(from: newItem) }
        }
        .sheet(isPresented: $showDocumentPicker) {
            DocumentPicker { url in
                Task { await validateAndSet(url: url) }
            }
        }
    }

    private func loadVideo(from item: PhotosPickerItem?) async {
        guard let item else { return }
        do {
            if let movie = try await item.loadTransferable(type: VideoFile.self) {
                await validateAndSet(url: movie.url)
            }
        } catch {
            validationMessage = error.localizedDescription
        }
    }

    @MainActor
    private func validateAndSet(url: URL) async {
        validationMessage = nil
        do {
            let validator = VideoValidationService()
            _ = try await validator.validate(url: url)
            selectedVideoURL = url
        } catch {
            validationMessage = error.localizedDescription
            selectedVideoURL = nil
        }
    }
}

private struct VideoFile: Transferable {
    let url: URL
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { video in
            SentTransferredFile(video.url)
        } importing: { received in
            let dest = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp4")
            try FileManager.default.copyItem(at: received.file, to: dest)
            return Self(url: dest)
        }
    }
}

struct DocumentPicker: UIViewControllerRepresentable {
    let onPick: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.movie, .mpeg4Movie, .quickTimeMovie, .avi])
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: (URL) -> Void
        init(onPick: @escaping (URL) -> Void) { self.onPick = onPick }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }
            let dest = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
                .appendingPathExtension(url.pathExtension.isEmpty ? "mp4" : url.pathExtension)
            do {
                if FileManager.default.fileExists(atPath: dest.path) {
                    try FileManager.default.removeItem(at: dest)
                }
                try FileManager.default.copyItem(at: url, to: dest)
                onPick(dest)
            } catch {
                onPick(url)
            }
        }
    }
}
