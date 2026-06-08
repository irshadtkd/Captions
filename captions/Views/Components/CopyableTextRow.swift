import SwiftUI

struct CopyableTextRow: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                Button("Copy") { copy(text) }
                    .buttonStyle(.bordered)
            }
            Text(text).font(.body).foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func copy(_ value: String) {
        UIPasteboard.general.string = value
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
