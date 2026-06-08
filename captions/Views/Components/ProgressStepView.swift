import SwiftUI

struct ProgressStepView: View {
    let step: ProcessingStep
    let current: ProcessingStep
    let isComplete: Bool

    private var isCurrent: Bool { step == current && !isComplete }

    var body: some View {
        HStack(spacing: 12) {
            stepIcon
                .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(step.title)
                    .font(.body)
                    .foregroundStyle(isCurrent ? .primary : (isComplete ? .primary : .secondary))

                if isCurrent {
                    Text(step.inProgressMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
        .animation(.easeInOut(duration: 0.25), value: current)
    }

    @ViewBuilder
    private var stepIcon: some View {
        if isComplete {
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundStyle(.green)
                .symbolEffect(.bounce, value: isComplete)
        } else if isCurrent {
            ProgressView()
                .progressViewStyle(.circular)
                .tint(.accentColor)
        } else {
            Image(systemName: "circle")
                .font(.title3)
                .foregroundStyle(.tertiary)
        }
    }
}
