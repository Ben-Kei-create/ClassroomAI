import Foundation

public struct CheckChoice: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let text: String
    public let isCorrect: Bool
    public let feedback: String
}

public struct LessonCheck: Codable, Hashable, Sendable {
    public let objective: String
    public let prerequisites: [LessonID]
    public let choices: [CheckChoice]

    public static func check(for lesson: LessonID) -> LessonCheck {
        if let assessment = try? CurriculumCatalog.bundledResult.get().topic(lesson)?.assessment {
            return assessment
        }
        // No selectable answers or grades can result from unavailable content.
        return .init(objective: "収録教材を読み込めません。", prerequisites: [], choices: [])
    }
}
