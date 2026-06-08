import SwiftUI

struct ResultsView: View {
    let result: GenerationResult
    let onRegenerate: () -> Void
    let onDone: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let classification = result.contentClassification {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Detected: \(classification.category.displayName)", systemImage: "tag.fill")
                            .font(.subheadline.weight(.semibold))
                        Text(classification.contentSummary)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }

                section(title: "Video Titles (\(result.language.displayName))") {
                    Text("10 headline-style options for YouTube — tap Copy on your favorite.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    if result.titles.isEmpty {
                        Text("No titles were generated. Try Regenerate.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(Array(result.titles.enumerated()), id: \.offset) { index, title in
                            CopyableTextRow(title: "Title \(index + 1)", text: title)
                        }
                    }
                }

                section(title: "Hashtags (English · trending)") {
                    CopyableTextRow(title: "Copy all hashtags", text: result.hashtagsFormatted)
                }

                HStack {
                    Button("Regenerate Titles", action: onRegenerate)
                        .buttonStyle(.bordered)
                    ShareLink(item: result.shareText) {
                        Label("Share All", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.borderedProminent)
                }

                Button("Done", action: onDone)
                    .frame(maxWidth: .infinity)
            }
            .padding()
        }
        .navigationTitle("Your Titles")
    }

    @ViewBuilder
    private func section(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.title3.bold())
            content()
        }
    }
}
