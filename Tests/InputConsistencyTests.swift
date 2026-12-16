import XCTest

final class InputConsistencyTests: XCTestCase {
    @MainActor
    func testPressUsesVisibleMappingWhileRotationIsPending() async {
        let rotation = RotationEngine(interval: .off)
        var generated = 0
        let session = KeyboardSession(rotation: rotation) { page in
            generated += 1
            return generated.isMultiple(of: 2) ? Array(page.characters.reversed()) : page.characters
        }
        let touch = NSObject()
        let id = ObjectIdentifier(touch)

        session.start()
        XCTAssertEqual(session.presentation?.keys.first, "a")
        rotation.beginTouches([id])
        rotation.requestShuffle()
        XCTAssertEqual(session.presentation?.keys.first, "a")
        XCTAssertEqual(session.characterForPress(at: 0), "a")
        rotation.endTouches([id])
        XCTAssertEqual(session.presentation?.keys.first, "!")
        XCTAssertEqual(session.characterForPress(at: 0), "!")
        XCTAssertNil(session.characterForPress(at: 30))
    }

    @MainActor
    func testShiftAndPageUpdatesWaitForRelease() async {
        let rotation = RotationEngine(interval: .off)
        let session = KeyboardSession(rotation: rotation) { $0.characters }
        let touch = NSObject()
        let id = ObjectIdentifier(touch)

        session.start()
        rotation.beginTouches([id])
        session.toggleShift()
        XCTAssertEqual(session.characterForPress(at: 0), "a")
        rotation.endTouches([id])
        XCTAssertEqual(session.presentation?.keys.first, "A")

        rotation.beginTouches([id])
        XCTAssertEqual(session.characterForPress(at: 0), "A")
        XCTAssertEqual(session.characterForPress(at: 1), "B")
        rotation.endTouches([id])
        XCTAssertEqual(session.characterForPress(at: 0), "a")

        rotation.beginTouches([id])
        session.switchPage()
        session.toggleShift()
        XCTAssertEqual(session.characterForPress(at: 0), "a")
        rotation.endTouches([id])
        XCTAssertEqual(session.presentation?.page, .symbols)
        XCTAssertEqual(session.presentation?.isShifted, false)
        XCTAssertEqual(session.characterForPress(at: 0), "0")
    }

    @MainActor
    func testNewSessionGeneratesFreshLayoutAndDiscardsPendingRotation() async {
        let rotation = RotationEngine(interval: .off)
        var generated = 0
        let session = KeyboardSession(rotation: rotation) { page in
            generated += 1
            return generated.isMultiple(of: 2) ? Array(page.characters.reversed()) : page.characters
        }
        let touch = NSObject()
        let id = ObjectIdentifier(touch)

        session.start()
        rotation.beginTouches([id])
        rotation.requestShuffle()
        session.stop()
        XCTAssertNil(session.characterForPress(at: 0))
        session.start()
        rotation.endTouches([id])
        XCTAssertEqual(generated, 2)
        XCTAssertEqual(session.characterForPress(at: 0), "!")
    }
}
