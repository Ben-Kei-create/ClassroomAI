import Foundation
import XCTest
@testable import ClassroomCore

final class CurriculumTests: XCTestCase {
    func testBundledCatalogPreservesStableHierarchyAndCoverage() throws {
        let catalog = try CurriculumCatalog.loadBundled()
        XCTAssertEqual(catalog.schemaVersion, 3)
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

    func testUnitPrerequisitesAreRealOptionalRelatedLessons() throws {
        let catalog = try CurriculumCatalog.loadBundled()
        let units = catalog.subjects[0].units
        XCTAssertEqual(units.map(\.prerequisiteLessons), [[], [.work, .conservationEnergy], [.uniformMotion], [.work]])
        for unit in units {
            XCTAssertFalse(unit.prerequisiteNote.isEmpty)
            for lesson in unit.prerequisiteLessons {
                XCTAssertNotNil(catalog.topic(lesson))
                XCTAssertFalse(unit.classrooms.flatMap(\.topics).contains { $0.id == lesson })
            }
        }
        let original = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(catalog)) as? [String: Any])
        for ids in [["work", "work"], ["heatCapacity"], ["unknownLesson"]] {
            var document = original
            var subjects = try XCTUnwrap(document["subjects"] as? [[String: Any]])
            var units = try XCTUnwrap(subjects[0]["units"] as? [[String: Any]])
            units[1]["prerequisiteLessons"] = ids
            subjects[0]["units"] = units
            document["subjects"] = subjects
            XCTAssertThrowsError(try CurriculumCatalog.decode(JSONSerialization.data(withJSONObject: document)))
        }
    }

    func testRejectsUnsupportedVersionDuplicateHierarchyAndMissingLessons() throws {
        let catalog = try CurriculumCatalog.loadBundled()
        let original = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(catalog)) as? [String: Any])
        var invalid = original
        invalid["schemaVersion"] = 999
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
    func testBundledPayloadDrivesActualLessonAndAssessmentEntryPoints() throws {
        let catalog = try CurriculumCatalog.loadBundled()
        for topic in catalog.topics {
            XCTAssertEqual(PhysicsLesson.lesson(topic.id), topic.content)
            XCTAssertEqual(LessonCheck.check(for: topic.id), topic.assessment)
            XCTAssertEqual(topic.assessment.choices.map(\.id), ["0", "1", "2"])
            XCTAssertEqual(topic.assessment.choices.filter(\.isCorrect).count, 1)
            XCTAssertFalse(topic.content.example.isEmpty)
        }
        XCTAssertTrue(try XCTUnwrap(catalog.topic(.uniformMotion)).content.answer.contains("+20 m"))
    }

    func testTopicGuidanceUsesRealPromptAndDistinctSelfReportRoutes() throws {
        let catalog = try CurriculumCatalog.loadBundled()
        for topic in catalog.topics {
            func response(_ tag: LessonFeedback) throws -> String {
                try catalog.response(for: topic.id, feedback: tag, freeText: "private text")
            }
            let start = try response(.start)
            XCTAssertTrue(start.contains(topic.initialPrompt))
            XCTAssertTrue(start.contains(topic.assessment.objective))
            let unsure = try response(.unsure)
            let confused = try response(.confused)
            XCTAssertNotEqual(unsure, confused)
            XCTAssertTrue(unsure.contains(topic.content.explanation))
            XCTAssertTrue(confused.contains(topic.content.introduction))
            if let prerequisiteID = topic.assessment.prerequisites.first {
                let prerequisite = try XCTUnwrap(catalog.topic(prerequisiteID))
                XCTAssertTrue(confused.contains(prerequisite.content.introduction))
            }
            XCTAssertTrue(try response(.understood).contains(topic.content.check))
            XCTAssertTrue(try response(.question).contains("解析できません"))
            for tag in [LessonFeedback.start, .understood, .unsure, .confused, .question] {
                XCTAssertFalse(try response(tag).contains("private text"))
            }
            var session = LessonSession(lesson: topic.id, title: topic.name)
            XCTAssertTrue(session.finish(start))
            XCTAssertTrue(session.queue(feedback: .confused, rawText: "", displayTag: "わからない"))
            XCTAssertTrue(session.finish(confused))
            XCTAssertFalse(session.showAnswer)
            XCTAssertNil(session.checkAttempts)
            XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "理解できた"))
            XCTAssertTrue(session.finish(try response(.understood)))
            XCTAssertTrue(session.showAnswer)
            XCTAssertNil(session.checkAttempts)
        }
    }

    func testRejectsInvalidAssessmentAndCyclicPrerequisites() throws {
        let catalog = try CurriculumCatalog.loadBundled()
        let original = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(catalog)) as? [String: Any])
        func changed(_ transform: (inout [[String: Any]]) throws -> Void) throws -> Data {
            var doc = original
            var subjects = try XCTUnwrap(doc["subjects"] as? [[String: Any]])
            var units = try XCTUnwrap(subjects[0]["units"] as? [[String: Any]])
            var classrooms = try XCTUnwrap(units[0]["classrooms"] as? [[String: Any]])
            var topics = try XCTUnwrap(classrooms[0]["topics"] as? [[String: Any]])
            try transform(&topics)
            classrooms[0]["topics"] = topics
            units[0]["classrooms"] = classrooms
            subjects[0]["units"] = units
            doc["subjects"] = subjects
            return try JSONSerialization.data(withJSONObject: doc)
        }
        let duplicateChoices = try changed { topics in
            var assessment = try XCTUnwrap(topics[0]["assessment"] as? [String: Any])
            var choices = try XCTUnwrap(assessment["choices"] as? [[String: Any]])
            choices[1]["id"] = choices[0]["id"]
            assessment["choices"] = choices
            topics[0]["assessment"] = assessment
        }
        XCTAssertThrowsError(try CurriculumCatalog.decode(duplicateChoices)) {
            XCTAssertEqual($0 as? CurriculumCatalog.CatalogError, .invalidAssessment)
        }
        let multipleCorrect = try changed { topics in
            var assessment = try XCTUnwrap(topics[0]["assessment"] as? [String: Any])
            var choices = try XCTUnwrap(assessment["choices"] as? [[String: Any]])
            choices[1]["isCorrect"] = true
            assessment["choices"] = choices
            topics[0]["assessment"] = assessment
        }
        XCTAssertThrowsError(try CurriculumCatalog.decode(multipleCorrect)) {
            XCTAssertEqual($0 as? CurriculumCatalog.CatalogError, .invalidAssessment)
        }
        let cycle = try changed { topics in
            var assessment = try XCTUnwrap(topics[0]["assessment"] as? [String: Any])
            assessment["prerequisites"] = ["acceleration"]
            topics[0]["assessment"] = assessment
        }
        XCTAssertThrowsError(try CurriculumCatalog.decode(cycle)) {
            XCTAssertEqual($0 as? CurriculumCatalog.CatalogError, .invalidPrerequisites)
        }
        let blankExample = try changed { topics in
            var content = try XCTUnwrap(topics[0]["content"] as? [String: Any])
            content["example"] = ""
            topics[0]["content"] = content
        }
        XCTAssertThrowsError(try CurriculumCatalog.decode(blankExample)) {
            XCTAssertEqual($0 as? CurriculumCatalog.CatalogError, .emptyContent)
        }
    }
}
