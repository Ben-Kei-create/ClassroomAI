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
