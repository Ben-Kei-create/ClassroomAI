import Foundation
import ClassroomCore

protocol LessonService: Sendable {
    func response(for lesson: LessonID, feedback: LessonFeedback, freeText: String) async throws -> String
}

/// The baseline deliberately contains no remote provider, API key, or transcript logging.
struct OfflineLessonService: LessonService {
    func response(for lesson: LessonID, feedback: LessonFeedback, freeText: String) async throws -> String {
        try Task.checkCancellation()
        let catalog = try CurriculumCatalog.bundledResult.get()
        return try catalog.response(for: lesson, feedback: feedback, freeText: freeText)
    }
}
