import SwiftUI
import AVFoundation

struct RecordingControlView: View {
    @Binding var isRecording: Bool
    let isProcessing: Bool
    let onRecordingComplete: (Data) -> Void

    @State private var audioRecorder = AudioRecorderService()
    @State private var audioLevel: CGFloat = 0

    var body: some View {
        HStack(spacing: 24) {
            Spacer()

            // Audio level indicator
            AudioLevelView(level: audioLevel)
                .frame(width: 100, height: 40)

            // Record button
            Button(action: toggleRecording) {
                ZStack {
                    Circle()
                        .fill(isRecording ? Color.red : Color.blue)
                        .frame(width: 64, height: 64)

                    if isRecording {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white)
                            .frame(width: 24, height: 24)
                    } else {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 24, height: 24)
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(isProcessing)

            // Status text
            Text(statusText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 100)

            Spacer()
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
    }

    private var statusText: String {
        if isProcessing {
            return "处理中..."
        } else if isRecording {
            return "录音中..."
        } else {
            return "按住说话"
        }
    }

    private func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }

    private func startRecording() {
        audioRecorder.startRecording { level in
            audioLevel = level
        }
        isRecording = true
    }

    private func stopRecording() {
        isRecording = false
        audioLevel = 0

        if let audioData = audioRecorder.stopRecording() {
            onRecordingComplete(audioData)
        }
    }
}

struct AudioLevelView: View {
    let level: CGFloat

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))

                RoundedRectangle(cornerRadius: 4)
                    .fill(levelColor)
                    .frame(width: geometry.size.width * min(level, 1.0))
            }
        }
    }

    private var levelColor: Color {
        if level > 0.8 {
            return .red
        } else if level > 0.5 {
            return .yellow
        } else {
            return .green
        }
    }
}

#Preview {
    RecordingControlView(
        isRecording: .constant(false),
        isProcessing: false,
        onRecordingComplete: { _ in }
    )
}