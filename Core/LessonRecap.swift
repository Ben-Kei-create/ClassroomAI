import Foundation

/// A summary of what was actually recorded. Self-reported understanding is not a grade.
public struct LessonRecap: Sendable {
    public enum Result: Equatable, Sendable {
        case noGrade, viewedAnswer, incorrect, correct
    }
    public let lesson: LessonID
    public let objective: String
    public let result: Result
    public let attemptCount: Int
    public let correctCount: Int
    /// First recorded answer, not necessarily unaided or first exposure.
    public let firstAttemptCorrect: Bool?
    public let correctedAfterError: Bool
    public let latestChoiceFeedback: String?
    public let prerequisites: [LessonID]
    public let isInterrupted: Bool

    public init(session: LessonSession) {
        lesson = session.lesson
        let check = LessonCheck.check(for: lesson)
        objective = check.objective
        prerequisites = check.prerequisites
        isInterrupted = session.pending != nil
        let attempts = session.checkAttempts ?? []
        attemptCount = attempts.count
        correctCount = attempts.filter(\.isCorrect).count
        firstAttemptCorrect = attempts.first?.isCorrect
        correctedAfterError = attempts.last?.isCorrect == true && attempts.dropLast().contains { !$0.isCorrect }
        if let last = attempts.last {
            result = last.isCorrect ? .correct : .incorrect
            latestChoiceFeedback = check.choices.first { $0.id == last.choiceID }?.feedback
        } else {
            result = session.revealedAnswer ? .viewedAnswer : .noGrade
            latestChoiceFeedback = nil
        }
    }
}
