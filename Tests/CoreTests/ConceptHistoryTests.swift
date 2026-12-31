import Foundation
import XCTest
@testable import ClassroomCore

final class ConceptHistoryTests: XCTestCase {
    private func completeRun() throws -> ConceptQuizRun {
        var run = ConceptQuizRun()
        while let question = run.current {
            let answer = try XCTUnwrap(question.choices.first(where: \.isCorrect))
            XCTAssertTrue(run.answer(answer.id))
            XCTAssertTrue(run.advance())
        }
        return run
    }

    func testPartialRunCannotBeSavedAndCompletedRunHasValidScore() throws {
        XCTAssertNil(ConceptRecord(run: ConceptQuizRun()))
        XCTAssertNil(ConceptRecord(run: ConceptQuizRun(questions: [])))
        let completed = try completeRun()
        let record = try XCTUnwrap(ConceptRecord(run: completed))
        XCTAssertTrue(record.isValid)
        XCTAssertEqual(record.correctCount, 12)
        XCTAssertTrue(record.missedLessons.isEmpty)
        XCTAssertEqual(record.id, completed.id)
    }

    func testAtomicRoundTripAndIdempotentRetry() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = LocalConceptStore(directory: dir)
        XCTAssertEqual(try store.load(), [])
        let run = try completeRun()
        let first = try XCTUnwrap(ConceptRecord(run: run, now: Date(timeIntervalSince1970: 100)))
        let retry = try XCTUnwrap(ConceptRecord(run: run, now: Date(timeIntervalSince1970: 200)))
        XCTAssertEqual(try store.save(first), [first])
        XCTAssertEqual(try store.save(retry), [first])
        let second = try XCTUnwrap(ConceptRecord(run: completeRun()))
        XCTAssertNotEqual(first.id, second.id)
        XCTAssertEqual(try store.save(second), [first, second])
        XCTAssertEqual(try store.load(), [first, second])
        try store.removeAll()
        XCTAssertEqual(try store.load(), [])
    }

    func testInvalidArchiveCannotOverwriteAndOtherHistorySurvivesDeletion() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let sessionStore = LocalSessionStore(directory: root)
        let lesson = LessonSession(lesson: .force, title: "運動方程式")
        try sessionStore.save(lesson)
        let numeric = LocalNumericStore(directory: root.appendingPathComponent("NumericPractice"))
        let numericRecord = try numeric.append(.correct, lesson: .force, assisted: false)
        let store = LocalConceptStore(directory: root.appendingPathComponent("ConceptQuiz"))
        let record = try XCTUnwrap(ConceptRecord(run: completeRun()))
        _ = try store.save(record)
        let file = store.directory.appendingPathComponent("completed-v1.json")
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(record)) as? [String: Any])
        var invalid = json
        invalid["bankRevision"] = 999
        let badRevision = try JSONSerialization.data(withJSONObject: [invalid])
        invalid = json
        invalid["answers"] = ["bogus": "0"]
        let badAnswers = try JSONSerialization.data(withJSONObject: [invalid])
        for bad in [Data("bad".utf8), badRevision, badAnswers, try JSONEncoder().encode([record, record])] {
            try bad.write(to: file)
            XCTAssertThrowsError(try store.load())
            XCTAssertThrowsError(try store.save(record))
            XCTAssertEqual(try Data(contentsOf: file), bad)
        }
        try store.removeAll()
        XCTAssertEqual(try sessionStore.load(.force), lesson)
        XCTAssertEqual(try numeric.load(.force), numericRecord)
    }
}
