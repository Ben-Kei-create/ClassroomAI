import Foundation
import XCTest
@testable import ClassroomCore

final class StudyPlanTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    private func fresh(_ lesson: LessonID) -> LessonProgress {
        .init(lesson: lesson, session: nil, now: now)
    }

    private func graded(_ lesson: LessonID, correct: Bool) throws -> LessonProgress {
        var session = LessonSession(lesson: lesson, title: lesson.rawValue, now: now)
        XCTAssertTrue(session.finish("intro", now: now))
        XCTAssertTrue(session.queue(feedback: .understood, rawText: "", displayTag: "確認", now: now))
        XCTAssertTrue(session.finish("check", now: now))
        let choice = try XCTUnwrap(LessonCheck.check(for: lesson).choices.first { $0.isCorrect == correct })
        XCTAssertTrue(session.attempt(choiceID: choice.id, now: now))
        return LessonProgress(lesson: lesson, session: session, now: now)
    }

    func testReviewThenContinueThenReadyNewTopic() throws {
        var number = NumericHistory(lesson: .ohmsLaw)
        XCTAssertTrue(number.record(.correct, assisted: true, now: now))
        let records: [LessonID: LessonProgress] = [
            .force: try graded(.force, correct: false),
            .acceleration: .init(lesson: .acceleration, session: LessonSession(lesson: .acceleration, title: "加速度"), now: now),
            .uniformMotion: try graded(.uniformMotion, correct: true),
            .waveSpeed: fresh(.waveSpeed),
            .freeFall: fresh(.freeFall)
        ]
        let plans = StudyPlan.suggestions(
            lessons: [.freeFall, .force, .ohmsLaw, .acceleration, .waveSpeed, .uniformMotion, .force],
            progress: records, numeric: [.ohmsLaw: NumericReview(lesson: .ohmsLaw, history: number, now: now)])
        XCTAssertEqual(plans.map(\.lesson), [.force, .ohmsLaw, .acceleration, .waveSpeed])
        XCTAssertEqual(plans.map(\.action), [.reviewChoice, .reviewNumeric, .continueLesson, .startLesson])
        XCTAssertEqual(Set(plans.map(\.id)).count, plans.count)
    }

    func testPrerequisiteRankingAndNoAccessGate() {
        let records: [LessonID: LessonProgress] = [
            .acceleration: fresh(.acceleration),
            .heatCapacity: fresh(.heatCapacity),
            .uniformMotion: fresh(.uniformMotion),
            .work: .init(lesson: .work, session: nil, now: now, unavailable: true)
        ]
        let plans = StudyPlan.suggestions(lessons: [.acceleration, .work, .heatCapacity, .uniformMotion], progress: records, numeric: [:], limit: 5)
        XCTAssertEqual(plans.map(\.lesson), [.heatCapacity, .uniformMotion, .acceleration])
        XCTAssertTrue(StudyPlan.suggestions(lessons: [.work], progress: [:], numeric: [:]).isEmpty)
        XCTAssertTrue(StudyPlan.suggestions(lessons: [.heatCapacity], progress: records, numeric: [:], limit: 0).isEmpty)
    }

    func testPrerequisitesAreAcyclic() {
        func visit(_ id: LessonID, ancestors: Set<LessonID>) {
            guard !ancestors.contains(id) else { XCTFail("Prerequisite cycle: \(id)"); return }
            for prerequisite in LessonCheck.check(for: id).prerequisites {
                visit(prerequisite, ancestors: ancestors.union([id]))
            }
        }
        for id in LessonID.allCases { visit(id, ancestors: []) }
    }
}
