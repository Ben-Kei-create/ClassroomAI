import Foundation
import XCTest
@testable import ClassroomCore

final class NumericPracticeTests: XCTestCase {
    func testExercisesHaveIndependentExpectedValues() throws {
        let cases: [(LessonID, String)] = [
            (.uniformMotion, "-12"), (.acceleration, "-3"), (.freeFall, "14.7"),
            (.force, "3"), (.work, "-12"), (.kineticEnergy, "24"), (.conservationEnergy, "98"),
            (.heatCapacity, "5040"), (.thermalEquilibrium, "40"), (.latentHeat, "5010"),
            (.waveSpeed, "30"), (.ohmsLaw, "6"), (.seriesResistance, "12"), (.electricPower, "180"),
            (.kineticFriction, "6"), (.springForce, "6"), (.firstLawThermodynamics, "100"),
            (.wavePeriod, "0.4"), (.parallelResistance, "4")
        ]
        XCTAssertEqual(LessonID.allCases.compactMap(NumericPractice.exercise).count, cases.count)
        for (lesson, answer) in cases {
            let exercise = try XCTUnwrap(NumericPractice.exercise(for: lesson))
            XCTAssertFalse(exercise.prompt.isEmpty)
            XCTAssertFalse(exercise.unit.isEmpty)
            XCTAssertFalse(exercise.hint.isEmpty)
            XCTAssertFalse(exercise.explanation.isEmpty)
            XCTAssertEqual(exercise.evaluate(answer), .correct, "\(lesson)")
            XCTAssertEqual(exercise.evaluate(String(exercise.expected + 1)), .incorrect)
        }
        for id in [LessonID.newtonsFirstLaw, .actionReaction, .soundFrequency, .waveReflection, .waveInterference] {
            XCTAssertNil(NumericPractice.exercise(for: id))
        }
    }

    func testValidSignedDecimalAndTolerance() throws {
        let exercise = try XCTUnwrap(NumericPractice.exercise(for: .freeFall))
        XCTAssertEqual(exercise.evaluate("14.7"), .correct)
        XCTAssertEqual(exercise.evaluate("  ＋１４．７  "), .correct)
        XCTAssertEqual(exercise.evaluate("14.705"), .correct)
        XCTAssertEqual(exercise.evaluate("14.72"), .incorrect)
        let negative = try XCTUnwrap(NumericPractice.exercise(for: .work))
        XCTAssertEqual(negative.evaluate("−12"), .correct)
        XCTAssertEqual(negative.evaluate("12"), .incorrect)
    }

    func testInvalidValuesAreNotGraded() throws {
        let exercise = try XCTUnwrap(NumericPractice.exercise(for: .ohmsLaw))
        for input in ["", " ", "NaN", "inf", "1e100", "6 V", "3+3", "1,000", "６/１", "--6", "6 0", String(repeating: "9", count: 40)] {
            XCTAssertEqual(exercise.evaluate(input), .invalid, input)
        }
    }
}
