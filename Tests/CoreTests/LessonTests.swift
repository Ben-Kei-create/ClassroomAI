import XCTest
@testable import ClassroomCore

final class LessonTests: XCTestCase {
    func testEveryLessonHasCompleteDistinctContent() {
        let lessons = LessonID.allCases.map(PhysicsLesson.lesson)
        XCTAssertEqual(Set(lessons.map(\.introduction)).count, LessonID.allCases.count)
        for lesson in lessons {
            for feedback in [LessonFeedback.start, .understood, .unsure, .confused, .question] {
                XCTAssertFalse(lesson.response(to: feedback, freeText: "").isEmpty)
            }
            XCTAssertFalse(lesson.answer.isEmpty)
        }
    }

    func testFreeTextIsNotPretendedToBeAnsweredOrEchoed() {
        for id in LessonID.allCases {
            let response = PhysicsLesson.lesson(id).response(to: .question, freeText: "private input")
            XCTAssertTrue(response.contains("解析できません"))
            XCTAssertFalse(response.contains("private input"))
        }
    }

    func testKnownPhysicsAnswers() {
        XCTAssertTrue(PhysicsLesson.lesson(.uniformMotion).answer.contains("+20 m"))
        XCTAssertTrue(PhysicsLesson.lesson(.acceleration).answer.contains("−3 m/s²"))
        XCTAssertTrue(PhysicsLesson.lesson(.freeFall).answer.contains("19.6 m/s"))
    }
}
