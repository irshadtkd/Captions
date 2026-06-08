import SwiftUI

struct SplashView: View {
    let onFinish: () -> Void
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.tint)
                .scaleEffect(scale)
            Text("AI Title Generator")
                .font(.largeTitle.bold())
            Text("10 viral YouTube titles for vloggers")
                .foregroundStyle(.secondary)
            ProgressView().padding(.top, 24)
        }
        .opacity(opacity)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                scale = 1
                opacity = 1
            }
            Task {
                try? await Task.sleep(nanoseconds: UInt64(AppConstants.splashDurationSeconds * 1_000_000_000))
                onFinish()
            }
        }
    }
}
