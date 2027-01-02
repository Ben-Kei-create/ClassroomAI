import Foundation

public struct CurriculumSubject: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let units: [CurriculumUnit]
}

public struct CurriculumUnit: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let objective: String
    public let prerequisiteNote: String
    public let prerequisiteLessons: [LessonID]
    public let classrooms: [CurriculumClassroom]
}

public struct CurriculumClassroom: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let topics: [CurriculumTopic]
}

public struct CurriculumTopic: Codable, Identifiable, Hashable, Sendable {
    public let id: LessonID
    public let name: String
    public let initialPrompt: String
    public let content: PhysicsLesson
    public let assessment: LessonCheck
}

public struct CurriculumCatalog: Codable, Sendable {
    public let schemaVersion: Int
    public let subjects: [CurriculumSubject]

    public var topics: [CurriculumTopic] {
        subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics)
    }

    public func topic(_ id: LessonID) -> CurriculumTopic? {
        topics.first { $0.id == id }
    }

    /// Topic-specific guidance; self-reported tags are not evidence of mastery.
    public func response(for id: LessonID, feedback: LessonFeedback, freeText: String) throws -> String {
        guard let topic = topic(id) else { throw CatalogError.invalidLessonCoverage }
        let content = topic.content
        switch feedback {
        case .start:
            return "今回考えること：\(topic.initialPrompt)\n到達目標：\(topic.assessment.objective)\n\n"
                + content.response(to: .start, freeText: "")
                + "\n\n確認問題の正解を目指し、最後に自分の言葉で理由を説明できるか確かめましょう。"
        case .unsure:
            return "説明と例題を見比べましょう。\n\n" + content.explanation + "\n\n" + content.example
                + "\n\nどの数量が変わり、どの条件が同じかを考えてみましょう。"
        case .confused:
            let prerequisites = topic.assessment.prerequisites.compactMap { self.topic($0) }
            let foundation = prerequisites.first.map { "前提の見直し：\($0.name)\n\($0.content.introduction)\n\n" } ?? ""
            return "まず用語と条件から確認しましょう。\n\n" + foundation + content.introduction
                + "\n\n" + content.example
                + "\n\nまだ難しければ「振り返り・前提教材」から復習できます。"
        case .understood, .question:
            return content.response(to: feedback, freeText: freeText)
        }
    }

    /// Exactly the same validated resource is used by navigation and grading.
    public static let bundledResult: Result<CurriculumCatalog, Error> = Result {
        try loadBundled()
    }

    public static func loadBundled() throws -> CurriculumCatalog {
        guard let url = Bundle.module.url(forResource: "curriculum", withExtension: "json") else {
            throw CatalogError.missingResource
        }
        return try decode(Data(contentsOf: url))
    }

    public static func decode(_ data: Data) throws -> CurriculumCatalog {
        let catalog = try JSONDecoder().decode(CurriculumCatalog.self, from: data)
        try catalog.validate()
        return catalog
    }

    private func validate() throws {
        guard schemaVersion == 3 else { throw CatalogError.unsupportedSchema }
        func populated(_ text: String) -> Bool {
            !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        func checkIDs(_ ids: [String]) throws {
            guard ids.allSatisfy(populated), Set(ids).count == ids.count else {
                throw CatalogError.invalidIdentifiers
            }
        }

        let units = subjects.flatMap(\.units)
        let classrooms = units.flatMap(\.classrooms)
        try checkIDs(subjects.map(\.id))
        try checkIDs(units.map(\.id))
        try checkIDs(classrooms.map(\.id))
        let lessonIDs = topics.map(\.id)
        guard Set(lessonIDs).count == lessonIDs.count,
              Set(lessonIDs) == Set(LessonID.allCases) else {
            throw CatalogError.invalidLessonCoverage
        }
        guard !subjects.isEmpty,
              subjects.allSatisfy({ populated($0.name) }),
              units.allSatisfy({ populated($0.name) && populated($0.objective) }),
              classrooms.allSatisfy({ populated($0.name) && !$0.topics.isEmpty }),
              topics.allSatisfy({ populated($0.name) && populated($0.initialPrompt) }) else {
            throw CatalogError.emptyContent
        }

        for unit in units {
            let ownLessons = Set(unit.classrooms.flatMap(\.topics).map(\.id))
            let prerequisites = Set(unit.prerequisiteLessons)
            guard populated(unit.prerequisiteNote) else { throw CatalogError.emptyContent }
            guard prerequisites.count == unit.prerequisiteLessons.count,
                  prerequisites.isSubset(of: Set(lessonIDs)),
                  prerequisites.isDisjoint(with: ownLessons) else {
                throw CatalogError.invalidPrerequisites
            }
        }
        // Validate lesson payload as well as navigation metadata, without ever
        // consulting the public entry points (which use this same catalog).
        for topic in topics {
            let content = topic.content
            let assessment = topic.assessment
            guard [content.introduction, content.explanation, content.example, content.check, content.answer, assessment.objective].allSatisfy(populated),
                  assessment.choices.allSatisfy({ populated($0.text) && populated($0.feedback) }) else {
                throw CatalogError.emptyContent
            }
            guard assessment.choices.map(\.id) == ["0", "1", "2"],
                  assessment.choices.filter(\.isCorrect).count == 1,
                  Set(assessment.choices.map(\.text)).count == 3 else {
                throw CatalogError.invalidAssessment
            }
            let prerequisites = assessment.prerequisites
            guard Set(prerequisites).count == prerequisites.count,
                  !prerequisites.contains(topic.id),
                  Set(prerequisites).isSubset(of: Set(lessonIDs)) else {
                throw CatalogError.invalidPrerequisites
            }
        }
        let graph = Dictionary(uniqueKeysWithValues: topics.map { ($0.id, $0.assessment.prerequisites) })
        func visit(_ id: LessonID, ancestors: Set<LessonID>) throws {
            guard !ancestors.contains(id) else { throw CatalogError.invalidPrerequisites }
            for prerequisite in graph[id] ?? [] {
                try visit(prerequisite, ancestors: ancestors.union([id]))
            }
        }
        for lesson in lessonIDs { try visit(lesson, ancestors: []) }
    }

    public enum CatalogError: Error, Equatable {
        case missingResource, unsupportedSchema, invalidIdentifiers, invalidLessonCoverage, emptyContent
        case invalidAssessment, invalidPrerequisites
    }
}
