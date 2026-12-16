import XCTest

final class LayoutEngineTests: XCTestCase {
    func testEachRandomizationPreservesEveryCharacterExactlyOnce() {
        let engine = LayoutEngine()
        let positions = KeyboardPage.rowCount * KeyboardPage.columnCount

        for page in KeyboardPage.allCases {
            let expected = Set(page.characters)
            XCTAssertEqual(expected.count, positions)
            for _ in 0..<50 {
                let layout = engine.makeLayout(for: page)
                XCTAssertEqual(layout.count, positions)
                XCTAssertEqual(Set(layout), expected)
            }
        }
    }

    func testGeneratesDifferentLayoutsAcrossRotations() {
        let engine = LayoutEngine()
        for page in KeyboardPage.allCases {
            let layouts = Set((0..<12).map { _ in engine.makeLayout(for: page) })
            XCTAssertGreaterThan(layouts.count, 1)
        }
    }

    func testPageRepertoireAndIntervalConfiguration() {
        XCTAssertTrue(Set("abcdefghijklmnopqrstuvwxyz").isSubset(of: Set(KeyboardPage.letters.characters)))
        XCTAssertTrue(Set("0123456789.,?!:;'\"-").isSubset(of: Set(KeyboardPage.symbols.characters)))
        XCTAssertEqual(RotationInterval.allCases.map(\.rawValue), [0, 5, 10, 15, 30, 60])
        XCTAssertEqual(RotationInterval.defaultValue.seconds, 10)
        XCTAssertNil(RotationInterval.off.seconds)
        for seconds in [-1, 1, 12, 45, 61] {
            XCTAssertNil(RotationInterval(rawValue: seconds))
        }
    }
}
