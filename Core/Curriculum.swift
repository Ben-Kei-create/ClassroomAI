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
}

public struct CurriculumCatalog: Codable, Sendable {
    public let schemaVersion: Int
    public let subjects: [CurriculumSubject]

    public var topics: [CurriculumTopic] {
        subjects.flatMap(\.units).flatMap(\.classrooms).flatMap(\.topics)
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
        guard schemaVersion == 1 else { throw CatalogError.unsupportedSchema }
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
    }

    public enum CatalogError: Error, Equatable {
        case missingResource, unsupportedSchema, invalidIdentifiers, invalidLessonCoverage, emptyContent
    }
}
