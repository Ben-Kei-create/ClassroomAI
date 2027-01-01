import XCTest

final class OfflineLearningSmokeTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testOfflineLessonCheckAndSavedHistoryAfterRelaunch() {
        let app = XCUIApplication()
        app.launchArguments = ["-privacyNoticeSeenV1", "NO"]
        app.launch()
        let notice = app.alerts["学習を始める前に"]
        XCTAssertTrue(notice.waitForExistence(timeout: 15))
        notice.buttons["確認しました"].tap()

        let suggestion = app.descendants(matching: .any).matching(identifier: "suggestion-uniformMotion-startLesson").firstMatch
        for _ in 0..<5 {
            if suggestion.exists && suggestion.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(suggestion.exists && suggestion.isHittable)
        suggestion.tap()
        XCTAssertTrue(app.navigationBars["等速直線運動"].waitForExistence(timeout: 10))

        let start = app.buttons["lesson-check-start"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        let enabled = NSPredicate(format: "enabled == true")
        expectation(for: enabled, evaluatedWith: start)
        waitForExpectations(timeout: 10)
        start.tap()

        let wrong = app.buttons["lesson-choice-1"]
        XCTAssertTrue(wrong.waitForExistence(timeout: 10))
        wrong.tap()
        assertResult("誤答", in: app)
        let correct = app.buttons["lesson-choice-0"]
        XCTAssertTrue(correct.waitForExistence(timeout: 10))
        correct.tap()
        assertResult("正解", in: app)

        app.terminate()
        app.launchArguments = ["-privacyNoticeSeenV1", "YES"]
        app.launch()
        let history = app.descendants(matching: .any).matching(identifier: "history-list").firstMatch
        XCTAssertTrue(history.waitForExistence(timeout: 10))
        history.tap()
        XCTAssertTrue(app.navigationBars["会話履歴"].waitForExistence(timeout: 10))
        let saved = app.descendants(matching: .any).matching(identifier: "history-lesson-uniformMotion").firstMatch
        XCTAssertTrue(saved.waitForExistence(timeout: 10))
        saved.tap()
        assertResult("正解", in: app)

        app.tabBars.buttons["設定"].tap()
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout: 10))
        let offline = app.staticTexts["オフライン教材版"]
        for _ in 0..<3 {
            if offline.exists && offline.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(offline.exists)
    }
    @MainActor
    private func assertResult(_ expected: String, in app: XCUIApplication) {
        let label = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@ AND label CONTAINS %@", "lesson-last-result", expected)).firstMatch
        XCTAssertTrue(label.waitForExistence(timeout: 10))
    }
}
