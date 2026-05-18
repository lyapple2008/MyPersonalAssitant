import AVFoundation

/// eSpeak NG TTS 适配器
/// 使用 espeak 命令行工具进行文字转语音
final class EspeakTTSAdapter: TTSProvider {
    private let espeakPath: String
    private let audioPlayer: TTSAudioPlayer

    init(
        espeakPath: String = "/usr/local/bin/espeak",
        audioPlayer: TTSAudioPlayer = .shared
    ) {
        self.espeakPath = espeakPath
        self.audioPlayer = audioPlayer
    }

    func speak(text: String) async throws {
        // 清理文本中的纠错标记（只用于 TTS 朗读）
        let cleanText = cleanTextForSpeech(text)

        let tempDir = FileManager.default.temporaryDirectory
        let tempWav = tempDir.appendingPathComponent(UUID().uuidString + ".wav")

        let process = Process()
        process.executableURL = URL(fileURLWithPath: espeakPath)
        process.arguments = ["-w", tempWav.path, cleanText]

        let errorPipe = Pipe()
        process.standardOutput = FileHandle.nullDevice
        process.standardError = errorPipe

        try process.run()
        process.waitUntilExit()

        defer {
            try? FileManager.default.removeItem(at: tempWav)
        }

        if FileManager.default.fileExists(atPath: tempWav.path) {
            let audioData = try Data(contentsOf: tempWav)
            try await audioPlayer.play(data: audioData)
        } else {
            let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
            let errorMsg = String(data: errorData, encoding: .utf8) ?? "Unknown error"
            throw TTSError.synthesisFailed(errorMsg)
        }
    }

    private func cleanTextForSpeech(_ text: String) -> String {
        // 移除 [Correction] 和 [Explanation] 标记
        var clean = text
        clean = clean.replacingOccurrences(of: #"\[Correction\]:.*?(?:\n|\n\n)"#, with: "", options: .regularExpression)
        clean = clean.replacingOccurrences(of: #"\[Explanation\]:.*?(?:\n|\n\n)"#, with: " ", options: .regularExpression)
        clean = clean.replacingOccurrences(of: "→", with: " ")
        clean = clean.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        return clean.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// TTS 音频播放器
final class TTSAudioPlayer: @unchecked Sendable {
    static let shared = TTSAudioPlayer()

    private var audioPlayer: AVAudioPlayer?

    func play(data: Data) async throws {
        return try await withCheckedThrowingContinuation { continuation in
            do {
                audioPlayer = try AVAudioPlayer(data: data)
                audioPlayer?.prepareToPlay()
                audioPlayer?.play()

                // 等待播放完成（简化处理）
                DispatchQueue.global().asyncAfter(deadline: .now() + 2.0) {
                    continuation.resume()
                }
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}

enum TTSError: Error, LocalizedError {
    case invalidPath
    case synthesisFailed(String)
    case playbackFailed

    var errorDescription: String? {
        switch self {
        case .invalidPath: return "Invalid espeak path"
        case .synthesisFailed(let msg): return "TTS synthesis failed: \(msg)"
        case .playbackFailed: return "Audio playback failed"
        }
    }
}