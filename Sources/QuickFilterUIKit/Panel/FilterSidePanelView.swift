import UIKit
import Combine
import QuickFilterCore

/// UIKit port of `<FilterSidePanel>`. Mount ONE of `FilterSidePanelView` /
/// `FilterSheetViewController` per screen, as a full-screen overlay sibling of
/// your content (add as a subview pinned to the screen's edges) — it manages
/// its own visibility by observing `store.panelOpen`.
public final class FilterSidePanelView: UIView {
    private let store: FilterStore
    private let variant: FilterPanelVariant
    private let groupIds: [String]
    private let appearance: QuickFilterAppearance
    private var cancellable: AnyCancellable?

    private let backdrop = UIView()
    private let panel = UIView()
    private var panelWidthConstraint: NSLayoutConstraint!
    private var panelLeadingConstraint: NSLayoutConstraint?
    private var panelTrailingConstraint: NSLayoutConstraint?

    private let header = UIView()
    private let titleLabel = UILabel()
    private let closeButton = UIButton(type: .system)
    private let clearButton = UIButton(type: .system)

    private let bodyContainer = UIView()
    private var rail: SidePanelRailView?
    private let detailContainer = UIView()
    private let backButton = UIButton(type: .system)

    private let footerButton = UIButton(type: .system)

    private var isShown = false

    public init(
        store: FilterStore,
        variant: FilterPanelVariant = .drilldown,
        groupIds: [String],
        appearance: QuickFilterAppearance = .default
    ) {
        self.store = store
        self.variant = variant
        self.groupIds = groupIds
        self.appearance = appearance
        super.init(frame: .zero)
        isHidden = true
        setup()
        observe()
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false

        backdrop.backgroundColor = UIColor(quickFilter: appearance.theme.colors.backdrop)
        backdrop.translatesAutoresizingMaskIntoConstraints = false
        backdrop.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleBackdropTap)))
        addSubview(backdrop)
        NSLayoutConstraint.activate([
            backdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            backdrop.topAnchor.constraint(equalTo: topAnchor),
            backdrop.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])

        panel.backgroundColor = UIColor(quickFilter: appearance.theme.colors.surface)
        panel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(panel)
        panelWidthConstraint = panel.widthAnchor.constraint(equalToConstant: variant == .masterDetail ? 420 : 320)
        NSLayoutConstraint.activate([
            panel.topAnchor.constraint(equalTo: topAnchor),
            panel.bottomAnchor.constraint(equalTo: bottomAnchor),
            panelWidthConstraint,
        ])
        pinPanel(side: store.panelSide)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        panel.addGestureRecognizer(pan)

        buildHeader()
        buildBody()
        buildFooter()

        let vstack = UIStackView(arrangedSubviews: [header, bodyContainer, footerButton])
        vstack.axis = .vertical
        vstack.spacing = 0
        vstack.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(vstack)
        NSLayoutConstraint.activate([
            vstack.leadingAnchor.constraint(equalTo: panel.leadingAnchor),
            vstack.trailingAnchor.constraint(equalTo: panel.trailingAnchor),
            vstack.topAnchor.constraint(equalTo: panel.safeAreaLayoutGuide.topAnchor),
            vstack.bottomAnchor.constraint(equalTo: panel.safeAreaLayoutGuide.bottomAnchor),
        ])
    }

    private func pinPanel(side: PanelSide) {
        panelLeadingConstraint?.isActive = false
        panelTrailingConstraint?.isActive = false
        switch side {
        case .left:
            panelLeadingConstraint = panel.leadingAnchor.constraint(equalTo: leadingAnchor)
            panelLeadingConstraint?.isActive = true
        case .right:
            panelTrailingConstraint = panel.trailingAnchor.constraint(equalTo: trailingAnchor)
            panelTrailingConstraint?.isActive = true
        }
    }

    private func buildHeader() {
        titleLabel.text = appearance.strings.filter
        titleLabel.font = .systemFont(ofSize: 17, weight: .bold)

        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.addAction(UIAction { [weak self] _ in self?.store.closePanel() }, for: .touchUpInside)

        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.addAction(UIAction { [weak self] _ in self?.store.setPanelGroup(nil) }, for: .touchUpInside)
        backButton.isHidden = true

        clearButton.setTitle(appearance.strings.clear, for: .normal)
        clearButton.addAction(UIAction { [weak self] _ in self?.store.clearAll() }, for: .touchUpInside)

        let row = UIStackView(arrangedSubviews: [backButton, closeButton, titleLabel, UIView(), clearButton])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 8
        row.isLayoutMarginsRelativeArrangement = true
        row.layoutMargins = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        row.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            row.topAnchor.constraint(equalTo: header.topAnchor),
            row.bottomAnchor.constraint(equalTo: header.bottomAnchor),
        ])
    }

    private func buildBody() {
        bodyContainer.translatesAutoresizingMaskIntoConstraints = false
        if variant == .masterDetail {
            let rail = SidePanelRailView(store: store, groupIds: groupIds, appearance: appearance)
            rail.onSelect = { [weak self] facetId in self?.store.setPanelGroup(facetId) }
            self.rail = rail

            detailContainer.translatesAutoresizingMaskIntoConstraints = false
            let hstack = UIStackView(arrangedSubviews: [rail, detailContainer])
            hstack.axis = .horizontal
            hstack.alignment = .fill
            hstack.translatesAutoresizingMaskIntoConstraints = false
            bodyContainer.addSubview(hstack)
            NSLayoutConstraint.activate([
                hstack.leadingAnchor.constraint(equalTo: bodyContainer.leadingAnchor),
                hstack.trailingAnchor.constraint(equalTo: bodyContainer.trailingAnchor),
                hstack.topAnchor.constraint(equalTo: bodyContainer.topAnchor),
                hstack.bottomAnchor.constraint(equalTo: bodyContainer.bottomAnchor),
            ])
        } else {
            detailContainer.translatesAutoresizingMaskIntoConstraints = false
            bodyContainer.addSubview(detailContainer)
            NSLayoutConstraint.activate([
                detailContainer.leadingAnchor.constraint(equalTo: bodyContainer.leadingAnchor),
                detailContainer.trailingAnchor.constraint(equalTo: bodyContainer.trailingAnchor),
                detailContainer.topAnchor.constraint(equalTo: bodyContainer.topAnchor),
                detailContainer.bottomAnchor.constraint(equalTo: bodyContainer.bottomAnchor),
            ])
        }
    }

    private func buildFooter() {
        footerButton.backgroundColor = UIColor(quickFilter: appearance.theme.colors.cta)
        footerButton.setTitleColor(UIColor(quickFilter: appearance.theme.colors.ctaText), for: .normal)
        footerButton.layer.cornerRadius = CGFloat(appearance.theme.radius.button)
        footerButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        footerButton.addAction(UIAction { [weak self] _ in
            self?.store.commitAll()
            self?.store.closePanel()
        }, for: .touchUpInside)
    }

    private func observe() {
        cancellable = store.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.refresh() }
        }
        refresh()
    }

    private func refresh() {
        let shouldShow = store.panelOpen
        if shouldShow != isShown {
            isShown = shouldShow
            isHidden = false
            pinPanel(side: store.panelSide)
            layoutIfNeeded()
            if shouldShow {
                panel.transform = offscreenTransform()
                UIView.animate(withDuration: 0.28, delay: 0, options: .curveEaseOut, animations: {
                    self.panel.transform = .identity
                    self.backdrop.alpha = 1
                }, completion: nil)
            } else {
                UIView.animate(withDuration: 0.22, animations: {
                    self.panel.transform = self.offscreenTransform()
                    self.backdrop.alpha = 0
                }, completion: { _ in self.isHidden = true })
            }
        }

        let activeGroup = store.activePanelGroupId ?? groupIds.first
        if variant == .drilldown {
            backButton.isHidden = activeGroup == nil
            titleLabel.isHidden = activeGroup != nil
        }
        rail?.reload()

        detailContainer.subviews.forEach { $0.removeFromSuperview() }
        if let activeGroup {
            let body = FacetBodyView.make(store: store, facetId: activeGroup, appearance: appearance)
            body.translatesAutoresizingMaskIntoConstraints = false
            detailContainer.addSubview(body)
            NSLayoutConstraint.activate([
                body.leadingAnchor.constraint(equalTo: detailContainer.leadingAnchor),
                body.trailingAnchor.constraint(equalTo: detailContainer.trailingAnchor),
                body.topAnchor.constraint(equalTo: detailContainer.topAnchor),
            ])
        }

        let count = store.resultCount
        footerButton.setTitle(appearance.strings.resultCount(count.count ?? 0), for: .normal)
    }

    private func offscreenTransform() -> CGAffineTransform {
        let width = panelWidthConstraint.constant
        return CGAffineTransform(translationX: store.panelSide == .left ? -width : width, y: 0)
    }

    @objc private func handleBackdropTap() {
        store.closePanel()
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: self).x
        let isLeft = store.panelSide == .left
        let closingTranslation = isLeft ? min(0, translation) : max(0, translation)

        switch gesture.state {
        case .changed:
            panel.transform = CGAffineTransform(translationX: closingTranslation, y: 0)
        case .ended, .cancelled:
            let width = panelWidthConstraint.constant
            let shouldClose = abs(closingTranslation) > width * 0.4 || abs(gesture.velocity(in: self).x) > 800
            if shouldClose {
                store.closePanel()
            } else {
                UIView.animate(withDuration: 0.2) { self.panel.transform = .identity }
            }
        default:
            break
        }
    }
}
