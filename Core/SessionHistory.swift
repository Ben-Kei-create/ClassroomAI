import Foundation

/// Only metadata is exposed by the history list; message text remains in the session.
public struct SessionSummary: Identifiable, Equatable, Sendable {
    public let lesson: LessonID
    public let startedAt: Date?
    public let updatedAt: Date
    public let messageCount: Int
    public let attemptCount: Int
    public let correctCount: Int
    public let isInterrupted: Bool
    public var id: LessonID { lesson }

    public init(session: LessonSession) {
        lesson = session.lesson
        startedAt = session.messages.first?.timestamp
        updatedAt = session.updatedAt
        messageCount = session.messages.count
        let attempts = session.checkAttempts ?? []
        attemptCount = attempts.count
        correctCount = attempts.filter(\.isCorrect).count
        isInterrupted = session.pending != nil
    }
}

public struct SessionHistorySnapshot: Equatable, Sendable {
    public let sessions: [SessionSummary]
    public let unavailable: [LessonID]

    public init(sessions: [SessionSummary] = [], unavailable: [LessonID] = []) {
        self.sessions = sessions
        self.unavailable = unavailable
    }

    /// Inclusive lower bound on last activity. Unknown or unreadable records are
    /// reported separately and never implicitly treated as unstarted.
    public func filtered(lessons: Set<LessonID>? = nil, since: Date? = nil) -> [SessionSummary] {
        sessions.filter { summary in
            (lessons?.contains(summary.lesson) ?? true) &&
                (since.map { summary.updatedAt >= $0 } ?? true)
        }.sorted {
            if $0.updatedAt != $1.updatedAt { return $0.updatedAt > $1.updatedAt }
            return $0.lesson.rawValue < $1.lesson.rawValue
        }
    }
}

public extension LocalSessionStore {
    func historySnapshot() -> SessionHistorySnapshot {
        var summaries: [SessionSummary] = []
        var unavailable: [LessonID] = []
        for lesson in LessonID.allCases {
            do {
                if let session = try load(lesson) { summaries.append(.init(session: session)) }
            } catch {
                unavailable.append(lesson)
            }
        }
        return .init(sessions: summaries, unavailable: unavailable)
    }
}
