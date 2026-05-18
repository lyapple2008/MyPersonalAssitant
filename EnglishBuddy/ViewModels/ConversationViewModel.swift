import Foundation

actor ConversationViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var isProcessing = false

    private var currentScenario: Scenario?
    private let asrProvider: ASRProvider
    private let ttsProvider: TTSProvider
    private let claudeService: ClaudeAPIService

    /// 初始化时注入 ASR/TTS 提供者
    init(
        asrProvider: ASRProvider = WhisperASRAdapter(),
        ttsProvider: TTSProvider = EspeakTTSAdapter()
    ) {
        self.asrProvider = asrProvider
        self.ttsProvider = ttsProvider
        self.claudeService = ClaudeAPIService()
    }

    func setScenario(_ scenario: Scenario) {
        currentScenario = scenario
        messages = []

        let greeting = Message(
            role: .assistant,
            content: "Hello! I'm your \(scenario.aiRole) today. How may I help you?"
        )
        messages.append(greeting)
    }

    func processAudioInput(_ audioData: Data) async {
        isProcessing = true
        defer { isProcessing = false }

        do {
            // 1. ASR - convert audio to text
            let userText = try await asrProvider.transcribe(audioData: audioData)

            guard !userText.isEmpty else { return }

            // 2. Add user message
            let userMessage = Message(role: .user, content: userText)
            messages.append(userMessage)

            // 3. Get AI response
            guard let scenario = currentScenario else { return }
            let aiResponse = try await claudeService.sendMessage(
                userInput: userText,
                scenario: scenario,
                history: messages
            )

            // 4. Parse corrections from AI response
            let (content, corrections) = parseAIResponse(aiResponse)

            // 5. Add AI message
            let assistantMessage = Message(
                role: .assistant,
                content: content,
                corrections: corrections
            )
            messages.append(assistantMessage)

            // 6. TTS - play AI response
            try await ttsProvider.speak(text: content)

        } catch {
            print("Error processing audio: \(error)")
            let errorMessage = Message(
                role: .assistant,
                content: "Sorry, I encountered an issue. Please try again.",
                corrections: []
            )
            messages.append(errorMessage)
        }
    }

    private func parseAIResponse(_ response: String) -> (String, [Message.Correction]) {
        var corrections: [Message.Correction] = []
        let content = response

        // Parse [Correction]: original → corrected
        let pattern = #"\[Correction\]:\s*(.+?)\s*→\s*(.+?)(?:\n\[Explanation\]:\s*(.+?))?(?:\n\n|\n|$)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else {
            return (content, corrections)
        }

        let matches = regex.matches(in: response, options: [], range: NSRange(response.startIndex..., in: response))
        for match in matches {
            if let originalRange = Range(match.range(at: 1), in: content),
               let correctedRange = Range(match.range(at: 2), in: content) {
                let original = String(content[originalRange])
                let corrected = String(content[correctedRange])

                var explanation = ""
                if match.numberOfRanges > 3,
                   let explanationRange = Range(match.range(at: 3), in: content) {
                    explanation = String(content[explanationRange])
                }

                corrections.append(Message.Correction(
                    original: original,
                    corrected: corrected,
                    explanation: explanation
                ))
            }
        }

        return (content, corrections)
    }
}