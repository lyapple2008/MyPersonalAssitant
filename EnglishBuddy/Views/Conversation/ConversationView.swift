import SwiftUI

struct ConversationView: View {
    let scenario: Scenario
    @ObservedObject var viewModel: ConversationViewModel
    @State private var isRecording = false

    var body: some View {
        VStack(spacing: 0) {
            // Scenario header
            ScenarioHeaderView(scenario: scenario)

            Divider()

            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.messages) { message in
                            MessageBubbleView(message: message)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.messages.count) { _, _ in
                    if let lastId = viewModel.messages.last?.id {
                        withAnimation {
                            proxy.scrollTo(lastId, anchor: .bottom)
                        }
                    }
                }
            }

            Divider()

            // Recording area
            RecordingControlView(
                isRecording: $isRecording,
                isProcessing: viewModel.isProcessing,
                onRecordingComplete: { audioData in
                    Task {
                        await viewModel.processAudioInput(audioData)
                    }
                }
            )
        }
        .background(Color(nsColor: .textBackgroundColor))
        .task {
            viewModel.setScenario(scenario)
        }
    }
}

struct ScenarioHeaderView: View {
    let scenario: Scenario

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(scenario.name)
                    .font(.headline)
                Text(scenario.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            DifficultyBadge(level: scenario.difficultyLevel)
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
    }
}

struct DifficultyBadge: View {
    let level: String

    var body: some View {
        Text(levelText)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .foregroundStyle(.white)
            .clipShape(Capsule())
    }

    private var levelText: String {
        switch level {
        case "beginner": return "初级"
        case "intermediate": return "中级"
        case "advanced": return "高级"
        default: return level
        }
    }

    private var backgroundColor: Color {
        switch level {
        case "beginner": return .green
        case "intermediate": return .orange
        case "advanced": return .red
        default: return .gray
        }
    }
}

#Preview {
    ConversationView(
        scenario: Scenario(
            id: "restaurant",
            name: "餐厅订座",
            description: "练习餐厅预订和点餐对话",
            aiRole: "Restaurant Host",
            location: "高档美式餐厅",
            difficultyLevel: "intermediate",
            samplePhrases: ["I'd like to make a reservation"],
            conversationGoals: ["预订餐厅座位"],
            commonErrors: []
        ),
        viewModel: ConversationViewModel()
    )
}