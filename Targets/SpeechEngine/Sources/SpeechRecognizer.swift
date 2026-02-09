import Foundation
import Speech
import AVFoundation

@MainActor
public final class SpeechRecognizer: ObservableObject, SpeechRecognizing {
    @Published public private(set) var recognizedText: String = ""
    @Published public private(set) var isRecording: Bool = false
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var isAuthorized: Bool = false

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    public init() {}

    public func requestAuthorization() async {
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
        errorMessage = nil

        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            errorMessage = "오디오 세션 설정 실패: \(error.localizedDescription)"
            return
        }

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest else {
            errorMessage = "음성 인식 요청을 생성할 수 없습니다."
            return
        }
        recognitionRequest.shouldReportPartialResults = true

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }

        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            Task { @MainActor in
                guard let self else { return }

                if let result {
                    self.recognizedText = result.bestTranscription.formattedString
                }

                if let error {
                    let nsError = error as NSError
                    if nsError.domain != "kAFAssistantErrorDomain" || nsError.code != 216 {
                        self.errorMessage = "인식 오류: \(error.localizedDescription)"
                    }
                    self.stopRecording()
                }

                if result?.isFinal == true {
                    self.stopRecording()
                }
            }
        }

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
}
