# 🎙️ TalkMirror

**Your Personal AI Speech Coach — Built with Swift Playgrounds**

TalkMirror transforms your iPad or Mac into an intelligent speech coach that listens, analyzes, and helps you become a confident public speaker.

---

## 🧠 The Problem

Public speaking anxiety affects over 75% of people. Most practice in front of a mirror with no real feedback — they can't objectively measure their pace, filler word usage, or vocal delivery. Traditional speech coaching is expensive and inaccessible to most.

## 💡 The Solution

TalkMirror uses on-device speech recognition and audio analysis to provide **real-time, data-driven feedback** on your speaking skills — completely offline and private.

---

## ✨ Features

| Feature | Description |
|---|---|
| 🎤 **Real-Time Speech Analysis** | Live transcription with waveform visualization during recording |
| 🔍 **Filler Word Detection** | Detects "um," "uh," "like," "you know," and other filler words using NLP |
| 📊 **Pace Tracking** | Measures words per minute with ideal range scoring (130–170 WPM) |
| 🔊 **Vocal Energy Analysis** | Calculates vocal variety from audio amplitude to detect monotone delivery |
| 📝 **Word Confidence Scoring** | Per-word clarity scores from speech recognition confidence values |
| 🫁 **Breathing Exercise** | Guided inhale-hold-exhale animation to calm nerves before speaking |
| 🎯 **Practice Modes** | Free Talk, Quick (2 min), Standard (5 min), and Extended (10 min) modes |
| 💬 **Speech Prompts** | Curated prompts across categories like Storytelling, Persuasion, and Impromptu |
| 📈 **Session History** | Track scores, pace, and filler usage over time with trend charts |
| 🏆 **Overall Score** | Composite 0–100 score based on pace, fillers, energy, and clarity |

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| **SwiftUI** | Declarative UI with animations, dark theme, and custom design system |
| **Speech Framework** | On-device `SFSpeechRecognizer` for real-time transcription & word confidence |
| **AVFoundation** | `AVAudioEngine` for microphone capture, RMS amplitude, and waveform data |
| **NaturalLanguage** | `NLTokenizer` for accurate filler word tokenization and detection |
| **Swift Charts** | Data visualizations for filler breakdown, session history, and progress trends |
| **Combine** | Reactive data flow between audio engine and UI for live updates |

> **Zero external dependencies** — built entirely with Apple's native frameworks.

---

## 📱 App Flow

```
Onboarding → Practice Mode → Speech Prompt → Breathing Exercise → Record → Analysis → Results → History
```

1. **Onboarding** — Introduction to TalkMirror's features
2. **Mode Select** — Choose Free Talk, Quick, Standard, or Extended
3. **Prompt Select** — Pick a speech topic or go freestyle
4. **Breathing Exercise** — 4-7-8 breathing pattern to reduce anxiety
5. **Recording** — Live waveform, filler alerts, and timer
6. **Analysis** — Animated processing transition
7. **Results** — Detailed metrics with score ring, pace gauge, filler breakdown, vocal energy, word confidence, transcript, and improvement tips
8. **History** — View past sessions and track progress over time

---

## 🏗️ Project Structure

```
TalkMirror.swiftpm/
├── Package.swift              # Swift Package definition
├── TalkMirrorApp.swift        # App entry point & navigation
├── Theme.swift                # Design system (colors, gradients, buttons)
├── Models/
│   ├── SpeechAnalyzer.swift   # Audio engine + speech recognition
│   ├── SpeechMetrics.swift    # Metrics computation & scoring
│   ├── FillerWordDetector.swift # NLP-based filler detection
│   └── SessionStore.swift     # Persistent session history
├── Views/
│   ├── OnboardingView.swift
│   ├── PracticeModeSelector.swift
│   ├── SpeechPromptView.swift
│   ├── BreathingExerciseView.swift
│   ├── RecordView.swift
│   ├── AnalysisView.swift
│   ├── ResultsView.swift
│   └── SessionHistoryView.swift
└── Components/
    ├── ScoreRingView.swift
    ├── PaceGauge.swift
    ├── WaveformView.swift
    ├── FillerBreakdownView.swift
    ├── FillerBadge.swift
    ├── VocalEnergyView.swift
    ├── WordConfidenceView.swift
    ├── TranscriptView.swift
    ├── MetricCard.swift
    └── ImprovementTipsView.swift
```

---

## 🎨 Design

TalkMirror uses a **warm, handcrafted dark theme** with a curated color palette:

- **Teal** `#2DD4BF` — Primary accent
- **Coral** `#F97066` — Warnings & filler highlights
- **Amber** `#FBBF24` — Secondary accent
- **Mint** `#6BE6B8` — Success states

The UI features rounded typography, glassmorphic cards, smooth spring animations, and SF Symbols throughout.

---

## ♿ Accessibility

- **VoiceOver** support via native SwiftUI components
- **Dynamic Type** — respects system text size preferences
- **High contrast** — bright accents on deep charcoal backgrounds
- **Large tap targets** — generous button padding for motor accessibility
- **Breathing exercise** — cognitive accessibility for speech anxiety

---

## 📋 Requirements

- **iOS 17.0+** / **iPadOS 17.0+**
- **Swift Playgrounds 4.5+** or **Xcode 16+**
- Microphone access required for speech recording
- Speech recognition permission required for transcription

---

## 🚀 Getting Started

1. Clone this repository
2. Open `TalkMirror.swiftpm` in **Swift Playgrounds** or **Xcode**
3. Run on a physical device (microphone required) or simulator
4. Grant microphone and speech recognition permissions when prompted

---

## 📄 License

This project is built for the **Apple Swift Student Challenge 2025**.

---

*Built with ❤️ using Swift and SwiftUI*
