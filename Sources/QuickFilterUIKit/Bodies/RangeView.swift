import UIKit
import QuickFilterCore

/// UIKit port of `RangeBody`: Min/Max numeric fields + preset chips.
public final class RangeView: UIView {
    private let store: FilterStore
    private let facetId: String
    private let appearance: QuickFilterAppearance

    private let minField = UITextField()
    private let maxField = UITextField()
    private let presetsStack = UIStackView()

    public init(store: FilterStore, facetId: String, appearance: QuickFilterAppearance = .default) {
        self.store = store
        self.facetId = facetId
        self.appearance = appearance
        super.init(frame: .zero)
        setup()
        reload()
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false
        let outer = UIStackView()
        outer.axis = .vertical
        outer.spacing = 12
        outer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(outer)
        NSLayoutConstraint.activate([
            outer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            outer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            outer.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            outer.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])

        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 12
        row.distribution = .fillEqually

        [minField, maxField].forEach {
            $0.borderStyle = .roundedRect
            $0.keyboardType = .decimalPad
            $0.addTarget(self, action: #selector(fieldsChanged), for: .editingChanged)
        }
        minField.placeholder = appearance.strings.priceMin
        maxField.placeholder = appearance.strings.priceMax
        row.addArrangedSubview(minField)
        row.addArrangedSubview(maxField)
        outer.addArrangedSubview(row)

        presetsStack.axis = .horizontal
        presetsStack.spacing = 8
        outer.addArrangedSubview(presetsStack)

        if let presets = store.facet(facetId)?.presets, !presets.isEmpty {
            for preset in presets {
                let button = UIButton(type: .system)
                button.setTitle(preset.label, for: .normal)
                button.tag = presets.firstIndex(where: { $0.id == preset.id }) ?? 0
                button.addAction(UIAction { [weak self] _ in
                    self?.applyPreset(preset)
                }, for: .touchUpInside)
                presetsStack.addArrangedSubview(button)
            }
        }
    }

    private func applyPreset(_ preset: RangePreset) {
        store.setRange(facetId: facetId, range: RangeValue(min: preset.min, max: preset.max))
        reload()
    }

    @objc private func fieldsChanged() {
        let min = Double(minField.text ?? "")
        let max = Double(maxField.text ?? "")
        store.setRange(facetId: facetId, range: RangeValue(min: min, max: max))
    }

    public func reload() {
        let range = store.rangeValue(for: facetId)
        minField.text = range.min.map { String(format: "%.0f", $0) }
        maxField.text = range.max.map { String(format: "%.0f", $0) }
    }
}
