import UIKit
import QuickFilterCore

/// A single pill/chip in the `QuickFilterBarView`. Renders `action | dropdown |
/// toggle | segment` chip kinds with active/badge/remove styling.
public final class ChipButton: UIControl {
    public var onTap: (() -> Void)?
    public var onRemove: (() -> Void)?

    private let label = UILabel()
    private let chevron = UIImageView()
    private let badgeLabel = UILabel()
    private let removeButton = UIButton(type: .system)
    private let stack = UIStackView()

    private var appearance = QuickFilterAppearance.default
    /// Raw theme value (e.g. 999 for a "pill"). Clamped to `bounds.height / 2`
    /// in `layoutSubviews()` — CALayer does NOT auto-clamp `cornerRadius`
    /// like CSS/React Native do, so passing 999 straight through produces a
    /// degenerate mask that clips the entire layer to nothing.
    private var desiredCornerRadius: CGFloat = 0

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        layer.masksToBounds = true
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        chevron.image = UIImage(systemName: "chevron.down")
        chevron.contentMode = .scaleAspectFit
        chevron.setContentHuggingPriority(.required, for: .horizontal)

        badgeLabel.font = .systemFont(ofSize: 11, weight: .bold)
        badgeLabel.textAlignment = .center
        badgeLabel.layer.masksToBounds = true

        removeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        removeButton.addTarget(self, action: #selector(handleRemove), for: .touchUpInside)

        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 6
        stack.isUserInteractionEnabled = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
        ])
        stack.addArrangedSubview(label)

        removeButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(removeButton)
        NSLayoutConstraint.activate([
            removeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            removeButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            removeButton.widthAnchor.constraint(equalToConstant: 20),
            removeButton.heightAnchor.constraint(equalToConstant: 20),
        ])

        addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    }

    public override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 36)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = min(desiredCornerRadius, bounds.height / 2)
    }

    @objc private func handleTap() { onTap?() }
    @objc private func handleRemove() { onRemove?() }

    /// Applies the derived `ChipState` + kind-specific chrome (chevron for
    /// dropdown/segment, remove button for a removable active toggle).
    public func configure(spec: ChipSpec, state: ChipState, appearance: QuickFilterAppearance) {
        self.appearance = appearance
        let theme = appearance.theme
        label.text = state.label
        desiredCornerRadius = CGFloat(theme.radius.chip)
        setNeedsLayout()

        let showChevron = spec.kind == .dropdown || spec.kind == .segment
        chevron.removeFromSuperview()
        if showChevron {
            stack.addArrangedSubview(chevron)
            chevron.transform = state.open ? CGAffineTransform(rotationAngle: .pi) : .identity
        }

        badgeLabel.removeFromSuperview()
        if state.badge > 0 {
            badgeLabel.text = "\(state.badge)"
            badgeLabel.textColor = UIColor(quickFilter: theme.colors.badgeText)
            badgeLabel.backgroundColor = UIColor(quickFilter: theme.colors.badgeBg)
            badgeLabel.layer.cornerRadius = 8
            stack.addArrangedSubview(badgeLabel)
            badgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 16).isActive = true
            badgeLabel.heightAnchor.constraint(equalToConstant: 16).isActive = true
        }

        let showRemove = spec.removable && state.active && spec.kind == .toggle
        removeButton.isHidden = !showRemove
        removeButton.accessibilityLabel = appearance.strings.removeLabel(state.label)

        if state.active {
            backgroundColor = theme.chipActiveStyle == .fill
                ? UIColor(quickFilter: theme.colors.chipActiveBorder)
                : UIColor(quickFilter: theme.colors.chipActiveBg)
            layer.borderWidth = theme.chipActiveStyle == .outline ? 1 : 0
            layer.borderColor = UIColor(quickFilter: theme.colors.chipActiveBorder).cgColor
            label.textColor = theme.chipActiveStyle == .fill
                ? UIColor(quickFilter: theme.colors.accentText)
                : UIColor(quickFilter: theme.colors.chipActiveBorder)
        } else {
            backgroundColor = UIColor(quickFilter: theme.colors.chipBg)
            layer.borderWidth = 0
            label.textColor = UIColor(quickFilter: theme.colors.chipText)
        }
        badgeLabel.textColor = UIColor(quickFilter: theme.colors.badgeText)
    }
}
