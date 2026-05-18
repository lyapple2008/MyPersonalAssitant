import Foundation

struct Message: Identifiable, Codable {
    let id: UUID
    let role: Role
    let content: String
    let timestamp: Date
    let corrections: [Correction]

    enum Role: String, Codable {
        case user
        case assistant
    }

    struct Correction: Codable {
        let original: String
        let corrected: String
        let explanation: String
    }

    init(id: UUID = UUID(), role: Role, content: String, timestamp: Date = Date(), corrections: [Correction] = []) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
        self.corrections = corrections
    }
}