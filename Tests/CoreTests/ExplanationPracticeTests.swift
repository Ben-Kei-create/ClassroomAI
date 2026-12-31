import XCTest
@testable import ClassroomCore

final class ExplanationPracticeTests: XCTestCase {
    func testEveryLessonHasDistinctPromptAndRubric() {
        let tasks = LessonID.allCases.map(ExplanationTask.task)
        XCTAssertEqual(tasks.count, 24)
        XCTAssertEqual(Set(tasks.map(\.prompt)).count, tasks.count)
        for task in tasks {
            XCTAssertFalse(task.prompt.isEmpty)
            XCTAssertEqual(task.criteria.count, 3)
            XCTAssertEqual(Set(task.criteria).count, 3)
            XCTAssertTrue(task.criteria.allSatisfy { !$0.isEmpty })
        }
    }

    func testCriteriaRequireRevealAndInvalidIndicesAreIgnored() {
        var check = ExplanationSelfCheck(criteriaCount: 3)
        XCTAssertFalse(check.revealed)
        check.toggle(0)
        XCTAssertTrue(check.selected.isEmpty)
        check.reveal()
        XCTAssertTrue(check.revealed)
        check.toggle(-1)
        check.toggle(3)
        XCTAssertTrue(check.selected.isEmpty)
        check.toggle(1)
        check.toggle(2)
        XCTAssertEqual(check.selected, [1, 2])
        check.toggle(1)
        XCTAssertEqual(check.selected, [2])
        check.reset()
        XCTAssertFalse(check.revealed)
        XCTAssertTrue(check.selected.isEmpty)
    }

    func testEmptyRubricCannotSelect() {
        var check = ExplanationSelfCheck(criteriaCount: -1)
        check.reveal()
        check.toggle(0)
        XCTAssertEqual(check.criteriaCount, 0)
        XCTAssertTrue(check.selected.isEmpty)
    }
}
