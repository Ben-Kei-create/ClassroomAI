import Foundation
import XCTest
@testable import ClassroomCore

final class SessionHistoryTests: XCTestCase {
    func testSnapshotFiltersSortsAndPreservesUnreadableData() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = LocalSessionStore(directory: dir)
        let old = Date(timeIntervalSince1970: 100)
        let recent = Date(timeIntervalSince1970: 200)
        var force = LessonSession(lesson: .force, title: "運動方程式", now: old)
        XCTAssertTrue(force.finish("intro", now: old))
        XCTAssertTrue(force.queue(feedback: .understood, rawText: "", displayTag: "理解", now: recent))
        XCTAssertTrue(force.finish("check", now: recent))
        XCTAssertTrue(force.attempt(choiceID: "0", now: recent))
        try store.save(force)
        try store.save(LessonSession(lesson: .heatCapacity, title: "熱量", now: old))
        try store.save(LessonSession(lesson: .waveSpeed, title: "波", now: recent))
        let corruptURL = dir.appendingPathComponent("freeFall.json")
        let bad = Data("not JSON".utf8)
        try bad.write(to: corruptURL)
        let snapshot = store.historySnapshot()
        XCTAssertEqual(snapshot.unavailable, [.freeFall])
        XCTAssertEqual(snapshot.filtered().map(\.lesson), [.force, .waveSpeed, .heatCapacity])
        XCTAssertEqual(snapshot.filtered(since: recent).map(\.lesson), [.force, .waveSpeed])
        XCTAssertEqual(snapshot.filtered(lessons: [.heatCapacity, .force], since: recent).map(\.lesson), [.force])
        XCTAssertTrue(snapshot.filtered(lessons: []).isEmpty)
        let summary = try XCTUnwrap(snapshot.sessions.first { $0.lesson == .force })
        XCTAssertEqual(summary.startedAt, old)
        XCTAssertEqual(summary.updatedAt, recent)
        XCTAssertEqual(summary.messageCount, force.messages.count)
        XCTAssertEqual(summary.attemptCount, 1)
        XCTAssertEqual(summary.correctCount, 1)
        XCTAssertFalse(summary.isInterrupted)
        XCTAssertTrue(try XCTUnwrap(snapshot.sessions.first { $0.lesson == .waveSpeed }).isInterrupted)
        XCTAssertEqual(try Data(contentsOf: corruptURL), bad)
        XCTAssertEqual(try store.load(.force), force)
    }

    func testEmptyAndIndependentRemoval() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = LocalSessionStore(directory: root)
        XCTAssertTrue(store.historySnapshot().sessions.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: root.path))
        try store.save(LessonSession(lesson: .force, title: "運動方程式"))
        let numericStore = LocalNumericStore(directory: root.appendingPathComponent("NumericPractice"))
        let numericRecord = try numericStore.append(.correct, lesson: .force, assisted: false)
        try store.remove(.force)
        XCTAssertTrue(store.historySnapshot().sessions.isEmpty)
        XCTAssertEqual(try numericStore.load(.force), numericRecord)
    }
}
