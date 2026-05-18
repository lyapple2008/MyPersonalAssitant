import AVFoundation
import Accelerate

class AudioRecorderService: ObservableObject {
    private var audioEngine: AVAudioEngine?
    private var audioData = Data()
    private var levelHandler: ((CGFloat) -> Void)?

    func startRecording(levelHandler: @escaping (CGFloat) -> Void) {
        self.levelHandler = levelHandler

        audioEngine = AVAudioEngine()
        guard let audioEngine = audioEngine else { return }

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 4096, format: recordingFormat) { [weak self] buffer, _ in
            self?.processAudioBuffer(buffer)
        }

        do {
            try audioEngine.start()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }

    func stopRecording() -> Data? {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        return audioData.isEmpty ? nil : audioData
    }

    private func processAudioBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frameLength = Int(buffer.frameLength)

        // Calculate audio level
        var rms: Float = 0
        vDSP_measqv(channelData, 1, &rms, vDSP_Length(frameLength))
        let level = sqrt(rms)
        let normalizedLevel = min(CGFloat(level * 5), 1.0)

        DispatchQueue.main.async { [weak self] in
            self?.levelHandler?(normalizedLevel)
        }

        // Convert to Data (16-bit PCM)
        let dataSize = frameLength * 2
        var pcmData = Data(capacity: dataSize)

        for i in 0..<frameLength {
            let sample = Int16(max(-1.0, min(1.0, channelData[i])) * Float(Int16.max))
            var littleEndian = sample.littleEndian
            pcmData.append(Data(bytes: &littleEndian, count: 2))
        }

        audioData.append(pcmData)
    }
}