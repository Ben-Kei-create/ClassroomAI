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

        let opening = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "今回考えること：速度と時間から変位を求める")).firstMatch
        XCTAssertTrue(opening.waitForExistence(timeout: 10), app.debugDescription)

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
        // Before opening the lesson, prove that the persisted summary has the
        // actual counts (one correct of two attempts), not just a row identifier.
        let summary = app.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS %@", "正解 1 / 2 回")
        ).firstMatch
        XCTAssertTrue(summary.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(saved.isHittable, app.debugDescription)
        saved.tap()
        assertLessonNavigation(in: app)
        assertResult("正解", in: app)

        tapRoute("lesson-recap", in: app)
        XCTAssertTrue(app.navigationBars["学習の振り返り"].waitForExistence(timeout: 10))
        let first = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier == %@ AND label CONTAINS %@", "recap-first-attempt", "誤答")).firstMatch
        for _ in 0..<3 {
            if first.exists && first.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(first.waitForExistence(timeout: 10), app.debugDescription)
        let correction = app.descendants(matching: .any).matching(identifier: "recap-corrected").firstMatch
        if !correction.exists { app.swipeUp() }
        XCTAssertTrue(correction.waitForExistence(timeout: 10), app.debugDescription)
        tapRoute("recap-explanation", in: app)
        XCTAssertTrue(app.staticTexts["自分の言葉で説明する"].waitForExistence(timeout: 10), app.debugDescription)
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
    func testRelatedLearningRoutesReturnToRealLessonScreen() {
        let app = XCUIApplication()
        app.launchArguments = ["-privacyNoticeSeenV1", "YES"]
        app.launch()

        tapRoute("formula-list", in: app)
        XCTAssertTrue(app.navigationBars["公式・法則カード"].waitForExistence(timeout: 10))
        tapRoute("formula-card-acceleration", in: app)
        XCTAssertTrue(app.navigationBars["平均加速度"].waitForExistence(timeout: 10))
        tapRoute("formula-reveal", in: app)
        XCTAssertTrue(app.staticTexts["成立する条件"].waitForExistence(timeout: 10))
        tapRoute("formula-related-acceleration", in: app)
        XCTAssertTrue(app.navigationBars["加速度"].waitForExistence(timeout: 10), app.debugDescription)
        let check = app.buttons["lesson-check-start"]
        XCTAssertTrue(check.waitForExistence(timeout: 10), app.debugDescription)
        expectation(for: NSPredicate(format: "enabled == true"), evaluatedWith: check)
        waitForExpectations(timeout: 10)
        check.tap()
        tapRoute("lesson-choice-0", in: app)
        assertResult("誤答", in: app)
        tapRoute("lesson-recap", in: app)
        XCTAssertTrue(app.navigationBars["学習の振り返り"].waitForExistence(timeout: 10), app.debugDescription)
        let recapResult = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier == %@ AND label CONTAINS %@", "recap-result", "誤答")).firstMatch
        XCTAssertTrue(recapResult.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(app.descendants(matching: .any).matching(identifier: "recap-feedback").firstMatch.waitForExistence(timeout: 10))
        tapRoute("recap-prerequisite-uniformMotion", in: app)
        assertLessonNavigation(in: app)
        XCTAssertTrue(app.buttons["lesson-check-start"].waitForExistence(timeout: 10), app.debugDescription)

        app.terminate()
        app.launch()
        tapRoute("lab-list", in: app)
        XCTAssertTrue(app.navigationBars["物理ミニ実験"].waitForExistence(timeout: 10))
        tapRoute("lab-card-heat", in: app)
        XCTAssertTrue(app.navigationBars["水を温める熱量"].waitForExistence(timeout: 10))
        tapRoute("lab-related-heatCapacity", in: app)
        XCTAssertTrue(app.navigationBars["比熱と熱量"].waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(app.buttons["lesson-check-start"].waitForExistence(timeout: 10), app.debugDescription)

        tapRoute("lesson-numeric-practice", in: app)
        XCTAssertTrue(app.navigationBars["計算練習"].waitForExistence(timeout: 10))
        let answer = app.textFields["numeric-answer"]
        XCTAssertTrue(answer.waitForExistence(timeout: 10))
        answer.tap()
        answer.typeText("5.04")
        tapRoute("numeric-finish-input", in: app)
        // Unit options are explicit app buttons, not labels that may match
        // the software keyboard. Check selection and enabled state before grading.
        let grade = app.buttons["numeric-grade"]
        XCTAssertTrue(grade.waitForExistence(timeout: 10))
        XCTAssertFalse(grade.isEnabled)
        tapRoute("numeric-unit-option-m", in: app)
        assertSelectedUnit("m", in: app)
        XCTAssertTrue(grade.isEnabled)
        tapRoute("numeric-grade", in: app)
        assertNumericResult("単位を見直しましょう", in: app)

        tapRoute("numeric-unit-option-kJ", in: app)
        assertSelectedUnit("kJ", in: app)
        XCTAssertTrue(grade.isEnabled)
        tapRoute("numeric-grade", in: app)
        assertNumericResult("正解", in: app)
    }

    @MainActor
    func testUnitObjectiveLoadsFromBundledCurriculum() {
        let app = XCUIApplication()
        app.launchArguments = ["-privacyNoticeSeenV1", "YES"]
        app.launch()
        tapRoute("curriculum-unit-heat", in: app)
        XCTAssertTrue(app.navigationBars["熱"].waitForExistence(timeout: 10), app.debugDescription)
        let objective = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier == %@ AND label CONTAINS %@", "curriculum-unit-objective", "熱量・状態変化")).firstMatch
        XCTAssertTrue(objective.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(app.descendants(matching: .any).matching(identifier: "curriculum-unit-prerequisite").firstMatch.waitForExistence(timeout: 10))
        tapRoute("unit-prerequisite-work", in: app)
        XCTAssertTrue(app.navigationBars["仕事"].waitForExistence(timeout: 10), app.debugDescription)
        app.navigationBars["仕事"].buttons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["熱"].waitForExistence(timeout: 10), app.debugDescription)
        let classroom = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", "熱量と状態変化")).firstMatch
        if !classroom.isHittable { app.swipeUp() }
        XCTAssertTrue(classroom.waitForExistence(timeout: 10), app.debugDescription)
    }

    @MainActor
    func testMaximumTextLessonCanReachAndGradeChoice() {
        let app = XCUIApplication()
        app.launchArguments = ["-privacyNoticeSeenV1", "YES", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()

        tapRoute("curriculum-unit-mechanics", in: app, maxSwipes: 15)
        tapRoute("curriculum-classroom-fall", in: app, maxSwipes: 12)
        tapRoute("classroom-topic-freeFall", in: app)
        let jump = app.buttons["lesson-accessible-input"]
        XCTAssertTrue(jump.waitForExistence(timeout: 10), app.debugDescription)
        XCTAssertTrue(jump.isHittable)
        jump.tap()
        let start = app.buttons["lesson-check-start"]
        for _ in 0..<10 {
            if start.exists && start.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(start.exists && start.isHittable, app.debugDescription)
        expectation(for: NSPredicate(format: "enabled == true"), evaluatedWith: start)
        waitForExpectations(timeout: 10)
        start.tap()
        XCTAssertTrue(jump.waitForExistence(timeout: 10), app.debugDescription)
        jump.tap()
        tapRoute("lesson-choice-1", in: app, maxSwipes: 12)
        jump.tap()
        let result = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier == %@ AND label CONTAINS %@", "lesson-last-result", "正解")).firstMatch
        for _ in 0..<10 {
            if result.exists && result.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(result.exists && result.isHittable, app.debugDescription)
    }

    @MainActor
    private func assertSelectedUnit(_ expected: String, in app: XCUIApplication) {
        let selected = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier == %@ AND label == %@", "numeric-selected-unit", "選択した単位： " + expected)).firstMatch
        let exists = selected.waitForExistence(timeout: 10)
        if !exists { attachDiagnostic(in: app, name: "Unit selection " + expected) }
        XCTAssertTrue(exists, app.debugDescription)
    }

    @MainActor
    private func assertNumericResult(_ expected: String, in app: XCUIApplication) {
        let result = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier == %@ AND label CONTAINS %@", "numeric-result", expected)).firstMatch
        let exists = result.waitForExistence(timeout: 10)
        if !exists { attachDiagnostic(in: app, name: "Numeric result " + expected) }
        XCTAssertTrue(exists, app.debugDescription)
    }

    @MainActor
    private func tapRoute(_ identifier: String, in app: XCUIApplication, maxSwipes: Int = 5) {
        let element = app.descendants(matching: .any).matching(identifier: identifier).firstMatch
        for _ in 0..<maxSwipes {
            if element.exists && element.isHittable { break }
            app.swipeUp()
        }
        let hittable = element.exists && element.isHittable
        if !hittable { attachDiagnostic(in: app, name: "Route unavailable " + identifier) }
        XCTAssertTrue(hittable, app.debugDescription)
        element.tap()
    }

    @MainActor
    private func assertResult(_ expected: String, in app: XCUIApplication) {
        let label = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == %@ AND label CONTAINS %@", "lesson-last-result", expected)).firstMatch
        let exists = label.waitForExistence(timeout: 15)
        if !exists { attachDiagnostic(in: app, name: "Missing saved result") }
        XCTAssertTrue(exists, app.debugDescription)
    }
    @MainActor
    private func assertLessonNavigation(in app: XCUIApplication) {
        let reached = app.navigationBars["等速直線運動"].waitForExistence(timeout: 15)
        if !reached { attachDiagnostic(in: app, name: "History navigation did not reach lesson") }
        XCTAssertTrue(reached, app.debugDescription)
    }

    @MainActor
    private func attachDiagnostic(in app: XCUIApplication, name: String) {
        let image = XCTAttachment(screenshot: app.screenshot())
        image.name = name
        image.lifetime = .keepAlways
        add(image)
        let hierarchy = XCTAttachment(string: app.debugDescription)
        hierarchy.name = name + " accessibility hierarchy"
        hierarchy.lifetime = .keepAlways
        add(hierarchy)
    }
}
