import XCTest
@testable import ClassroomCore

final class PhysicsLabTests: XCTestCase {
    func testKnownValuesAndProportionalRelationships() throws {
        XCTAssertEqual(try XCTUnwrap(PhysicsLab.motion.value(x: 5, parameter: -2)), -10, accuracy: 1e-10)
        XCTAssertEqual(try XCTUnwrap(PhysicsLab.motion.value(x: 10, parameter: 0)), 0, accuracy: 1e-10)
        XCTAssertEqual(try XCTUnwrap(PhysicsLab.heat.value(x: 10, parameter: 100)), 4200, accuracy: 1e-10)
        XCTAssertEqual(try XCTUnwrap(PhysicsLab.heat.value(x: 10, parameter: 200)), 8400, accuracy: 1e-10)
        XCTAssertEqual(try XCTUnwrap(PhysicsLab.wave.value(x: 2, parameter: 3)), 6, accuracy: 1e-10)
        XCTAssertEqual(try XCTUnwrap(PhysicsLab.wave.value(x: 4, parameter: 3)), 12, accuracy: 1e-10)
        XCTAssertEqual(try XCTUnwrap(PhysicsLab.circuit.value(x: 6, parameter: 3)), 2, accuracy: 1e-10)
        XCTAssertEqual(try XCTUnwrap(PhysicsLab.circuit.value(x: 6, parameter: 6)), 1, accuracy: 1e-10)
    }

    func testInvalidParametersAndFiniteFixedScale() {
        for lab in PhysicsLab.allCases {
            XCTAssertNil(lab.value(x: .nan, parameter: lab.defaultParameter))
            XCTAssertNil(lab.value(x: lab.defaultX, parameter: .infinity))
            XCTAssertNil(lab.value(x: lab.xRange.upperBound + 1, parameter: lab.defaultParameter))
            XCTAssertTrue(lab.samples(parameter: lab.parameterRange.lowerBound - 1).isEmpty)
            XCTAssertTrue(lab.xRange.contains(lab.defaultX))
            XCTAssertTrue(lab.parameterRange.contains(lab.defaultParameter))
            for parameter in [lab.parameterRange.lowerBound, lab.defaultParameter, lab.parameterRange.upperBound] {
                let points = lab.samples(parameter: parameter)
                XCTAssertEqual(points.count, 11)
                XCTAssertEqual(points.first?.x, lab.xRange.lowerBound)
                XCTAssertEqual(points.last?.x, lab.xRange.upperBound)
                XCTAssertEqual(Set(points.map(\.id)).count, 11)
                XCTAssertTrue(points.allSatisfy { $0.y.isFinite && lab.yRange.contains($0.y) })
            }
        }
        XCTAssertNil(PhysicsLab.circuit.value(x: 6, parameter: 0))
    }
}
