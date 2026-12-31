import XCTest
@testable import ClassroomCore

final class CheckTests: XCTestCase {
    func testAllLessonsHaveOneCorrectChoiceAndValidPrerequisites() {
        for id in LessonID.allCases {
            let check = LessonCheck.check(for: id)
            XCTAssertFalse(check.objective.isEmpty)
            XCTAssertEqual(check.choices.filter(\.isCorrect).count, 1)
            XCTAssertEqual(Set(check.choices.map(\.id)).count, 3)
            XCTAssertFalse(check.prerequisites.contains(id))
            XCTAssertTrue(check.choices.allSatisfy { !$0.feedback.isEmpty })
        }
    }

    func testNewCurriculumCorrectChoicesAndIndependentSessionIDs() throws {
        let expected: [(LessonID, String)] = [
            (.heatCapacity, "0"), (.thermalEquilibrium, "1"), (.latentHeat, "2"),
            (.waveSpeed, "1"), (.soundFrequency, "0"), (.waveReflection, "2"),
            (.ohmsLaw, "1"), (.seriesResistance, "0"), (.electricPower, "2"),
            (.kineticFriction, "1"), (.springForce, "0"), (.firstLawThermodynamics, "2"),
            (.wavePeriod, "1"), (.waveInterference, "2"), (.parallelResistance, "0")
        ]
        XCTAssertEqual(LessonID.allCases.count, 24)
        for (lesson, correctID) in expected {
            let check = LessonCheck.check(for: lesson)
            XCTAssertEqual(check.choices.first(where: { $0.isCorrect })?.id, correctID)
            var session = LessonSession(lesson: lesson, title: lesson.rawValue)
            XCTAssertTrue(session.finish("intro"))
            XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "理解"))
            XCTAssertTrue(session.finish(PhysicsLesson.lesson(lesson).check))
            XCTAssertTrue(session.attempt(choiceID: correctID))
            XCTAssertEqual(session.checkAttempts?.last?.isCorrect, true)
            let restored = try JSONDecoder().decode(LessonSession.self, from: JSONEncoder().encode(session))
            XCTAssertEqual(restored.lesson, lesson)
            XCTAssertEqual(restored, session)
        }
    }

    func testWrongChoiceThenCorrectAndSaveRoundTrip() throws {
        var session = LessonSession(lesson: .force, title: "運動方程式")
        XCTAssertTrue(session.finish("intro"))
        XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "理解"))
        XCTAssertTrue(session.finish("check"))
        XCTAssertFalse(session.attempt(choiceID: "missing"))
        let now = Date()
        XCTAssertTrue(session.attempt(choiceID: "1", now: now))
        XCTAssertFalse(session.attempt(choiceID: "1", now: now))
        XCTAssertTrue(session.showAnswer)
        XCTAssertTrue(session.attempt(choiceID: "0"))
        XCTAssertFalse(session.showAnswer)
        XCTAssertFalse(session.attempt(choiceID: "0"))
        XCTAssertEqual(session.checkAttempts?.map(\.isCorrect), [false, true])
        let encoded = try JSONEncoder().encode(session)
        XCTAssertEqual(try JSONDecoder().decode(LessonSession.self, from: encoded), session)
    }

    func testOldSessionWithoutCheckAttemptsDecodes() throws {
        let session = LessonSession(lesson: .uniformMotion, title: "旧データ")
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(session)) as? [String: Any])
        json.removeValue(forKey: "checkAttempts")
        let old = try JSONDecoder().decode(LessonSession.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(old.checkAttempts)
        XCTAssertEqual(old.lesson, .uniformMotion)
    }
}
