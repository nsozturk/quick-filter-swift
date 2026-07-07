import UIKit
import Combine
import QuickFilterCore

/// UIKit port of `<FilterDropdown>`: a card that drops down below the bar for
/// whichever facet's dropdown chip was tapped, showing the facet's body +
/// Clear/Apply footer (deferred apply) or nothing (instant facets commit as
/// you interact, so no separate footer is needed).
///
/// Mount one `FilterDropdownView` per screen (below your `QuickFilterBarView`),
/// matching the RN `<FilterDropdown topOffset={barBottomY} />` pattern.
public final class FilterDropdownView: UIView {
    private let store: FilterStore
    private let appearance: QuickFilterAppearance
    private var cancellable: AnyCancellable?
    private let card = UIView()
    private let contentContainer = UIView()
    private let footer = UIStackView()
    private var currentFacetId: String?

    public init(store: FilterStore, appearance: QuickFilterAppearance = .default) {
        self.store = store
        self.appearance = appearance
        super.init(frame: .zero)
        setup()
        observe()
        rebuild()
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func setup() {
        isUserInteractionEnabled = true
        card.backgroundColor = UIColor(quickFilter: appearance.theme.colors.surface)
        card.layer.cornerRadius = CGFloat(appearance.theme.radius.panel)
        card.layer.shadowOpacity = 0.15
        card.layer.shadowRadius = 12
        card.layer.shadowOffset = CGSize(width: 0, height: 4)
        card.translatesAutoresizingMaskIntoConstraints = false
        addSubview(card)
        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            card.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            card.topAnchor.constraint(equalTo: topAnchor),
            card.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
        ])

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -8),
        ])
        stack.addArrangedSubview(contentContainer)

        footer.axis = .horizontal
        footer.spacing = 12
        footer.isLayoutMarginsRelativeArrangement = true
        footer.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        stack.addArrangedSubview(footer)

        isHidden = true
    }

    private func observe() {
        cancellable = store.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.rebuild() }
        }
    }

    private func rebuild() {
        let openId = store.openDropdownFacetId
        isHidden = openId == nil
        guard let facetId = openId else {
            currentFacetId = nil
            return
        }
        guard facetId != currentFacetId || contentContainer.subviews.isEmpty else { return }
        currentFacetId = facetId

        contentContainer.subviews.forEach { $0.removeFromSuperview() }
        let body = FacetBodyView.make(store: store, facetId: facetId, appearance: appearance)
        body.translatesAutoresizingMaskIntoConstraints = false
        contentContainer.addSubview(body)
        NSLayoutConstraint.activate([
            body.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            body.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
            body.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            body.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor),
        ])

        footer.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let clearButton = UIButton(type: .system)
        clearButton.setTitle(appearance.strings.clear, for: .normal)
        clearButton.addAction(UIAction { [weak self] _ in
            self?.store.clearFacet(facetId: facetId)
            self?.reloadBody()
        }, for: .touchUpInside)

        let applyButton = UIButton(type: .system)
        applyButton.setTitle(appearance.strings.apply, for: .normal)
        applyButton.backgroundColor = UIColor(quickFilter: appearance.theme.colors.cta)
        applyButton.setTitleColor(UIColor(quickFilter: appearance.theme.colors.ctaText), for: .normal)
        applyButton.layer.cornerRadius = CGFloat(appearance.theme.radius.button)
        applyButton.addAction(UIAction { [weak self] _ in
            self?.store.commitFacet(facetId)
            self?.store.closeDropdown()
        }, for: .touchUpInside)

        footer.addArrangedSubview(clearButton)
        footer.addArrangedSubview(applyButton)
    }

    private func reloadBody() {
        (contentContainer.subviews.first as? CheckboxListView)?.reload()
        (contentContainer.subviews.first as? RangeView)?.reload()
    }
}
