import SwiftUI

/// Random speech prompt generator with 30+ topics.
struct SpeechPromptView: View {
    let mode: PracticeMode
    let onStart: @MainActor (String?) -> Void

    @State private var currentPrompt: SpeechTopic
    @State private var appeared = false

    init(mode: PracticeMode, onStart: @escaping @MainActor (String?) -> Void) {
        self.mode = mode
        self.onStart = onStart
        self._currentPrompt = State(initialValue: SpeechTopic.random())
    }

    var body: some View {
        ZStack {
            TM.bgPrimary.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Category badge
                Text(currentPrompt.category.uppercased())
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundStyle(TM.teal)
                    .tracking(2)

                // Prompt card
                VStack(spacing: 20) {
                    Image(systemName: currentPrompt.icon)
                        .font(.system(size: 36))
                        .foregroundStyle(TM.teal)

                    Text(currentPrompt.prompt)
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundStyle(TM.textPrimary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)

                    if let hint = currentPrompt.hint {
                        Text(hint)
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(TM.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(28)
                .frame(maxWidth: .infinity)
                .background(TM.card())
                .padding(.horizontal, 20)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 15)

                // Mode + time indicator
                HStack(spacing: 8) {
                    Image(systemName: mode.icon)
                        .foregroundStyle(mode.color)
                    Text(mode.title)
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundStyle(TM.textSecondary)
                    if let time = mode.timeLabel {
                        Text("•")
                            .foregroundStyle(TM.textMuted)
                        Text(time)
                            .font(.system(.subheadline, design: .monospaced, weight: .bold))
                            .foregroundStyle(mode.color)
                    }
                }

                Spacer()

                // Actions
                VStack(spacing: 14) {
                    Button {
                        onStart(currentPrompt.prompt)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "mic.fill")
                            Text("Start Speaking")
                        }
                    }
                    .buttonStyle(TM.PrimaryButtonStyle())

                    HStack(spacing: 16) {
                        Button {
                            withAnimation(.easeOut(duration: 0.3)) {
                                appeared = false
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                currentPrompt = SpeechTopic.random()
                                withAnimation(.easeOut(duration: 0.3)) {
                                    appeared = true
                                }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "shuffle")
                                Text("Shuffle")
                            }
                        }
                        .buttonStyle(TM.SecondaryButtonStyle())

                        Button {
                            onStart(nil)
                        } label: {
                            Text("Skip Prompt")
                        }
                        .buttonStyle(TM.SecondaryButtonStyle())
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.1)) {
                appeared = true
            }
        }
    }
}

// MARK: - Speech Topics

struct SpeechTopic {
    let prompt: String
    let category: String
    let icon: String
    let hint: String?

    static func random() -> SpeechTopic {
        allTopics.randomElement()!
    }

    static let allTopics: [SpeechTopic] = [
        // Personal
        SpeechTopic(prompt: "Describe the best day of your life", category: "Personal", icon: "sun.max.fill", hint: "Paint a vivid picture — what did you see, hear, feel?"),
        SpeechTopic(prompt: "Talk about a skill you're proud of learning", category: "Personal", icon: "star.fill", hint: "How did you learn it? What was the hardest part?"),
        SpeechTopic(prompt: "Share a lesson from a mistake you made", category: "Personal", icon: "lightbulb.fill", hint: "Be honest and reflective — what changed?"),
        SpeechTopic(prompt: "Describe your morning routine", category: "Personal", icon: "alarm.fill", hint: "Walk through it step by step"),
        SpeechTopic(prompt: "What would you tell your younger self?", category: "Personal", icon: "clock.arrow.circlepath", hint: nil),

        // Professional
        SpeechTopic(prompt: "Pitch an app idea to investors", category: "Professional", icon: "app.fill", hint: "What problem does it solve? Who needs it?"),
        SpeechTopic(prompt: "Explain why someone should hire you", category: "Professional", icon: "briefcase.fill", hint: "Focus on your unique strengths"),
        SpeechTopic(prompt: "Present your biggest achievement", category: "Professional", icon: "trophy.fill", hint: "What did you do and why did it matter?"),
        SpeechTopic(prompt: "Explain a complex topic simply", category: "Professional", icon: "brain.fill", hint: "Pick anything technical — make it clear to anyone"),
        SpeechTopic(prompt: "Describe your dream career in 5 years", category: "Professional", icon: "chart.line.uptrend.xyaxis", hint: nil),

        // Creative
        SpeechTopic(prompt: "Tell a story about an unexpected adventure", category: "Creative", icon: "map.fill", hint: "Build suspense — set the scene, then surprise"),
        SpeechTopic(prompt: "Describe a place that feels magical to you", category: "Creative", icon: "sparkles", hint: "Use all five senses"),
        SpeechTopic(prompt: "Invent a holiday and explain how to celebrate it", category: "Creative", icon: "party.popper.fill", hint: nil),
        SpeechTopic(prompt: "Narrate a day in the life of your pet", category: "Creative", icon: "pawprint.fill", hint: "Tell it from their perspective"),
        SpeechTopic(prompt: "Describe your ideal city of the future", category: "Creative", icon: "building.2.fill", hint: nil),

        // Opinion
        SpeechTopic(prompt: "Should students learn to code in school?", category: "Opinion", icon: "laptopcomputer", hint: "Take a clear position and defend it"),
        SpeechTopic(prompt: "Is social media mostly good or bad?", category: "Opinion", icon: "bubble.left.and.text.bubble.right.fill", hint: "Give specific examples"),
        SpeechTopic(prompt: "What's the most important invention ever?", category: "Opinion", icon: "gearshape.fill", hint: "Make a case — why this one?"),
        SpeechTopic(prompt: "Should AI replace human jobs?",category: "Opinion", icon: "cpu.fill", hint: nil),
        SpeechTopic(prompt: "Is traveling better than staying home?", category: "Opinion", icon: "airplane", hint: nil),

        // Quick & Fun
        SpeechTopic(prompt: "Convince someone to try your favorite food", category: "Fun", icon: "fork.knife", hint: "Make them hungry with your words!"),
        SpeechTopic(prompt: "Describe a movie using only 3 words, then explain", category: "Fun", icon: "film.fill", hint: nil),
        SpeechTopic(prompt: "Teach something in 30 seconds", category: "Fun", icon: "timer", hint: "Pick something simple — a kitchen hack, a life tip"),
        SpeechTopic(prompt: "Give an acceptance speech for a ridiculous award", category: "Fun", icon: "medal.fill", hint: "Have fun with it — 'Best Pillow Fluffer' etc."),
        SpeechTopic(prompt: "Sell an everyday object like it's revolutionary", category: "Fun", icon: "tag.fill", hint: "Infomercial energy — a pen, a spoon, anything"),

        // Impromptu
        SpeechTopic(prompt: "What does courage mean to you?", category: "Impromptu", icon: "flame.fill", hint: "Think for 5 seconds, then just start"),
        SpeechTopic(prompt: "Talk about a book, show, or movie that changed your perspective", category: "Impromptu", icon: "book.fill", hint: nil),
        SpeechTopic(prompt: "If you could have dinner with anyone, who and why?", category: "Impromptu", icon: "person.2.fill", hint: nil),
        SpeechTopic(prompt: "What would you do with an extra hour every day?", category: "Impromptu", icon: "hourglass", hint: nil),
        SpeechTopic(prompt: "Describe how you handle pressure", category: "Impromptu", icon: "mountain.2.fill", hint: "Give a real example"),
    ]
}
