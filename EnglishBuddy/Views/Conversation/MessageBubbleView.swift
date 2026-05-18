import SwiftUI

struct MessageBubbleView: View {
    let message: Message

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if message.role == .assistant {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 32, height: 32)
                    .overlay {
                        Image(systemName: "person.fill")
                            .font(.caption)
                            .foregroundStyle(.white)
                    }
            }

            VStack(alignment: .leading, spacing: 8) {
                // Main content
                Text(message.content)
                    .padding(12)
                    .background(message.role == .user ? Color.blue : Color(nsColor: .controlBackgroundColor))
                    .foregroundStyle(message.role == .user ? .white : .primary)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                // Corrections
                ForEach(message.corrections, id: \.original) { correction in
                    CorrectionView(correction: correction)
                }
            }
            .frame(maxWidth: 400, alignment: message.role == .user ? .trailing : .leading)

            Spacer()

            if message.role == .user {
                Circle()
                    .fill(Color.green)
                    .frame(width: 32, height: 32)
                    .overlay {
                        Image(systemName: "person.fill")
                            .font(.caption)
                            .foregroundStyle(.white)
                    }
            }
        }
    }
}

struct CorrectionView: View {
    let correction: Message.Correction

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .font(.caption)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(correction.original)
                        .strikethrough()
                        .foregroundStyle(.red)
                    Image(systemName: "arrow.right")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(correction.corrected)
                        .fontWeight(.medium)
                        .foregroundStyle(.green)
                }
                .font(.caption)

                Text(correction.explanation)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(8)
        .background(Color.green.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    VStack(spacing: 16) {
        MessageBubbleView(message: Message(
            role: .user,
            content: "I want make reservation for tomorrow"
        ))

        MessageBubbleView(message: Message(
            role: .assistant,
            content: "I'd like to make a reservation for tomorrow. [Correction]: want → would like (Use 'would like' for polite requests)",
            corrections: [
                Message.Correction(
                    original: "I want make reservation",
                    corrected: "I'd like to make a reservation",
                    explanation: "Use 'would like' for polite requests in formal settings."
                )
            ]
        ))
    }
    .padding()
}