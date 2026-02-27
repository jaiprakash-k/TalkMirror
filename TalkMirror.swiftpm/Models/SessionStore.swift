import Foundation

/// Persists session history using UserDefaults.
@MainActor
class SessionStore: ObservableObject {
    private static let storageKey = "talkmirror_sessions"

    @Published var sessions: [SessionSummary] = []

    init() {
        load()
    }

    func save(metrics: SpeechMetrics) {
        let summary = SessionSummary(from: metrics)
        sessions.insert(summary, at: 0)

        // Keep only last 20 sessions
        if sessions.count > 20 {
            sessions = Array(sessions.prefix(20))
        }
        persist()
    }

    func clear() {
        sessions = []
        persist()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey),
              let decoded = try? JSONDecoder().decode([SessionSummary].self, from: data)
        else { return }
        sessions = decoded
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        UserDefaults.standard.set(data, forKey: Self.storageKey)
    }
}
