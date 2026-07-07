import UIKit
import Combine
import QuickFilterCore

/// UIKit port of `<FilterSheet>`: every facet as a section, presented as a
/// native bottom sheet via `UISheetPresentationController` (MediaMarkt-style).
/// Sections longer than `sectionMaxHeight` scroll independently.
public final class FilterSheetViewController: UIViewController {
    private let store: FilterStore
    private let groupIds: [String]
    private let appearance: QuickFilterAppearance
    private let sectionMaxHeight: CGFloat
    private var cancellable: AnyCancellable?

    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let footerButton = UIButton(type: .system)

    public init(
        store: FilterStore,
        groupIds: [String],
        appearance: QuickFilterAppearance = .default,
        sectionMaxHeight: CGFloat = 280
    ) {
        self.store = store
        self.groupIds = groupIds
        self.appearance = appearance
        self.sectionMaxHeight = sectionMaxHeight
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .pageSheet
        presentationController?.delegate = self
        if let sheet = sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = CGFloat(appearance.theme.radius.panel)
        }
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(quickFilter: appearance.theme.colors.surface)

        let header = makeHeader()
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        footerButton.backgroundColor = UIColor(quickFilter: appearance.theme.colors.cta)
        footerButton.setTitleColor(UIColor(quickFilter: appearance.theme.colors.ctaText), for: .normal)
        footerButton.layer.cornerRadius = CGFloat(appearance.theme.radius.button)
        footerButton.translatesAutoresizingMaskIntoConstraints = false
        footerButton.addAction(UIAction { [weak self] _ in
            self?.store.commitAll()
            self?.store.closePanel()
            self?.dismiss(animated: true)
        }, for: .touchUpInside)
        view.addSubview(footerButton)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            header.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            scrollView.topAnchor.constraint(equalTo: header.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: footerButton.topAnchor, constant: -12),

            footerButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            footerButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            footerButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            footerButton.heightAnchor.constraint(equalToConstant: 48),
        ])

        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stack.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
        ])

        store.dispatch(.seedDrafts(facetIds: groupIds))
        buildSections()

        cancellable = store.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.refreshFooter() }
        }
        refreshFooter()
    }

    private func makeHeader() -> UIView {
        let title = UILabel()
        title.text = appearance.strings.filter
        title.font = .systemFont(ofSize: 17, weight: .bold)

        let clear = UIButton(type: .system)
        clear.setTitle(appearance.strings.clear, for: .normal)
        clear.addAction(UIAction { [weak self] _ in self?.store.clearAll() }, for: .touchUpInside)

        let row = UIStackView(arrangedSubviews: [title, UIView(), clear])
        row.axis = .horizontal
        row.alignment = .center
        row.isLayoutMarginsRelativeArrangement = true
        row.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        return row
    }

    private func buildSections() {
        for facetId in groupIds {
            guard let facet = store.facet(facetId) else { continue }

            let sectionTitle = UILabel()
            sectionTitle.text = facet.label
            sectionTitle.font = .systemFont(ofSize: 15, weight: .bold)

            let body = FacetBodyView.make(store: store, facetId: facetId, appearance: appearance)
            let sectionScroll = UIScrollView()
            sectionScroll.translatesAutoresizingMaskIntoConstraints = false
            body.translatesAutoresizingMaskIntoConstraints = false
            sectionScroll.addSubview(body)
            NSLayoutConstraint.activate([
                body.leadingAnchor.constraint(equalTo: sectionScroll.leadingAnchor),
                body.trailingAnchor.constraint(equalTo: sectionScroll.trailingAnchor),
                body.topAnchor.constraint(equalTo: sectionScroll.topAnchor),
                body.bottomAnchor.constraint(equalTo: sectionScroll.bottomAnchor),
                body.widthAnchor.constraint(equalTo: sectionScroll.widthAnchor),
                sectionScroll.heightAnchor.constraint(lessThanOrEqualToConstant: sectionMaxHeight),
            ])

            let section = UIStackView(arrangedSubviews: [sectionTitle, sectionScroll])
            section.axis = .vertical
            section.spacing = 6
            section.isLayoutMarginsRelativeArrangement = true
            section.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
            stack.addArrangedSubview(section)

            let divider = UIView()
            divider.backgroundColor = UIColor(quickFilter: appearance.theme.colors.border)
            divider.translatesAutoresizingMaskIntoConstraints = false
            divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
            stack.addArrangedSubview(divider)
        }
    }

    private func refreshFooter() {
        footerButton.setTitle(appearance.strings.resultCount(store.resultCount.count ?? 0), for: .normal)
    }
}

extension FilterSheetViewController: UIAdaptivePresentationControllerDelegate {
    /// The user swiped the sheet away natively (not via our Apply button) —
    /// sync the store so `panelOpen` reflects reality (mirrors RN's onDismiss).
    public func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        store.closePanel()
    }
}

/// Lightweight coordinator: observes `store.panelOpen` and automatically
/// presents/dismisses a `FilterSheetViewController` from `host`. Instantiate
/// once per screen (e.g. in `viewDidLoad`) and keep a strong reference to it.
@MainActor
public final class FilterSheetPresenter {
    private weak var host: UIViewController?
    private let store: FilterStore
    private let groupIds: [String]
    private let appearance: QuickFilterAppearance
    private let sectionMaxHeight: CGFloat
    private var cancellable: AnyCancellable?
    private var isPresenting = false

    public init(
        host: UIViewController,
        store: FilterStore,
        groupIds: [String],
        appearance: QuickFilterAppearance = .default,
        sectionMaxHeight: CGFloat = 280
    ) {
        self.host = host
        self.store = store
        self.groupIds = groupIds
        self.appearance = appearance
        self.sectionMaxHeight = sectionMaxHeight
        cancellable = store.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.refresh() }
        }
    }

    private func refresh() {
        guard let host else { return }
        if store.panelOpen, !isPresenting {
            isPresenting = true
            let sheet = FilterSheetViewController(store: store, groupIds: groupIds, appearance: appearance, sectionMaxHeight: sectionMaxHeight)
            host.present(sheet, animated: true)
        } else if !store.panelOpen, isPresenting {
            isPresenting = false
            if host.presentedViewController is FilterSheetViewController {
                host.dismiss(animated: true)
            }
        }
    }
}
