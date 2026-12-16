import UIKit
import UIKit.UIGestureRecognizerSubclass

// Observe the whole keyboard, including gaps and controls, without consuming touches.
final class KeyboardTouchObserver: UIGestureRecognizer {
    private var tracked: Set<UITouch> = []
    var onBegin: ((Set<ObjectIdentifier>) -> Void)?
    var onEnd: ((Set<ObjectIdentifier>) -> Void)?

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { false }
    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { false }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        tracked.formUnion(touches)
        onBegin?(Set(touches.map(ObjectIdentifier.init)))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        finish(touches)
        if tracked.isEmpty { state = .failed }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        finish(touches)
        if tracked.isEmpty { state = .failed }
    }

    override func reset() {
        finish(tracked)
        super.reset()
    }

    private func finish(_ touches: Set<UITouch>) {
        let released = tracked.intersection(touches)
        guard !released.isEmpty else { return }
        tracked.subtract(released)
        // Let UIKit finish dispatching control actions before changing any key values.
        // Retain these touch objects until notification so their identities cannot be reused.
        DispatchQueue.main.async { [onEnd] in
            onEnd?(Set(released.map(ObjectIdentifier.init)))
        }
    }
}
