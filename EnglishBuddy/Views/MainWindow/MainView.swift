import SwiftUI

struct MainView: View {
    @State private var selectedScenario: Scenario?
    @State private var conversationViewModel = ConversationViewModel()

    var body: some View {
        NavigationSplitView {
            ScenarioListView(selectedScenario: $selectedScenario)
        } detail: {
            if let scenario = selectedScenario {
                ConversationView(scenario: scenario, viewModel: conversationViewModel)
            } else {
                ContentUnavailableView(
                    "选择情景",
                    systemImage: "text.bubble",
                    description: Text("请从左侧选择一个对话情景开始练习")
                )
            }
        }
        .frame(minWidth: 800, minHeight: 600)
    }
}

#Preview {
    MainView()
}