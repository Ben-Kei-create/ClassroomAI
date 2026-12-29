import Foundation
import ClassroomCore

protocol LessonService: Sendable {
    func response(for lesson: LessonID, feedback: LessonFeedback, freeText: String) async throws -> String
}

/// The baseline deliberately contains no remote provider, API key, or transcript logging.
struct OfflineLessonService: LessonService {
    func response(for lesson: LessonID, feedback: LessonFeedback, freeText: String) async throws -> String {
        try Task.checkCancellation()
        return PhysicsLesson.lesson(lesson).response(to: feedback, freeText: freeText)
    }
}
