import XCTest
@testable import ClassroomCore

final class SessionTests: XCTestCase {
    func testPendingRoundTripAndNoDuplicateTurn() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = LocalSessionStore(directory: dir)
        XCTAssertNil(try store.load(.acceleration))
        var session = LessonSession(lesson: .acceleration, title: "加速度")
        XCTAssertTrue(session.finish("intro"))
        XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "理解できた"))
        XCTAssertFalse(session.queue(feedback: .understood, rawText: "", displayTag: "理解できた"))
        try store.save(session)
        var restored = try XCTUnwrap(store.load(.acceleration))
        XCTAssertEqual(restored, session)
        XCTAssertTrue(restored.finish("確認"))
        XCTAssertFalse(restored.finish("duplicate"))
        XCTAssertTrue(restored.reveal())
        XCTAssertFalse(restored.reveal())
        try store.save(restored)
        XCTAssertEqual(try store.load(.acceleration), restored)
        XCTAssertNil(try store.load(.freeFall))
        try store.remove(.acceleration)
        XCTAssertNil(try store.load(.acceleration))
    }

    func testInputGuardsAndCorruptFilePreserved() throws {
        var session = LessonSession(lesson: .uniformMotion, title: "等速")
        XCTAssertTrue(session.finish("intro"))
        XCTAssertFalse(session.queue(feedback: .question, rawText: "  ", displayTag: "質問"))
        XCTAssertFalse(session.queue(feedback: .question, rawText: String(repeating: "a", count: 1001), displayTag: "質問"))
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent("uniformMotion.json")
        let invalid = Data("not-json".utf8)
        try invalid.write(to: url)
        XCTAssertThrowsError(try LocalSessionStore(directory: dir).load(.uniformMotion))
        XCTAssertEqual(try Data(contentsOf: url), invalid)
    }
}
