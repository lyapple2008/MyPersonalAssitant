import Foundation

/// ASR Provider Protocol - 语音识别抽象接口
/// 方便后期接入其他 ASR 方案（Whisper.cpp, Vosk, DeepSpeech, 系统 Speech.framework 等）
protocol ASRProvider: Sendable {
    /// 将音频数据转换为文字
    /// - Parameter audioData: PCM 格式音频数据
    /// - Returns: 识别出的文字
    func transcribe(audioData: Data) async throws -> String
}

/// TTS Provider Protocol - 文字转语音抽象接口
/// 方便后期接入其他 TTS 方案（eSpeak NG, AVSpeechSynthesizer, Bark, Coqui TTS 等）
protocol TTSProvider: Sendable {
    /// 将文字转换为语音并播放
    /// - Parameter text: 要朗读的文字
    func speak(text: String) async throws
}