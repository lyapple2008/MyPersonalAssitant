import Foundation

/// macOS 系统 TTS 适配器
/// 使用 AVSpeechSynthesizer 进行文字转语音
/// 可作为备用方案，无需安装额外依赖
final class SystemTTSAdapter: TTSProvider {
    private let synthesizer: AVSpeechSynthesizer
    private let voice: AVSpeechSynthesisVoice

    init() {
        self.synthesizer = AVSpeechSynthesizer()
        // 选择英文语音
        self.voice = AVSpeechSynthesisVoice(language: "en-US") ?? AVSpeechSynthesisVoice(language: "en-GB")!
    }

    func speak(text: String) async throws {
        // 清理文本中的纠错标记
        let cleanText = cleanTextForSpeech(text)

        return try await withCheckedThrowingContinuation { continuation in
            let utterance = AVSpeechUtterance(string: cleanText)
            utterance.voice = voice
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
            utterance.pitchMultiplier = 1.0
            utterance.volume = 1.0

            let delegate = SpeechDelegate(continuation: continuation)
            synthesizer.delegate = delegate
            synthesizer.speak(utterance)
        }
    }

    private func cleanTextForSpeech(_ text: String) -> String {
        var clean = text
        clean = clean.replacingOccurrences(of: #"\[Correction\]:.*?(?:\n|\n\n)"#, with: "", options: .regularExpression)
        clean = clean.replacingOccurrences(of: #"\[Explanation\]:.*?(?:\n|\n\n)"#, with: " ", options: .regularExpression)
        clean = clean.replacingOccurrences(of: "→", with: " ")
        clean = clean.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        return clean.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private class SpeechDelegate: NSObject, AVSpeechSynthesizerDelegate, @unchecked Sendable {
    let continuation: CheckedContinuation<Void, Error>

    init(continuation: CheckedContinuation<Void, Error>) {
        self.continuation = continuation
        super.init()
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        continuation.resume()
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        continuation.resume(throwing: TTSError.playbackFailed)
    }
}

import AVFoundation