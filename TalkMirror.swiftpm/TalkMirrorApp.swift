import SwiftUI

/// App entry point with full navigation flow:
/// Onboarding → Mode Select → Prompt → Breathing → Record → Analysis → Results → History
@main
struct TalkMirrorApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    enum AppScreen: Equatable {
        case onboarding
        case modeSelect
        case prompt(PracticeMode)
        case breathing
        case record
        case analysis
        case results
        case history
    }

    @StateObject private var analyzer = SpeechAnalyzer()
    @StateObject private var sessionStore = SessionStore()
    @State private var currentScreen: AppScreen = .onboarding
    @State private var metrics: SpeechMetrics?
    @State private var selectedMode: PracticeMode = .free
    @State private var selectedPrompt: String?
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            switch currentScreen {
            case .onboarding:
                OnboardingView {
                    navigateTo(.modeSelect)
                }
                .transition(.opacity)

            case .modeSelect:
                PracticeModeSelector { mode in
                    selectedMode = mode
                    navigateTo(.prompt(mode))
                }
                .transition(.opacity)

            case .prompt(let mode):
                SpeechPromptView(mode: mode) { prompt in
                    selectedPrompt = prompt
                    navigateTo(.breathing)
                }
                .transition(.opacity)

            case .breathing:
                BreathingExerciseView {
                    navigateTo(.record)
                }
                .transition(.opacity)

            case .record:
                RecordView(
                    analyzer: analyzer,
                    mode: selectedMode,
                    prompt: selectedPrompt
                ) {
                    let result = analyzer.stopRecording()
                    metrics = result
                    sessionStore.save(metrics: result)
                    navigateTo(.analysis)
                }
                .transition(.opacity)
                .onAppear {
                    Task { @MainActor in
                        // Request permissions right before recording
                        await analyzer.requestPermissions()

                        analyzer.practiceMode = selectedMode.title
                        analyzer.speechPrompt = selectedPrompt
                        analyzer.timeLimit = selectedMode.duration
                        analyzer.onTimeLimitReached = { [weak analyzer] in
                            guard let analyzer = analyzer, analyzer.isRecording else { return }
                            let result = analyzer.stopRecording()
                            metrics = result
                            sessionStore.save(metrics: result)
                            navigateTo(.analysis)
                        }
                        do {
                            try analyzer.startRecording()
                        } catch {
                            print("Recording error: \(error)")
                            errorMessage = error.localizedDescription
                        }
                    }
                }

            case .analysis:
                AnalysisView {
                    navigateTo(.results)
                }
                .transition(.opacity)

            case .results:
                if let metrics = metrics {
                    ResultsView(metrics: metrics, onTryAgain: {
                        self.metrics = nil
                        selectedPrompt = nil
                        navigateTo(.modeSelect)
                    }, onHistory: {
                        navigateTo(.history)
                    })
                    .transition(.opacity)
                }

            case .history:
                SessionHistoryView(store: sessionStore) {
                    navigateTo(.results)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: currentScreen)
        .alert("Recording Error", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK") {
                navigateTo(.modeSelect)
            }
        } message: {
            Text(errorMessage ?? "Unknown error occurred.")
        }
    }

    private func navigateTo(_ screen: AppScreen) {
        withAnimation(.easeInOut(duration: 0.35)) {
            currentScreen = screen
        }
    }
}
