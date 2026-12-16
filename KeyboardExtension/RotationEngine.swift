import Foundation

@MainActor
final class RotationEngine {
    typealias Tick = @MainActor @Sendable () -> Void
    typealias CancelTimer = @MainActor () -> Void
    typealias ScheduleTimer = @MainActor (_ seconds: Int, _ tick: @escaping Tick) -> CancelTimer

    private let schedule: ScheduleTimer
    private var cancelTimer: CancelTimer?
    private var timerID: UUID?
    private var activeTouches: Set<ObjectIdentifier> = []
    private var needsRefresh = false
    private var needsManualShuffle = false
    private var needsAutomaticShuffle = false

    private(set) var isActive = false
    private(set) var interval: RotationInterval
    var onLayoutChange: ((Bool) -> Void)?

    init(interval: RotationInterval = .defaultValue, schedule: ScheduleTimer? = nil) {
        self.interval = interval
        self.schedule = schedule ?? Self.scheduleRepeatingTimer
    }

    func start() {
        guard !isActive else { return }
        isActive = true
        restartTimer()
    }

    func stop() {
        isActive = false
        invalidateTimer()
        activeTouches.removeAll()
        needsRefresh = false
        needsManualShuffle = false
        needsAutomaticShuffle = false
    }

    func setInterval(_ interval: RotationInterval) {
        guard interval != self.interval else { return }
        self.interval = interval
        needsAutomaticShuffle = false
        restartTimer()
    }

    func beginTouches(_ touches: Set<ObjectIdentifier>) {
        guard isActive else { return }
        activeTouches.formUnion(touches)
    }

    func endTouches(_ touches: Set<ObjectIdentifier>) {
        activeTouches.subtract(touches)
        applyPendingChange()
    }

    func requestShuffle() {
        guard isActive else { return }
        needsManualShuffle = true
        applyPendingChange()
    }

    func requestRefresh() {
        guard isActive else { return }
        needsRefresh = true
        applyPendingChange()
    }

    private func applyPendingChange() {
        guard isActive, activeTouches.isEmpty else { return }
        let shuffle = needsManualShuffle || needsAutomaticShuffle
        guard shuffle || needsRefresh else { return }
        needsRefresh = false
        needsManualShuffle = false
        needsAutomaticShuffle = false
        onLayoutChange?(shuffle)
    }

    private func restartTimer() {
        invalidateTimer()
        guard isActive, let seconds = interval.seconds else { return }

        let id = UUID()
        timerID = id
        cancelTimer = schedule(seconds) { [weak self] in
            guard let self, self.timerID == id else { return }
            self.needsAutomaticShuffle = true
            self.applyPendingChange()
        }
    }

    private func invalidateTimer() {
        timerID = nil
        cancelTimer?()
        cancelTimer = nil
    }

    private static func scheduleRepeatingTimer(seconds: Int, tick: @escaping Tick) -> CancelTimer {
        // The rotation clock must also tick while UIKit is tracking a control.
        let timer = Timer(timeInterval: TimeInterval(seconds), repeats: true) { _ in
            MainActor.assumeIsolated { tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        let lifetime = TimerLifetime(timer)
        return { lifetime.timer.invalidate() }
    }

    private final class TimerLifetime {
        let timer: Timer

        init(_ timer: Timer) {
            self.timer = timer
        }

        deinit {
            timer.invalidate()
        }
    }
}
