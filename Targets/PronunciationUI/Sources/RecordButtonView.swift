import SwiftUI

public struct RecordButtonView: View {
    public let isRecording: Bool
    public let isDisabled: Bool
    public let onTap: () -> Void

    public init(isRecording: Bool, isDisabled: Bool, onTap: @escaping () -> Void) {
        self.isRecording = isRecording
        self.isDisabled = isDisabled
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(fillColor)
                    .frame(width: 80, height: 80)
                    .shadow(color: shadowColor, radius: isRecording ? 12 : 6, y: 2)

                if isRecording {
                    Circle()
                        .stroke(Color.red.opacity(0.4), lineWidth: 3)
                        .frame(width: 96, height: 96)
                        .scaleEffect(isRecording ? 1.1 : 1.0)
                        .animation(
                            .easeInOut(duration: 0.8).repeatForever(autoreverses: true),
                            value: isRecording
                        )
                }

                Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.white)
            }
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1.0)
        .accessibilityLabel(isRecording ? "녹음 중지" : "발음하기")
    }

    // MARK: - Pure computed properties

    private var fillColor: Color {
        isRecording ? .red : .blue
    }

    private var shadowColor: Color {
        isRecording ? .red.opacity(0.4) : .blue.opacity(0.3)
    }
}
