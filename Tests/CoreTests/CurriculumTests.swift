import Foundation
import XCTest
@testable import ClassroomCore

final class CurriculumTests: XCTestCase {
    func testBundledCatalogPreservesStableHierarchyAndCoverage() throws {
        let catalog = try CurriculumCatalog.loadBundled()
        XCTAssertEqual(catalog.schemaVersion, 1)
        XCTAssertEqual(catalog.subjects.map(\.id), ["basic", "physics"])
        XCTAssertEqual(catalog.subjects[0].units.map(\.id), ["mechanics", "heat", "waves", "electricity"])
        XCTAssertTrue(catalog.subjects[1].units.isEmpty)
        XCTAssertEqual(catalog.subjects[0].units[0].classrooms.map(\.id), ["motion", "fall", "laws", "energy"])
        XCTAssertEqual(catalog.topics.map(\.id), [
            .uniformMotion, .acceleration, .freeFall, .newtonsFirstLaw, .force, .actionReaction,
            .kineticFriction, .springForce, .work, .kineticEnergy, .conservationEnergy,
            .heatCapacity, .thermalEquilibrium, .latentHeat, .firstLawThermodynamics,
            .waveSpeed, .soundFrequency, .waveReflection, .wavePeriod, .waveInterference,
            .ohmsLaw, .seriesResistance, .electricPower, .parallelResistance
        ])
        XCTAssertEqual(Set(catalog.topics.map(\.id)), Set(LessonID.allCases))
        XCTAssertEqual(catalog.topics.first?.name, "等速直線運動")
        XCTAssertTrue(catalog.subjects[0].units.allSatisfy { !$0.objective.isEmpty })
    }

    func testRejectsUnsupportedVersionDuplicateHierarchyAndMissingLessons() throws {
        let catalog = try CurriculumCatalog.loadBundled()
        let original = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(catalog)) as? [String: Any])
        var invalid = original
        invalid["schemaVersion"] = 2
        XCTAssertThrowsError(try CurriculumCatalog.decode(JSONSerialization.data(withJSONObject: invalid))) {
            XCTAssertEqual($0 as? CurriculumCatalog.CatalogError, .unsupportedSchema)
        }

        invalid = original
        var subjects = try XCTUnwrap(original["subjects"] as? [[String: Any]])
        subjects[1]["id"] = subjects[0]["id"]
        invalid["subjects"] = subjects
        XCTAssertThrowsError(try CurriculumCatalog.decode(JSONSerialization.data(withJSONObject: invalid))) {
            XCTAssertEqual($0 as? CurriculumCatalog.CatalogError, .invalidIdentifiers)
        }

        invalid = original
        subjects = try XCTUnwrap(original["subjects"] as? [[String: Any]])
        subjects[0]["units"] = []
        invalid["subjects"] = subjects
        XCTAssertThrowsError(try CurriculumCatalog.decode(JSONSerialization.data(withJSONObject: invalid))) {
            XCTAssertEqual($0 as? CurriculumCatalog.CatalogError, .invalidLessonCoverage)
        }
    }

    func testRejectsDuplicateTopicUnknownTopicAndEmptyFields() throws {
        let catalog = try CurriculumCatalog.loadBundled()
        let original = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(catalog)) as? [String: Any])
        var subjects = try XCTUnwrap(original["subjects"] as? [[String: Any]])
        var units = try XCTUnwrap(subjects[0]["units"] as? [[String: Any]])
        var classrooms = try XCTUnwrap(units[0]["classrooms"] as? [[String: Any]])
        let originalTopics = try XCTUnwrap(classrooms[0]["topics"] as? [[String: Any]])
        func transformed(_ newTopics: [[String: Any]]) throws -> Data {
            var document = original
            classrooms[0]["topics"] = newTopics
            units[0]["classrooms"] = classrooms
            subjects[0]["units"] = units
            document["subjects"] = subjects
            return try JSONSerialization.data(withJSONObject: document)
        }
        var topics = originalTopics
        topics[1]["id"] = topics[0]["id"]
        XCTAssertThrowsError(try CurriculumCatalog.decode(transformed(topics))) {
            XCTAssertEqual($0 as? CurriculumCatalog.CatalogError, .invalidLessonCoverage)
        }
        topics = originalTopics
        topics[0]["id"] = "unknownLesson"
        XCTAssertThrowsError(try CurriculumCatalog.decode(transformed(topics)))
        topics = originalTopics
        topics[0]["initialPrompt"] = "   "
        XCTAssertThrowsError(try CurriculumCatalog.decode(transformed(topics))) {
            XCTAssertEqual($0 as? CurriculumCatalog.CatalogError, .emptyContent)
        }
        topics = originalTopics
        topics[0].removeValue(forKey: "name")
        XCTAssertThrowsError(try CurriculumCatalog.decode(transformed(topics)))
    }
}
