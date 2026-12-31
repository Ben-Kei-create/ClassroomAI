import XCTest
@testable import ClassroomCore

final class FormulaReferenceTests: XCTestCase {
    func testEveryLessonHasOneCompleteRecallCard() {
        let cards = FormulaCard.all
        XCTAssertEqual(cards.count, LessonID.allCases.count)
        XCTAssertEqual(Set(cards.map(\.id)), Set(LessonID.allCases))
        for card in cards {
            XCTAssertFalse(card.title.isEmpty)
            XCTAssertFalse(card.recall.isEmpty)
            XCTAssertFalse(card.relationship.isEmpty)
            XCTAssertFalse(card.symbols.isEmpty)
            XCTAssertFalse(card.condition.isEmpty)
            XCTAssertFalse(card.caution.isEmpty)
        }
        XCTAssertEqual(cards.filter { $0.domain == .mechanics }.count, 11)
        XCTAssertEqual(cards.filter { $0.domain == .heat }.count, 4)
        XCTAssertEqual(cards.filter { $0.domain == .waves }.count, 5)
        XCTAssertEqual(cards.filter { $0.domain == .electricity }.count, 4)
    }

    func testSearchByNameSymbolConditionAndMultipleWords() {
        XCTAssertEqual(FormulaCard.search("   ").map(\.id), FormulaCard.all.map(\.id))
        XCTAssertTrue(FormulaCard.search("並列").contains { $0.lesson == .parallelResistance })
        XCTAssertTrue(FormulaCard.search("Ｖ").contains { $0.lesson == .ohmsLaw })
        XCTAssertTrue(FormulaCard.search("空気抵抗").contains { $0.lesson == .freeFall })
        XCTAssertEqual(FormulaCard.search("熱力学　仕事").map(\.id), [.firstLawThermodynamics])
        XCTAssertTrue(FormulaCard.search("該当しない文字列xyz").isEmpty)
    }
}
