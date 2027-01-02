import XCTest
@testable import ClassroomCore

final class LessonRecapTests: XCTestCase {
    func testActualWrongThenCorrectWithPrerequisites() {
        var session = LessonSession(lesson: .acceleration, title: "加速度")
        XCTAssertTrue(LessonRecap(session: session).isInterrupted)
        XCTAssertTrue(session.finish("intro"))
        XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "理解"))
        XCTAssertTrue(session.finish("check"))
        XCTAssertEqual(LessonRecap(session: session).result, .noGrade)
        XCTAssertTrue(session.attempt(choiceID: "0"))
        let wrong = LessonRecap(session: session)
        XCTAssertEqual(wrong.result, .incorrect)
        XCTAssertEqual(wrong.attemptCount, 1)
        XCTAssertEqual(wrong.correctCount, 0)
        XCTAssertEqual(wrong.firstAttemptCorrect, false)
        XCTAssertFalse(wrong.correctedAfterError)
        XCTAssertEqual(wrong.prerequisites, [.uniformMotion])
        XCTAssertEqual(wrong.latestChoiceFeedback, LessonCheck.check(for: .acceleration).choices.first { $0.id == "0" }?.feedback)
        XCTAssertTrue(session.attempt(choiceID: "2"))
        let correct = LessonRecap(session: session)
        XCTAssertEqual(correct.result, .correct)
        XCTAssertEqual(correct.attemptCount, 2)
        XCTAssertEqual(correct.correctCount, 1)
        XCTAssertEqual(correct.firstAttemptCorrect, false)
        XCTAssertTrue(correct.correctedAfterError)
        XCTAssertFalse(correct.isInterrupted)
    }

    func testFirstSavedCorrectIsNotCorrectionAndLaterWrongDoesNotCountAsCorrected() {
        var session = LessonSession(lesson: .uniformMotion, title: "等速")
        XCTAssertTrue(session.finish("intro"))
        XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "理解"))
        XCTAssertTrue(session.finish("check"))
        XCTAssertTrue(session.attempt(choiceID: "0"))
        XCTAssertEqual(LessonRecap(session: session).firstAttemptCorrect, true)
        XCTAssertFalse(LessonRecap(session: session).correctedAfterError)
        XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "理解"))
        XCTAssertTrue(session.finish("check"))
        XCTAssertTrue(session.attempt(choiceID: "1"))
        let recap = LessonRecap(session: session)
        XCTAssertEqual(recap.result, .incorrect)
        XCTAssertEqual(recap.firstAttemptCorrect, true)
        XCTAssertFalse(recap.correctedAfterError)
    }

    func testViewedAnswerAndSelfReportNeverCountAsGrade() {
        var session = LessonSession(lesson: .uniformMotion, title: "等速")
        XCTAssertTrue(session.finish("intro"))
        XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "理解"))
        XCTAssertTrue(session.finish("check"))
        XCTAssertEqual(LessonRecap(session: session).result, .noGrade)
        XCTAssertTrue(session.reveal())
        let recap = LessonRecap(session: session)
        XCTAssertEqual(recap.result, .viewedAnswer)
        XCTAssertEqual(recap.attemptCount, 0)
        XCTAssertEqual(recap.correctCount, 0)
        XCTAssertNil(recap.firstAttemptCorrect)
        XCTAssertFalse(recap.correctedAfterError)
        XCTAssertNil(recap.latestChoiceFeedback)
        XCTAssertTrue(recap.prerequisites.isEmpty)
    }
}
