import Foundation
import XCTest
@testable import ClassroomCore

final class NumericHistoryTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    func testAssistedAndIndependentEvidence() {
        var record = NumericHistory(lesson: .force)
        XCTAssertFalse(record.record(.invalid, assisted: false, now: now))
        XCTAssertEqual(record.attempts.count, 0)
        XCTAssertTrue(record.record(.incorrect, assisted: false, now: now))
        XCTAssertEqual(NumericReview(lesson: .force, history: record, now: now).status, .reviewNeeded)
        XCTAssertTrue(record.record(.correct, assisted: true, now: now))
        let assisted = NumericReview(lesson: .force, history: record, now: now)
        XCTAssertEqual(assisted.independentCorrectCount, 0)
        XCTAssertEqual(assisted.status, .reviewNeeded)
        XCTAssertTrue(record.record(.correct, assisted: false, now: now))
        let independent = NumericReview(lesson: .force, history: record, now: now)
        XCTAssertEqual(independent.independentCorrectCount, 1)
        XCTAssertEqual(independent.attemptCount, 3)
        XCTAssertEqual(independent.status, .recentlyCorrect)
        XCTAssertEqual(NumericReview(lesson: .force, history: record, now: now.addingTimeInterval(86400)).status, .reviewNeeded)
    }

    func testWrongUnitIsNotCorrectEvidence() {
        var record = NumericHistory(lesson: .force)
        XCTAssertTrue(record.record(.wrongUnit, assisted: false, now: now))
        XCTAssertEqual(record.attempts.count, 1)
        XCTAssertFalse(record.attempts[0].isCorrect)
        XCTAssertEqual(NumericReview(lesson: .force, history: record, now: now).status, .reviewNeeded)
    }

    func testStorageRoundtripAndSeparateDeletion() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let choices = LocalSessionStore(directory: root)
        let numerics = LocalNumericStore(directory: root.appendingPathComponent("NumericPractice"))
        let lesson = LessonSession(lesson: .force, title: "運動方程式")
        try choices.save(lesson)
        let result = NumericPractice.exercise(for: .force)!.evaluate("3")
        XCTAssertNil(try numerics.append(.invalid, lesson: .force, assisted: false))
        XCTAssertNil(try numerics.load(.force))
        let saved = try numerics.append(result, lesson: .force, assisted: false, now: now)
        XCTAssertEqual(try numerics.load(.force), saved)
        XCTAssertEqual(try choices.load(.force), lesson)
        XCTAssertEqual(numerics.reviews(now: now).count, 19)
        XCTAssertEqual(numerics.reviews(now: now).first { $0.lesson == .force }?.status, .recentlyCorrect)
        try numerics.remove(.force)
        XCTAssertNil(try numerics.load(.force))
        XCTAssertEqual(try choices.load(.force), lesson)
        XCTAssertThrowsError(try numerics.append(.correct, lesson: .actionReaction, assisted: false))
    }

    func testCorruptOrMismatchedRecordsRemainUntouched() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let store = LocalNumericStore(directory: root)
        let url = root.appendingPathComponent("force-v1.json")
        for bad in [Data("broken".utf8), try JSONEncoder().encode(NumericHistory(lesson: .work)), try JSONEncoder().encode(NumericHistory(lesson: .force, revision: 2))] {
            try bad.write(to: url)
            XCTAssertThrowsError(try store.append(.correct, lesson: .force, assisted: false))
            XCTAssertEqual(try Data(contentsOf: url), bad)
            XCTAssertEqual(store.reviews(now: now).first { $0.lesson == .force }?.status, .unavailable)
        }
    }
}
