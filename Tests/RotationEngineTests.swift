import XCTest

@MainActor
final class TimerProbe {
    private(set) var intervals: [Int] = []
    private(set) var ticks: [RotationEngine.Tick] = []
    private(set) var cancellations = 0

    func schedule(_ seconds: Int, _ tick: @escaping RotationEngine.Tick) -> RotationEngine.CancelTimer {
        intervals.append(seconds)
        ticks.append(tick)
        return { [weak self] in self?.cancellations += 1 }
    }
}

final class RotationEngineTests: XCTestCase {
    @MainActor
    func testTimerLifecycleAndChangingInterval() async {
        let timer = TimerProbe()
        let engine = RotationEngine(schedule: timer.schedule)
        var changes: [Bool] = []
        engine.onLayoutChange = { changes.append($0) }

        XCTAssertTrue(timer.intervals.isEmpty)
        engine.start()
        engine.start()
        XCTAssertEqual(timer.intervals, [10])
        timer.ticks[0]()
        XCTAssertEqual(changes, [true])

        for interval in [RotationInterval.five, .fifteen, .thirty, .sixty] {
            engine.setInterval(interval)
        }
        XCTAssertEqual(timer.intervals, [10, 5, 15, 30, 60])
        XCTAssertEqual(timer.cancellations, 4)
        timer.ticks[0]()
        XCTAssertEqual(changes, [true])

        engine.setInterval(.off)
        XCTAssertEqual(timer.cancellations, 5)
        timer.ticks[4]()
        engine.stop()
        XCTAssertEqual(changes, [true])

        engine.setInterval(.five)
        XCTAssertEqual(timer.intervals.count, 5)
        engine.start()
        XCTAssertEqual(timer.intervals.last, 5)
        engine.stop()
        XCTAssertEqual(timer.cancellations, 6)
        timer.ticks[5]()
        XCTAssertEqual(changes, [true])
    }

    @MainActor
    func testManualRotationWhenAutomaticIsOff() async {
        let timer = TimerProbe()
        let engine = RotationEngine(interval: .off, schedule: timer.schedule)
        var changes: [Bool] = []
        engine.onLayoutChange = { changes.append($0) }

        engine.requestShuffle()
        XCTAssertTrue(changes.isEmpty)
        engine.start()
        engine.requestShuffle()
        XCTAssertTrue(timer.intervals.isEmpty)
        XCTAssertEqual(changes, [true])
    }

    @MainActor
    func testRotationsWaitForEveryTouchAndCoalesce() async {
        let timer = TimerProbe()
        let engine = RotationEngine(schedule: timer.schedule)
        var changes: [Bool] = []
        engine.onLayoutChange = { changes.append($0) }
        let first = NSObject()
        let second = NSObject()
        let a = ObjectIdentifier(first)
        let b = ObjectIdentifier(second)

        engine.start()
        engine.beginTouches([a, b])
        timer.ticks[0]()
        engine.requestShuffle()
        timer.ticks[0]()
        engine.endTouches([a])
        XCTAssertTrue(changes.isEmpty)
        engine.endTouches([b])
        XCTAssertEqual(changes, [true])
        engine.endTouches([b])
        XCTAssertEqual(changes, [true])
    }

    @MainActor
    func testDisablingAutomaticRotationDropsItsPendingTick() async {
        let timer = TimerProbe()
        let engine = RotationEngine(schedule: timer.schedule)
        var changes: [Bool] = []
        engine.onLayoutChange = { changes.append($0) }
        let touch = NSObject()
        let id = ObjectIdentifier(touch)

        engine.start()
        engine.beginTouches([id])
        timer.ticks[0]()
        engine.setInterval(.off)
        engine.endTouches([id])
        XCTAssertTrue(changes.isEmpty)
    }
}
