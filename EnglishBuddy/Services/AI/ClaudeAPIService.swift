import Foundation

class ClaudeAPIService {
    private let baseURL: String
    private let apiKey: String

    init() {
        do {
            let config = try LLMConfig.load()
            self.baseURL = config.baseURL
            self.apiKey = config.apiKey
        } catch {
            // Fallback for development - use environment variables
            self.baseURL = ProcessInfo.processInfo.environment["LLM_BASE_URL"]
                ?? "https://api.anthropic.com/v1/messages"
            self.apiKey = ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"] ?? ""
        }
    }

    func sendMessage(userInput: String, scenario: Scenario, history: [Message]) async throws -> String {
        guard !apiKey.isEmpty else {
            return "API key not configured. Please set up ~/.englishbuddy/config.json"
        }

        guard let url = URL(string: baseURL) else {
            throw ClaudeError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let systemPrompt = buildSystemPrompt(scenario: scenario)
        let messages = buildMessages(userInput: userInput, history: history)

        let body = ClaudeRequest(
            model: "claude-sonnet-4-20250514",
            maxTokens: 1024,
            system: systemPrompt,
            messages: messages
        )

        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw ClaudeError.serverError
        }

        let result = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        return result.content.first?.text ?? ""
    }

    private func buildSystemPrompt(scenario: Scenario) -> String {
        """
        You are an experienced English teacher helping a student practice conversational English.

        Your role is to:
        1. Engage in natural dialogue based on the scenario provided
        2. Identify and correct grammatical errors and awkward phrasing
        3. Suggest more natural/native expressions
        4. Provide constructive, encouraging feedback

        SCENARIO: \(scenario.name)
        ROLE YOU PLAY: \(scenario.aiRole)
        LOCATION: \(scenario.location)
        GOAL: \(scenario.conversationGoals.joined(separator: ", "))

        INSTRUCTIONS:
        - Stay in character as the scenario role (waiter, immigration officer, store clerk, etc.)
        - When correcting errors, use this format:
          [Correction]: original phrase → corrected phrase
          [Explanation]: brief explanation of the correction

        - After corrections, continue the conversation naturally
        - Keep responses conversational, not lecture-like
        - Ask follow-up questions to keep the dialogue engaging
        - Be encouraging and patient with the learner
        """
    }

    private func buildMessages(userInput: String, history: [Message]) -> [ClaudeMessage] {
        var messages: [ClaudeMessage] = []

        for message in history {
            let role: String = message.role == .user ? "user" : "assistant"
            messages.append(ClaudeMessage(role: role, content: message.content))
        }

        messages.append(ClaudeMessage(role: "user", content: userInput))
        return messages
    }
}

struct ClaudeRequest: Codable {
    let model: String
    let maxTokens: Int
    let system: String
    let messages: [ClaudeMessage]
}

struct ClaudeMessage: Codable {
    let role: String
    let content: String
}

struct ClaudeResponse: Codable {
    let content: [ClaudeContent]
}

struct ClaudeContent: Codable {
    let type: String
    let text: String
}

enum ClaudeError: Error {
    case invalidURL
    case serverError
}