import UIKit
import SwiftUI
import Pendo

/// A classic UIKit screen embedded in the SwiftUI app.
///
/// Demonstrates that Pendo's codeless analytics work for UIKit controls, how stable
/// `accessibilityIdentifier`s make Feature tagging reliable, and the UIKit flavours of
/// `pendoRecognizeClickAnalytics()` and `applyPendoSRPrivacy(_:)`.
final class UIKitLabViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let counterLabel = UILabel()
    private let pinLabel = UILabel()
    private var tapCount = 0
    private var pin = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIKit Lab"
        view.backgroundColor = .systemGroupedBackground
        layout()
        buildContent()
    }

    // MARK: Layout

    private func layout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 16
        view.addSubview(scrollView)
        scrollView.addSubview(stack)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            stack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
        ])
    }

    private func buildContent() {
        stack.addArrangedSubview(intro())
        stack.addArrangedSubview(controlsCard())
        stack.addArrangedSubview(tappableCardsSection())
        stack.addArrangedSubview(privacyCard())
        stack.addArrangedSubview(pinPadCard())
    }

    // MARK: Sections

    private func intro() -> UIView {
        let label = UILabel()
        label.numberOfLines = 0
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.text = "Everything here is plain UIKit. Pair with Pendo's designer to tag these controls as Features — each has a stable accessibilityIdentifier."
        return label
    }

    private func controlsCard() -> UIView {
        let button = UIButton(configuration: .filled(), primaryAction: UIAction { [weak self] _ in
            self?.tapCount += 1
            self?.counterLabel.text = "Tapped \(self?.tapCount ?? 0) times"
            Task { @MainActor in
                PendoService.shared.track("UIKit Button Tapped", properties: ["count": self?.tapCount ?? 0])
            }
        })
        button.configuration?.title = "Send UIKit track event"
        button.configuration?.image = UIImage(systemName: "paperplane.fill")
        button.configuration?.imagePadding = 8
        button.configuration?.cornerStyle = .large
        button.accessibilityIdentifier = "uikit-lab-track-button"

        counterLabel.text = "Tapped 0 times"
        counterLabel.font = .preferredFont(forTextStyle: .footnote)
        counterLabel.textColor = .secondaryLabel

        let segmented = UISegmentedControl(items: ["Daily", "Weekly", "Monthly"])
        segmented.selectedSegmentIndex = 1
        segmented.accessibilityIdentifier = "uikit-lab-segmented"
        segmented.addAction(UIAction { action in
            guard let control = action.sender as? UISegmentedControl else { return }
            let value = control.titleForSegment(at: control.selectedSegmentIndex) ?? ""
            Task { @MainActor in PendoService.shared.track("UIKit Segment Changed", properties: ["value": value]) }
        }, for: .valueChanged)

        let toggleRow = labeledRow("Email reports", control: {
            let toggle = UISwitch()
            toggle.isOn = true
            toggle.accessibilityIdentifier = "uikit-lab-switch"
            return toggle
        }())

        let slider = UISlider()
        slider.minimumValue = 0
        slider.maximumValue = 100
        slider.value = 40
        slider.accessibilityIdentifier = "uikit-lab-slider"

        return card(title: "Standard controls", views: [button, counterLabel, segmented, toggleRow, slider])
    }

    private func tappableCardsSection() -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.distribution = .fillEqually
        row.spacing = 12
        let items: [(String, String, UIColor)] = [("Reports", "chart.pie.fill", .systemPink), ("Team", "person.3.fill", .systemIndigo), ("Billing", "creditcard.fill", .systemTeal)]
        for (title, symbol, color) in items {
            let tile = TappableTile(title: title, symbol: symbol, color: color) {
                Task { @MainActor in PendoService.shared.track("UIKit Tile Tapped", properties: ["tile": title]) }
            }
            tile.accessibilityIdentifier = "uikit-lab-tile-\(title.lowercased())"
            // Custom views with gesture recognizers aren't buttons; make them taggable as Features.
            tile.pendoRecognizeClickAnalytics()
            row.addArrangedSubview(tile)
        }
        row.heightAnchor.constraint(equalToConstant: 96).isActive = true
        return card(title: "Custom tappable views", views: [row])
    }

    private func privacyCard() -> UIView {
        let publicLabel = UILabel()
        publicLabel.text = "Public marketing copy (unmasked)"
        publicLabel.numberOfLines = 0
        publicLabel.applyPendoSRPrivacy(.unmask)

        let maskedLabel = UILabel()
        maskedLabel.text = "Account balance: $12,480.22 (masked)"
        maskedLabel.numberOfLines = 0
        maskedLabel.applyPendoSRPrivacy(.mask)

        let notes = UITextField()
        notes.placeholder = "Private notes (masked by default)"
        notes.borderStyle = .roundedRect
        notes.accessibilityIdentifier = "uikit-lab-notes"

        let image = UIImageView(image: UIImage(systemName: "person.crop.square.filled.and.at.rectangle"))
        image.tintColor = .systemPurple
        image.contentMode = .scaleAspectFit
        image.heightAnchor.constraint(equalToConstant: 60).isActive = true
        // Masking only affects text; use .block to hide images.
        image.applyPendoSRPrivacy(.block)

        return card(title: "Session Replay privacy", views: [publicLabel, maskedLabel, notes, image])
    }

    private func pinPadCard() -> UIView {
        pinLabel.text = "Enter a 4-digit PIN"
        pinLabel.font = .monospacedDigitSystemFont(ofSize: 22, weight: .semibold)
        pinLabel.textAlignment = .center

        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = 8
        for rowDigits in [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["⌫", "0", "✓"]] {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 8
            row.distribution = .fillEqually
            for digit in rowDigits {
                let key = UIButton(configuration: .tinted(), primaryAction: UIAction { [weak self] _ in self?.pinKey(digit) })
                key.configuration?.title = digit
                key.heightAnchor.constraint(equalToConstant: 48).isActive = true
                row.addArrangedSubview(key)
            }
            grid.addArrangedSubview(row)
        }
        // Block the whole PIN pad: rendered as a gray box in replays and taps are never captured.
        grid.applyPendoSRPrivacy(.block)

        return card(title: "PIN pad (blocked in Session Replay)", views: [pinLabel, grid])
    }

    // MARK: Helpers

    private func pinKey(_ key: String) {
        switch key {
        case "⌫": pin = String(pin.dropLast())
        case "✓":
            let ok = pin.count == 4
            pinLabel.text = ok ? "PIN accepted ✓" : "PIN must be 4 digits"
            pin = ""
            return
        default: if pin.count < 4 { pin += key }
        }
        pinLabel.text = pin.isEmpty ? "Enter a 4-digit PIN" : String(repeating: "•", count: pin.count)
    }

    private func labeledRow(_ text: String, control: UIView) -> UIView {
        let label = UILabel()
        label.text = text
        let row = UIStackView(arrangedSubviews: [label, control])
        row.axis = .horizontal
        row.alignment = .center
        return row
    }

    private func card(title: String, views: [UIView]) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        let inner = UIStackView(arrangedSubviews: [titleLabel] + views)
        inner.axis = .vertical
        inner.spacing = 12
        inner.translatesAutoresizingMaskIntoConstraints = false

        let container = UIView()
        container.backgroundColor = .secondarySystemGroupedBackground
        container.layer.cornerRadius = 18
        container.layer.cornerCurve = .continuous
        container.addSubview(inner)
        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            inner.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16),
            inner.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            inner.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
        ])
        return container
    }
}

/// A custom tile driven by a tap gesture recognizer rather than UIButton.
private final class TappableTile: UIView {
    private let onTap: () -> Void

    init(title: String, symbol: String, color: UIColor, onTap: @escaping () -> Void) {
        self.onTap = onTap
        super.init(frame: .zero)
        backgroundColor = color.withAlphaComponent(0.15)
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous

        let icon = UIImageView(image: UIImage(systemName: symbol))
        icon.tintColor = color
        icon.contentMode = .scaleAspectFit
        icon.heightAnchor.constraint(equalToConstant: 28).isActive = true
        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [icon, label])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])

        isAccessibilityElement = true
        accessibilityLabel = title
        accessibilityTraits = .button
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func tapped() {
        UIView.animate(withDuration: 0.1, animations: { self.alpha = 0.6 }) { _ in
            UIView.animate(withDuration: 0.15) { self.alpha = 1 }
        }
        onTap()
    }
}

/// SwiftUI wrapper so the UIKit screen can be pushed from a NavigationStack.
struct UIKitLabView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIKitLabViewController { UIKitLabViewController() }
    func updateUIViewController(_ uiViewController: UIKitLabViewController, context: Context) {}
}
