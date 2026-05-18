import Foundation

/// Whisper.cpp ASR 适配器
/// 使用 whisper.cpp 命令行工具进行语音识别
final class WhisperASRAdapter: ASRProvider {
    private let whisperBin: String
    private let modelPath: String

    init(
        whisperBin: String = ProcessInfo.processInfo.environment["WHISPER_BIN"] ?? "./whisper.cpp/build/bin/main",
        modelPath: String = ProcessInfo.processInfo.environment["WHISPER_MODEL"] ?? "./whisper.cpp/models/ggml-base.en.bin"
    ) {
        self.whisperBin = whisperBin
        self.modelPath = modelPath
    }

    func transcribe(audioData: Data) async throws -> String {
        let tempDir = FileManager.default.temporaryDirectory
        let tempWav = tempDir.appendingPathComponent(UUID().uuidString + ".wav")
        let wavData = createWavFile(audioData: audioData, sampleRate: 16000)

        try wavData.write(to: tempWav)

        defer {
            try? FileManager.default.removeItem(at: tempWav)
        }

        let result = try await runWhisper(wavPath: tempWav.path)
        return result
    }

    private func runWhisper(wavPath: String) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: whisperBin)
            process.arguments = [
                "-m", modelPath,
                "-f", wavPath,
                "--language", "en",
                "--no-timestamps",
                "-t", "4"
            ]

            let outputPipe = Pipe()
            let errorPipe = Pipe()
            process.standardOutput = outputPipe
            process.standardError = errorPipe

            do {
                try process.run()
                process.waitUntilExit()

                let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
                let result = String(data: outputData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

                if process.terminationStatus == 0 {
                    continuation.resume(returning: result)
                } else {
                    let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
                    let errorMsg = String(data: errorData, encoding: .utf8) ?? "Unknown error"
                    continuation.resume(throwing: ASRError.transcriptionFailed(errorMsg))
                }
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    private func createWavFile(audioData: Data, sampleRate: Int) -> Data {
        var wav = Data()

        let numChannels: UInt16 = 1
        let bitsPerSample: UInt16 = 16
        let bytesPerSample = bitsPerSample / 8
        let numSamples = UInt32(audioData.count / Int(bytesPerSample))
        let dataSize = numSamples * UInt32(numChannels) * UInt32(bytesPerSample)
        let fileSize = 36 + dataSize

        func appendLE(_ value: UInt32) {
            wav.append(UInt8(value & 0xFF))
            wav.append(UInt8((value >> 8) & 0xFF))
            wav.append(UInt8((value >> 16) & 0xFF))
            wav.append(UInt8((value >> 24) & 0xFF))
        }

        func appendLE16(_ value: UInt16) {
            wav.append(UInt8(value & 0xFF))
            wav.append(UInt8((value >> 8) & 0xFF))
        }

        wav.append("RIFF".data(using: .ascii)!)
        appendLE(fileSize)
        wav.append("WAVE".data(using: .ascii)!)
        wav.append("fmt ".data(using: .ascii)!)
        appendLE(16)
        appendLE16(1)
        appendLE16(numChannels)
        appendLE(UInt32(sampleRate))
        appendLE(UInt32(sampleRate * Int(numChannels) * Int(bitsPerSample) / 8))
        appendLE16(numChannels * bitsPerSample / 8)
        appendLE16(bitsPerSample)
        wav.append("data".data(using: .ascii)!)
        appendLE(dataSize)
        wav.append(audioData)

        return wav
    }
}

enum ASRError: Error, LocalizedError {
    case invalidURL
    case transcriptionFailed(String)
    case modelNotFound

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid Whisper path"
        case .transcriptionFailed(let msg): return "Transcription failed: \(msg)"
        case .modelNotFound: return "Whisper model not found"
        }
    }
}