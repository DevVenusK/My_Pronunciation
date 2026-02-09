import Foundation
import Speech
import AVFoundation
import PronunciationCore

@MainActor
public final class SpeechRecognizer: ObservableObject, SpeechRecognizing {
    @Published public private(set) var recognizedText: String = ""
    @Published public private(set) var recognitionResult: RecognitionResult = .empty
    @Published public private(set) var isRecording: Bool = false
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var isAuthorized: Bool = false

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    public init() {}

    // MARK: - Authorization

    public func requestAuthorization() async {
        // Microphone permission
        let micGranted: Bool = await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
        guard micGranted else {
            errorMessage = "마이크 권한이 필요합니다. 설정에서 권한을 허용해주세요."
            return
        }

        // Speech recognition permission
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { [weak self] status in
                Task { @MainActor in
                    self?.isAuthorized = (status == .authorized)
                    if status != .authorized {
                        self?.errorMessage = "음성 인식 권한이 필요합니다. 설정에서 권한을 허용해주세요."
                    }
                    continuation.resume()
                }
            }
        }
    }

    // MARK: - Recording

    public func startRecording() {
        guard isAuthorized else {
            errorMessage = "음성 인식 권한이 없습니다."
            return
        }
        guard let speechRecognizer, speechRecognizer.isAvailable else {
            errorMessage = "음성 인식을 사용할 수 없습니다."
            return
        }

        stopRecording()
        recognizedText = ""
        recognitionResult = .empty
        errorMessage = nil

        // 1) Configure audio session for high-quality capture
        guard configureHighQualityAudioSession() else { return }

        // 2) Build recognition request with quality options
        let request = buildRecognitionRequest()
        recognitionRequest = request

        // 3) Install high-quality audio tap
        installAudioTap(for: request)

        // 4) Start recognition task with segment-level extraction
        recognitionTask = speechRecognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor in
                self?.handleRecognitionResult(result, error: error)
            }
        }

        // 5) Start audio engine
        do {
            audioEngine.prepare()
            try audioEngine.start()
            isRecording = true
        } catch {
            errorMessage = "오디오 엔진 시작 실패: \(error.localizedDescription)"
            stopRecording()
        }
    }

    public func stopRecording() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        isRecording = false
    }

    // MARK: - Private: High-Quality Audio Configuration

    /// Configure audio session optimized for speech recognition accuracy.
    private func configureHighQualityAudioSession() -> Bool {
        let session = AVAudioSession.sharedInstance()
        do {
            // .measurement mode is specifically designed for audio analysis
            // .duckOthers reduces background audio that could interfere
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)

            // Request 48kHz sample rate — higher fidelity for pronunciation detection
            try session.setPreferredSampleRate(48_000)

            // Request minimal I/O buffer for low latency
            try session.setPreferredIOBufferDuration(0.005)

            try session.setActive(true, options: .notifyOthersOnDeactivation)
            return true
        } catch {
            errorMessage = "오디오 세션 설정 실패: \(error.localizedDescription)"
            return false
        }
    }

    /// Build a recognition request with quality-optimized settings.
    private func buildRecognitionRequest() -> SFSpeechAudioBufferRecognitionRequest {
        let request = SFSpeechAudioBufferRecognitionRequest()

        // Report partial results for real-time UI feedback
        request.shouldReportPartialResults = true

        // Use server-based recognition for highest accuracy (not on-device)
        // On-device is faster but less accurate for nuanced pronunciation
        request.requiresOnDeviceRecognition = false

        // Disable punctuation — we compare raw words only
        if #available(iOS 16.0, *) {
            request.addsPunctuation = false
        }

        // Contextual strings help the recognizer expect these words,
        // improving recognition accuracy for our specific word list
        request.contextualStrings = buildContextualStrings()

        // Dictation task hint — tells the engine to expect natural speech
        request.taskHint = .dictation

        return request
    }

    /// Build contextual strings from all word categories to prime the recognizer.
    private func buildContextualStrings() -> [String] {
        [
            "Apple", "Water", "Hello", "Thank you", "School", "Book", "Friend",
            "Family", "Music", "Happy", "Beautiful", "Student", "Teacher", "Computer", "Morning",
            "Environment", "Experience", "Restaurant", "Comfortable", "Necessary",
            "Temperature", "Interesting", "Opportunity", "Vocabulary", "Wednesday",
            "Photograph", "Determine", "Appreciate", "Imagine", "Knowledge",
            "Entrepreneur", "Phenomenon", "Sophisticated", "Pronunciation",
            "Particularly", "Exaggerate", "Conscience", "Hierarchy", "Thoroughly",
            "Archaeology", "Miscellaneous", "Onomatopoeia", "Simultaneously",
            "Unequivocally", "Quintessential",
            "How are you", "Nice to meet you", "What time is it",
            "I appreciate your help", "Could you repeat that",
            "Where is the nearest station", "I would like to order",
            "The weather is beautiful today", "Practice makes perfect",
            "Let me think about it",
        ]
    }

    /// Install an audio tap with an optimal format for speech recognition.
    private func installAudioTap(for request: SFSpeechAudioBufferRecognitionRequest) {
        let inputNode = audioEngine.inputNode
        let hardwareFormat = inputNode.outputFormat(forBus: 0)

        // Use the hardware's native format for best quality —
        // the Speech framework handles resampling internally.
        // Larger buffer (4096) captures more audio per callback, reducing gaps.
        let bufferSize: AVAudioFrameCount = 4096

        // Attempt to use mono Float32 format for cleaner signal
        if let monoFormat = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: hardwareFormat.sampleRate,
            channels: 1,
            interleaved: false
        ), monoFormat != hardwareFormat,
           let converter = AVAudioConverter(from: hardwareFormat, to: monoFormat) {

            inputNode.installTap(onBus: 0, bufferSize: bufferSize, format: hardwareFormat) { buffer, _ in
                guard let convertedBuffer = AVAudioPCMBuffer(
                    pcmFormat: monoFormat,
                    frameCapacity: bufferSize
                ) else { return }

                var error: NSError?
                let status = converter.convert(to: convertedBuffer, error: &error) { _, outStatus in
                    outStatus.pointee = .haveData
                    return buffer
                }
                if status != .error {
                    request.append(convertedBuffer)
                }
            }
        } else {
            // Hardware format is already suitable — use directly
            inputNode.installTap(onBus: 0, bufferSize: bufferSize, format: hardwareFormat) { buffer, _ in
                request.append(buffer)
            }
        }
    }

    // MARK: - Private: Result Handling

    /// Extract rich recognition data from the speech framework result.
    private func handleRecognitionResult(_ result: SFSpeechRecognitionResult?, error: Error?) {
        if let result {
            let transcription = result.bestTranscription
            recognizedText = transcription.formattedString

            // Extract segment-level confidence data
            let segments: [RecognitionSegment] = transcription.segments.map { seg in
                RecognitionSegment(
                    text: seg.substring,
                    confidence: seg.confidence,
                    duration: seg.duration,
                    timestamp: seg.timestamp
                )
            }

            // Collect alternative transcriptions for better matching
            let alternatives: [String] = result.transcriptions
                .prefix(5)
                .map(\.formattedString)

            recognitionResult = RecognitionResult(
                text: transcription.formattedString,
                segments: segments,
                alternativeTexts: alternatives
            )
        }

        if let error {
            let nsError = error as NSError
            // Ignore cancellation errors (code 216 = user cancelled)
            if nsError.domain != "kAFAssistantErrorDomain" || nsError.code != 216 {
                errorMessage = "인식 오류: \(error.localizedDescription)"
            }
            stopRecording()
        }

        if result?.isFinal == true {
            stopRecording()
        }
    }
}
