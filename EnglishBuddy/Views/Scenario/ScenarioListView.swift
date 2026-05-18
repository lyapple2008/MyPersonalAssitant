import SwiftUI

struct ScenarioListView: View {
    @Binding var selectedScenario: Scenario?
    @State private var scenarios: [Scenario] = []

    var body: some View {
        List(selection: $selectedScenario) {
            ForEach(scenarios) { scenario in
                Label(scenario.name, systemImage: iconForScenario(scenario))
                    .tag(scenario)
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("情景练习")
        .task {
            scenarios = loadScenarios()
        }
    }

    private func loadScenarios() -> [Scenario] {
        guard let url = Bundle.main.url(forResource: "scenarios", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let scenarios = try? JSONDecoder().decode([Scenario].self, from: data) else {
            return defaultScenarios()
        }
        return scenarios
    }

    private func defaultScenarios() -> [Scenario] {
        [
            Scenario(
                id: "restaurant",
                name: "餐厅订座",
                description: "练习餐厅预订和点餐对话",
                aiRole: "Restaurant Host",
                location: "高档美式餐厅",
                difficultyLevel: "intermediate",
                samplePhrases: ["I'd like to make a reservation", "Could you accommodate a party of four?"],
                conversationGoals: ["预订餐厅座位", "描述饮食需求", "确认预约细节"],
                commonErrors: []
            ),
            Scenario(
                id: "airport",
                name: "机场问路",
                description: "练习机场指示和登机相关对话",
                aiRole: "Airport Information Staff",
                location: "国际机场出发大厅",
                difficultyLevel: "intermediate",
                samplePhrases: ["Which gate for flight AA123?", "Where can I get my boarding pass?"],
                conversationGoals: ["找到登机口", "办理登机手续", "了解机场设施"],
                commonErrors: []
            ),
            Scenario(
                id: "shopping",
                name: "购物对话",
                description: "练习商店购物和退换货",
                aiRole: "Store Clerk",
                location: "购物中心",
                difficultyLevel: "beginner",
                samplePhrases: ["I'm looking for a gift", "Do you have this in a different size?"],
                conversationGoals: ["表达购物需求", "询问尺寸和颜色", "处理退换货"],
                commonErrors: []
            ),
            Scenario(
                id: "job_interview",
                name: "工作面试",
                description: "练习求职面试英语",
                aiRole: "Hiring Manager",
                location: "公司会议室",
                difficultyLevel: "advanced",
                samplePhrases: ["Tell me about your experience", "What are your strengths?"],
                conversationGoals: ["自我介绍", "描述工作经验", "回答行为面试问题"],
                commonErrors: []
            )
        ]
    }

    private func iconForScenario(_ scenario: Scenario) -> String {
        switch scenario.id {
        case "restaurant": return "fork.knife"
        case "airport": return "airplane"
        case "shopping": return "bag"
        case "job_interview": return "briefcase"
        default: return "text.bubble"
        }
    }
}

#Preview {
    ScenarioListView(selectedScenario: .constant(nil))
}