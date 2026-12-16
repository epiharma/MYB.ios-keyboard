import UIKit

final class KeyboardView: UIView {
    let globe = KeyboardKey(function: true)
    let touchObserver = KeyboardTouchObserver(target: nil, action: nil)

    private let shuffle = KeyboardKey(function: true)
    private let shift = KeyboardKey(function: true)
    private let page = KeyboardKey(function: true)
    private let space = KeyboardKey(function: true)
    private let returnKey = KeyboardKey(function: true)
    private let delete = KeyboardKey(function: true)
    private let intervals = RotationInterval.allCases
    private let intervalControl = UISegmentedControl(items: RotationInterval.allCases.map(\.label))
    private var characterKeys: [KeyboardKey] = []

    var onCharacter: ((Int) -> Void)?
    var onShuffle: (() -> Void)?
    var onShift: (() -> Void)?
    var onPage: (() -> Void)?
    var onSpace: (() -> Void)?
    var onReturn: (() -> Void)?
    var onDelete: (() -> Void)?
    var onInterval: ((RotationInterval) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemGroupedBackground
        isMultipleTouchEnabled = true
        touchObserver.cancelsTouchesInView = false
        touchObserver.delaysTouchesBegan = false
        touchObserver.delaysTouchesEnded = false
        addGestureRecognizer(touchObserver)

        let rows = UIStackView()
        rows.axis = .vertical
        rows.distribution = .fillEqually
        rows.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rows)
        NSLayoutConstraint.activate([
            rows.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: 3),
            rows.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -3),
            rows.topAnchor.constraint(equalTo: topAnchor, constant: 3),
            rows.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -3)
        ])

        configureControls()
        let settings = UIStackView(arrangedSubviews: [shuffle, intervalControl])
        settings.spacing = 4
        settings.alignment = .center
        rows.addArrangedSubview(settings)
        NSLayoutConstraint.activate([
            shuffle.widthAnchor.constraint(equalToConstant: 44),
            shuffle.heightAnchor.constraint(equalTo: settings.heightAnchor),
            intervalControl.heightAnchor.constraint(greaterThanOrEqualToConstant: 38)
        ])

        for _ in 0..<KeyboardPage.rowCount {
            let row = UIStackView()
            row.distribution = .fillEqually
            for _ in 0..<KeyboardPage.columnCount {
                let key = KeyboardKey()
                let index = characterKeys.count
                key.setPressAction { [weak self] in self?.onCharacter?(index) }
                characterKeys.append(key)
                row.addArrangedSubview(key)
            }
            rows.addArrangedSubview(row)
        }

        let functions = UIStackView(arrangedSubviews: [globe, page, shift, space, returnKey, delete])
        for key in [globe, page, shift, returnKey, delete] {
            key.widthAnchor.constraint(equalTo: functions.widthAnchor, multiplier: 0.15).isActive = true
        }
        rows.addArrangedSubview(functions)
    }

    required init?(coder: NSCoder) { fatalError("The keyboard view is created in code") }

    func render(_ presentation: KeyboardSession.Presentation) {
        UIView.performWithoutAnimation {
            for (key, character) in zip(characterKeys, presentation.keys) {
                key.setLabel(String(character))
            }
            let letters = presentation.page == .letters
            page.setLabel(letters ? "123" : "ABC", accessibilityLabel: letters ? "Numbers and symbols" : "Letters")
            shift.isEnabled = letters
            shift.isSelected = presentation.isShifted
            shift.setSymbol(presentation.isShifted ? "shift.fill" : "shift", accessibilityLabel: "Shift")
            shift.accessibilityValue = presentation.isShifted ? "On" : "Off"
        }
    }

    func showGlobe(_ show: Bool) {
        globe.alpha = show ? 1 : 0
        globe.isUserInteractionEnabled = show
        globe.accessibilityElementsHidden = !show
    }

    func showInterval(_ interval: RotationInterval) {
        intervalControl.selectedSegmentIndex = intervals.firstIndex(of: interval) ?? UISegmentedControl.noSegment
    }

    private func configureControls() {
        globe.setSymbol("globe", accessibilityLabel: "Next keyboard")
        shuffle.setSymbol("shuffle", accessibilityLabel: "Shuffle keys")
        shift.setSymbol("shift", accessibilityLabel: "Shift")
        space.setLabel("space", accessibilityLabel: "Space")
        returnKey.setSymbol("return", accessibilityLabel: "Return")
        delete.setSymbol("delete.left", accessibilityLabel: "Delete")

        shuffle.setPressAction { [weak self] in self?.onShuffle?() }
        shift.setPressAction { [weak self] in self?.onShift?() }
        page.setPressAction { [weak self] in self?.onPage?() }
        space.setPressAction { [weak self] in self?.onSpace?() }
        returnKey.setPressAction { [weak self] in self?.onReturn?() }
        delete.setPressAction { [weak self] in self?.onDelete?() }

        intervalControl.accessibilityLabel = "Auto-shuffle interval"
        intervalControl.addAction(UIAction { [weak self] _ in
            guard let self, self.intervals.indices.contains(self.intervalControl.selectedSegmentIndex) else { return }
            self.onInterval?(self.intervals[self.intervalControl.selectedSegmentIndex])
        }, for: .valueChanged)
    }
}
