import UIKit
import Combine
import QuickFilterCore

/// UIKit port of `<QuickFilterBar>`: a horizontally scrolling row of chips bound
/// to a `FilterStore`. Tapping a chip routes through `FilterStore.chipTapped`
/// (opens a dropdown/panel, or toggles instantly), matching the RN `useChip` hook.
public final class QuickFilterBarView: UIView {
    private let store: FilterStore
    private let appearance: QuickFilterAppearance
    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private var cancellable: AnyCancellable?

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
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),
            scrollView.heightAnchor.constraint(equalToConstant: 52),
        ])

        stack.axis = .horizontal
        stack.spacing = CGFloat(appearance.theme.spacing.chipGapX)
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -12),
            stack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -8),
            stack.heightAnchor.constraint(equalTo: scrollView.heightAnchor, constant: -16),
        ])
    }

    private func observe() {
        cancellable = store.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.rebuild() }
        }
    }

    private func rebuild() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for spec in store.chips {
            let chip = ChipButton()
            let state = store.chipState(for: spec)
            chip.configure(spec: spec, state: state, appearance: appearance)
            chip.onTap = { [weak store] in store?.chipTapped(spec) }
            chip.onRemove = { [weak store] in store?.chipRemoved(spec) }
            stack.addArrangedSubview(chip)
        }
    }
}
