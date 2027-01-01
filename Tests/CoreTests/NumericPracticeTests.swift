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
    func testExplicitUnitsAndCanonicalTolerance() throws {
        let fixtures: [(LessonID, String, String)] = [
            (.uniformMotion, "-1200", "cm"), (.acceleration, "-300", "cm/s²"),
            (.freeFall, "52.92", "km/h"), (.heatCapacity, "5.04", "kJ"),
            (.thermalEquilibrium, "313.15", "K"), (.waveSpeed, "0.03", "kHz"),
            (.ohmsLaw, "6000", "mV"), (.springForce, "0.006", "kN"),
            (.wavePeriod, "400", "ms"), (.parallelResistance, "0.004", "kΩ")
        ]
        for (lesson, number, unit) in fixtures {
            let exercise = try XCTUnwrap(NumericPractice.exercise(for: lesson))
            XCTAssertTrue(exercise.unitOptions.contains(unit))
            XCTAssertEqual(exercise.evaluate(number, submittedUnit: unit), .correct, lesson.rawValue)
            let incompatible = try XCTUnwrap(exercise.unitOptions.first { $0 != exercise.unit && $0 != unit })
            XCTAssertEqual(exercise.evaluate(number, submittedUnit: incompatible), .wrongUnit)
            XCTAssertEqual(exercise.evaluate(number, submittedUnit: ""), .invalid)
            XCTAssertEqual(exercise.evaluate("NaN", submittedUnit: unit), .invalid)
        }
        let heat = try XCTUnwrap(NumericPractice.exercise(for: .heatCapacity))
        XCTAssertEqual(heat.evaluate("5.04005", submittedUnit: "kJ"), .correct)
        XCTAssertEqual(heat.evaluate("5.041", submittedUnit: "kJ"), .incorrect)
        XCTAssertEqual(heat.evaluate("5040", submittedUnit: "m"), .wrongUnit)
    }

    func testEveryExerciseOffersDistinctUnitOptions() {
        for exercise in LessonID.allCases.compactMap(NumericPractice.exercise) {
            XCTAssertTrue(exercise.unitOptions.contains(exercise.unit))
            XCTAssertEqual(Set(exercise.unitOptions).count, exercise.unitOptions.count)
            XCTAssertEqual(exercise.unitOptions.count, 4)
            XCTAssertEqual(exercise.evaluate(String(exercise.expected), submittedUnit: exercise.unit), .correct)
        }
    }
}
