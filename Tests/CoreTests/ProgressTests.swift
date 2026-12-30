import Foundation
import XCTest
@testable import ClassroomCore

final class ProgressTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_700_000_000)

    private func readySession() -> LessonSession {
        var session = LessonSession(lesson: .force, title: "運動方程式", now: start)
        XCTAssertTrue(session.finish("intro", now: start))
        XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "理解", now: start))
        XCTAssertTrue(session.finish("check", now: start))
        return session
    }

    func testNoHistoryAndUngradedReveal() {
        XCTAssertEqual(LessonProgress(lesson: .force, session: nil, now: start).status, .notStarted)
        var session = readySession()
        XCTAssertEqual(LessonProgress(lesson: .force, session: session, now: start).status, .inProgress)
        XCTAssertTrue(session.reveal(now: start))
        let progress = LessonProgress(lesson: .force, session: session, now: start)
        XCTAssertEqual(progress.status, .reviewNeeded)
        XCTAssertEqual(progress.attemptCount, 0)
        XCTAssertEqual(progress.correctCount, 0)
    }

    func testWrongCorrectAndDueBoundary() {
        var session = readySession()
        XCTAssertTrue(session.attempt(choiceID: "1", now: start))
        XCTAssertEqual(LessonProgress(lesson: .force, session: session, now: start).status, .reviewNeeded)
        let correctAt = start.addingTimeInterval(1)
        XCTAssertTrue(session.attempt(choiceID: "0", now: correctAt))
        let recent = LessonProgress(lesson: .force, session: session, now: correctAt)
        XCTAssertEqual(recent.status, .recentlyCorrect)
        XCTAssertEqual(recent.correctCount, 1)
        XCTAssertEqual(recent.attemptCount, 2)
        XCTAssertEqual(recent.reviewAt, correctAt.addingTimeInterval(86400))
        XCTAssertEqual(LessonProgress(lesson: .force, session: session, now: correctAt.addingTimeInterval(86399)).status, .recentlyCorrect)
        XCTAssertEqual(LessonProgress(lesson: .force, session: session, now: correctAt.addingTimeInterval(86400)).status, .reviewNeeded)
        XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "再挑戦"))
        XCTAssertTrue(session.finish("check"))
        XCTAssertTrue(session.attempt(choiceID: "2"))
        XCTAssertEqual(LessonProgress(lesson: .force, session: session).status, .reviewNeeded)
    }

    func testSavedProgressAndCorruptFileAreReadOnly() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        let store = LocalSessionStore(directory: url)
        var session = readySession()
        XCTAssertTrue(session.attempt(choiceID: "0", now: start))
        try store.save(session)
        let corrupt = Data("not JSON".utf8)
        let corruptFile = url.appendingPathComponent("freeFall.json")
        try corrupt.write(to: corruptFile)
        let records = Dictionary(uniqueKeysWithValues: store.progress(now: start).map { ($0.lesson, $0.status) })
        XCTAssertEqual(records.count, LessonID.allCases.count)
        XCTAssertEqual(records[.force], .recentlyCorrect)
        XCTAssertEqual(records[.freeFall], .unavailable)
        XCTAssertEqual(records[.heatCapacity], .notStarted)
        XCTAssertEqual(try Data(contentsOf: corruptFile), corrupt)
        XCTAssertEqual(try store.load(.force), session)
        try store.remove(.force)
        XCTAssertEqual(store.progress(now: start).first(where: { $0.lesson == .force })?.status, .notStarted)
    }
}
