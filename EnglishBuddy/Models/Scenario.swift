import Foundation

struct Scenario: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let aiRole: String
    let location: String
    let difficultyLevel: String
    let samplePhrases: [String]
    let conversationGoals: [String]
    let commonErrors: [CommonError]

    struct CommonError: Codable {
        let error: String
        let correction: String
        let explanation: String
    }
}