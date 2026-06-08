import SwiftUI

struct ProcessingView: View {
    let currentStep: ProcessingStep
    let isRunning: Bool
    let errorMessage: String?
    let onCancel: () -> Void
    let onRetry: (() -> Void)?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Processing your video")
                    .font(.title2.bold())

                if isRunning, errorMessage == nil {
                    HStack(spacing: 12) {
                        ProgressView()
                            .controlSize(.regular)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("In progress")
                                .font(.subheadline.weight(.semibold))
                            Text(currentStep.inProgressMessage)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }

                ForEach(ProcessingStep.allCases) { step in
                    ProgressStepView(
                        step: step,
                        current: currentStep,
                        isComplete: step.rawValue < currentStep.rawValue
                    )
                }

                if isRunning, errorMessage == nil {
                    Text("Some steps take longer — especially audio extraction and speech-to-text. Please keep the app open.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)

                    if let onRetry {
                        Button("Retry", action: onRetry)
                            .buttonStyle(.borderedProminent)
                    }
                }

                Button("Cancel", role: .cancel, action: onCancel)
                    .padding(.top, 8)
            }
            .padding()
        }
        .navigationBarBackButtonHidden(true)
    }
}
