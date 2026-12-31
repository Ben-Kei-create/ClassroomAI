import XCTest
@testable import ClassroomCore

final class ConceptQuizTests: XCTestCase {
    func testBankIsDistinctAndComplete() {
        let bank = ConceptQuestion.bank
        XCTAssertEqual(bank.count, 12)
        XCTAssertEqual(Set(bank.map(\.id)).count, 12)
        XCTAssertEqual(Set(bank.map(\.lesson)).count, 12)
        let expected: [LessonID: String] = [
            .acceleration: "1", .newtonsFirstLaw: "0", .actionReaction: "2",
            .heatCapacity: "0", .thermalEquilibrium: "2", .latentHeat: "1",
            .waveSpeed: "2", .soundFrequency: "1", .waveReflection: "0",
            .ohmsLaw: "2", .seriesResistance: "1", .electricPower: "0"
        ]
        for question in bank {
            XCTAssertEqual(question.choices.filter(\.isCorrect).count, 1)
            XCTAssertEqual(question.choices.first(where: \.isCorrect)?.id, expected[question.lesson])
            XCTAssertFalse(question.prompt.isEmpty)
            XCTAssertNotEqual(question.prompt, PhysicsLesson.lesson(question.lesson).check)
            XCTAssertEqual(Set(question.choices.map(\.id)).count, 3)
            XCTAssertTrue(question.choices.allSatisfy { !$0.feedback.isEmpty })
        }
    }

    func testFirstResponseOnlyAndScore() throws {
        var run = ConceptQuizRun()
        XCTAssertFalse(run.advance())
        XCTAssertFalse(run.answer("missing"))
        let first = try XCTUnwrap(run.current)
        let wrong = try XCTUnwrap(first.choices.first { !$0.isCorrect })
        let correct = try XCTUnwrap(first.choices.first(where: \.isCorrect))
        XCTAssertTrue(run.answer(wrong.id))
        XCTAssertFalse(run.answer(correct.id))
        XCTAssertEqual(run.currentAnswer?.id, wrong.id)
        XCTAssertEqual(run.correctCount, 0)
        XCTAssertTrue(run.advance())
        while let question = run.current {
            let correct = try XCTUnwrap(question.choices.first(where: \.isCorrect))
            XCTAssertTrue(run.answer(correct.id))
            XCTAssertTrue(run.advance())
        }
        XCTAssertTrue(run.completed)
        XCTAssertEqual(run.answers.count, 12)
        XCTAssertEqual(run.correctCount, 11)
        XCTAssertEqual(run.missedLessons, [first.lesson])
        XCTAssertFalse(run.answer("0"))
        XCTAssertFalse(run.advance())
        XCTAssertNil(run.currentAnswer)
    }

    func testFreshRunDoesNotInheritPreviousAnswers() {
        var run = ConceptQuizRun()
        XCTAssertTrue(run.answer("0"))
        run = ConceptQuizRun()
        XCTAssertTrue(run.answers.isEmpty)
        XCTAssertEqual(run.index, 0)
        XCTAssertEqual(run.correctCount, 0)
    }
}
