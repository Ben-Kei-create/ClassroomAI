import Foundation

/// Reflects the most recent saved graded choice, not mastery or overall achievement.
public enum ReviewStatus: Equatable, Sendable {
    case notStarted, inProgress, reviewNeeded, recentlyCorrect, unavailable
}

public struct LessonProgress: Equatable, Sendable {
    public let lesson: LessonID
    public let status: ReviewStatus
    public let attemptCount: Int
    public let correctCount: Int
    public let lastAttemptAt: Date?
    public let reviewAt: Date?

    public static let reviewInterval: TimeInterval = 24 * 60 * 60

    public init(lesson: LessonID, session: LessonSession?, now: Date = Date(), unavailable: Bool = false) {
        self.lesson = lesson
        let attempts = session?.checkAttempts ?? []
        attemptCount = attempts.count
        correctCount = attempts.filter(\.isCorrect).count
        lastAttemptAt = attempts.last?.timestamp
        if unavailable {
            status = .unavailable
            reviewAt = nil
        } else if let last = attempts.last {
            // Last saved answer, rather than maximum timestamp, is authoritative.
            let next = last.isCorrect ? last.timestamp.addingTimeInterval(Self.reviewInterval) : last.timestamp
            reviewAt = next
            status = !last.isCorrect || now >= next ? .reviewNeeded : .recentlyCorrect
        } else if let session {
            // An answer peek (or old ungraded history) does not count as a correct response.
            status = session.revealedAnswer ? .reviewNeeded : .inProgress
            reviewAt = session.revealedAnswer ? session.updatedAt : nil
        } else {
            status = .notStarted
            reviewAt = nil
        }
    }
}

public extension LocalSessionStore {
    /// Reads only existing files. A failed read is distinct from no saved session.
    func progress(now: Date = Date()) -> [LessonProgress] {
        LessonID.allCases.map { lesson in
            do {
                return LessonProgress(lesson: lesson, session: try load(lesson), now: now)
            } catch {
                return LessonProgress(lesson: lesson, session: nil, now: now, unavailable: true)
            }
        }
    }

    static var applicationSupport: LocalSessionStore {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return .init(directory: support.appendingPathComponent("ClassroomAI", isDirectory: true))
    }
}
