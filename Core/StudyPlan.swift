import Foundation

/// A transparent ordering of study suggestions from saved evidence, not a proficiency score.
public enum StudyAction: String, Equatable, Sendable {
    case reviewChoice, reviewNumeric, continueLesson, startLesson
}

public struct StudySuggestion: Identifiable, Equatable, Sendable {
    public let lesson: LessonID
    public let action: StudyAction
    public var id: String { lesson.rawValue + "-" + action.rawValue }
}

public enum StudyPlan {
    public static func suggestions(
        lessons: [LessonID],
        progress: [LessonID: LessonProgress],
        numeric: [LessonID: NumericReview],
        limit: Int = 4
    ) -> [StudySuggestion] {
        guard limit > 0 else { return [] }
        var seen = Set<LessonID>()
        let unique = lessons.filter { seen.insert($0).inserted }
        var output: [StudySuggestion] = []

        // Review saved evidence first; no inference from missing or unreadable records.
        for lesson in unique where progress[lesson]?.status == .reviewNeeded {
            output.append(.init(lesson: lesson, action: .reviewChoice))
        }
        for lesson in unique where numeric[lesson]?.status == .reviewNeeded {
            output.append(.init(lesson: lesson, action: .reviewNumeric))
        }
        for lesson in unique where progress[lesson]?.status == .inProgress {
            output.append(.init(lesson: lesson, action: .continueLesson))
        }

        // Favor introductory topics and topics whose prerequisites have a recent
        // correct choice. This only changes recommendations, never access.
        let fresh = unique.filter { progress[$0]?.status == .notStarted }
        let ready = fresh.filter { id in
            LessonCheck.check(for: id).prerequisites.allSatisfy { progress[$0]?.status == .recentlyCorrect }
        }
        let readyIDs = Set(ready)
        for lesson in ready + fresh.filter({ !readyIDs.contains($0) }) {
            output.append(.init(lesson: lesson, action: .startLesson))
        }
        return Array(output.prefix(limit))
    }
}
