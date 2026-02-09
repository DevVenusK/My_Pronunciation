import SwiftUI
import PronunciationCore

public struct ContentView: View {
    @StateObject private var viewModel = PronunciationViewModel()

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    categoryPicker
                    ScoreBoardView(score: viewModel.score)
                    WordCardView(word: viewModel.currentWord)
                    controlButtons
                    recordingStatus
                    resultSection
                    HistoryListView(
                        entries: HistoryOperations.recent(10, from: viewModel.history)
                    )
                }
                .padding(.vertical)
            }
            .navigationTitle("My Pronunciation")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await viewModel.initialize()
            }
        }
    }

    // MARK: - Subviews

    private var categoryPicker: some View {
        Picker("카테고리", selection: $viewModel.selectedCategory) {
            ForEach(Category.allCases, id: \.self) { category in
                Text(category.rawValue).tag(category)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
        .onChange(of: viewModel.selectedCategory) {
            viewModel.loadNextWord()
        }
    }

    private var controlButtons: some View {
        HStack(spacing: 20) {
            // Listen button
            Button {
                viewModel.speakCurrentWord()
            } label: {
                Label("발음 듣기", systemImage: "speaker.wave.2.fill")
                    .font(.subheadline.weight(.medium))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule().fill(Color.green.opacity(0.15))
                    )
                    .foregroundStyle(.green)
            }
            .disabled(viewModel.currentWord == nil || viewModel.ttsService.isSpeaking)

            // Record button
            RecordButtonView(
                isRecording: viewModel.speechRecognizer.isRecording,
                isDisabled: viewModel.currentWord == nil || !viewModel.speechRecognizer.isAuthorized,
                onTap: { viewModel.toggleRecording() }
            )

            // Next button
            Button {
                viewModel.loadNextWord()
            } label: {
                Label("다음", systemImage: "forward.fill")
                    .font(.subheadline.weight(.medium))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule().fill(Color.purple.opacity(0.15))
                    )
                    .foregroundStyle(.purple)
            }
        }
    }

    private var recordingStatus: some View {
        Group {
            if viewModel.speechRecognizer.isRecording {
                HStack(spacing: 8) {
                    Circle()
                        .fill(.red)
                        .frame(width: 8, height: 8)
                    Text("듣고 있어요... 발음해주세요")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .transition(.opacity)
            }

            if let error = viewModel.speechRecognizer.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }
        }
        .animation(.easeInOut, value: viewModel.speechRecognizer.isRecording)
    }

    @ViewBuilder
    private var resultSection: some View {
        if let result = viewModel.lastResult {
            ResultView(result: result)
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.9).combined(with: .opacity),
                    removal: .opacity
                ))
                .animation(.spring(response: 0.4), value: viewModel.lastResult?.similarity)
        }
    }
}
