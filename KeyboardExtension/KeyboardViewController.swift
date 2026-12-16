import UIKit

final class KeyboardViewController: UIInputViewController {
    private let session = KeyboardSession(rotation: RotationEngine())
    private let keyboard = KeyboardView(frame: .zero)
    private var preferredHeight: NSLayoutConstraint?

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let inputView else { return }
        keyboard.translatesAutoresizingMaskIntoConstraints = false
        inputView.addSubview(keyboard)
        NSLayoutConstraint.activate([
            keyboard.leadingAnchor.constraint(equalTo: inputView.leadingAnchor),
            keyboard.trailingAnchor.constraint(equalTo: inputView.trailingAnchor),
            keyboard.topAnchor.constraint(equalTo: inputView.topAnchor),
            keyboard.bottomAnchor.constraint(equalTo: inputView.bottomAnchor)
        ])
        let height = inputView.heightAnchor.constraint(equalToConstant: 250)
        height.priority = UILayoutPriority(999)
        height.isActive = true
        preferredHeight = height

        keyboard.touchObserver.onBegin = { [weak self] in self?.session.rotation.beginTouches($0) }
        keyboard.touchObserver.onEnd = { [weak self] in self?.session.rotation.endTouches($0) }
        keyboard.onShuffle = { [weak self] in self?.session.rotation.requestShuffle() }
        keyboard.onShift = { [weak self] in self?.session.toggleShift() }
        keyboard.onPage = { [weak self] in self?.session.switchPage() }
        keyboard.onInterval = { [weak self] in self?.session.rotation.setInterval($0) }
        keyboard.onCharacter = { [weak self] index in
            guard let self, let character = self.session.characterForPress(at: index) else { return }
            self.textDocumentProxy.insertText(String(character))
        }
        keyboard.onSpace = { [weak self] in self?.insert(" ") }
        keyboard.onReturn = { [weak self] in self?.insert("\n") }
        keyboard.onDelete = { [weak self] in
            guard let self, self.session.rotation.isActive else { return }
            self.textDocumentProxy.deleteBackward()
        }
        keyboard.globe.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        keyboard.globe.onAccessibilityActivate = { [weak self] in self?.advanceToNextInputMode() }
        session.onPresentationChange = { [weak self] in self?.keyboard.render($0) }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        keyboard.showInterval(session.rotation.interval)
        session.start()
    }

    override func viewWillDisappear(_ animated: Bool) {
        session.stop()
        super.viewWillDisappear(animated)
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        keyboard.showGlobe(needsInputModeSwitchKey)
        let height: CGFloat = traitCollection.verticalSizeClass == .compact ? 226 : 250
        if preferredHeight?.constant != height {
            preferredHeight?.constant = height
        }
    }

    private func insert(_ text: String) {
        guard session.rotation.isActive else { return }
        textDocumentProxy.insertText(text)
    }
}
