import UIKit

final class KeyboardKey: UIButton {
    var onAccessibilityActivate: (() -> Void)?

    init(function: Bool = false) {
        super.init(frame: .zero)
        var appearance = UIButton.Configuration.plain()
        appearance.baseForegroundColor = .label
        appearance.contentInsets = .zero
        appearance.background = .clear()
        appearance.background.cornerRadius = 6
        appearance.cornerStyle = .fixed
        appearance.background.backgroundInsets = .init(top: 2, leading: 2, bottom: 2, trailing: 2)
        appearance.titleTextAttributesTransformer = .init { incoming in
            var outgoing = incoming
            outgoing.font = function ? .systemFont(ofSize: 14, weight: .medium) : .systemFont(ofSize: 23)
            return outgoing
        }
        configuration = appearance
        titleLabel?.adjustsFontSizeToFitWidth = true
        titleLabel?.minimumScaleFactor = 0.7
        titleLabel?.numberOfLines = 1
        configurationUpdateHandler = { button in
            guard var appearance = button.configuration else { return }
            if button.isHighlighted || button.isSelected {
                appearance.background.backgroundColor = .systemGray3
            } else {
                appearance.background.backgroundColor = function ? .tertiarySystemFill : .secondarySystemGroupedBackground
            }
            button.configuration = appearance
        }
    }

    required init?(coder: NSCoder) { fatalError("Keyboard keys are created in code") }

    func setLabel(_ title: String, accessibilityLabel: String? = nil) {
        configuration?.title = title
        self.accessibilityLabel = accessibilityLabel ?? title
    }

    func setSymbol(_ name: String, accessibilityLabel: String) {
        configuration?.image = UIImage(systemName: name)
        configuration?.preferredSymbolConfigurationForImage = .init(pointSize: 17, weight: .medium)
        self.accessibilityLabel = accessibilityLabel
    }

    func setPressAction(_ action: @escaping () -> Void) {
        addAction(UIAction { _ in action() }, for: .touchUpInside)
        onAccessibilityActivate = action
    }

    override func accessibilityActivate() -> Bool {
        guard isEnabled else { return false }
        guard let onAccessibilityActivate else { return super.accessibilityActivate() }
        onAccessibilityActivate()
        return true
    }
}
