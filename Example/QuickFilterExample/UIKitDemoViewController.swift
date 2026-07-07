import UIKit
import SwiftUI
import QuickFilterCore
import QuickFilterUIKit

/// A real UIKit screen built entirely from `QuickFilterUIKit` components:
/// chip bar + dropdown + a `drilldown` side panel (exercising the third
/// detailed-filter presentation, distinct from the two SwiftUI tabs).
final class UIKitDemoViewController: UIViewController {
    private let store = FilterStore(
        facets: DemoData.facets,
        chips: DemoData.chips,
        resolveResultCount: { selection in
            try? await Task.sleep(nanoseconds: 200_000_000)
            return DemoData.fakeResultCount(selection)
        }
    )

    private lazy var barView = QuickFilterBarView(store: store)
    private lazy var dropdownView = FilterDropdownView(store: store)
    private lazy var panelView = FilterSidePanelView(store: store, variant: .drilldown, groupIds: DemoData.panelGroups)
    private let countLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "UIKit Demo"

        countLabel.font = .systemFont(ofSize: 13)
        countLabel.textColor = .secondaryLabel

        barView.translatesAutoresizingMaskIntoConstraints = false
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        dropdownView.translatesAutoresizingMaskIntoConstraints = false
        panelView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(barView)
        view.addSubview(countLabel)
        view.addSubview(dropdownView)
        view.addSubview(panelView)

        NSLayoutConstraint.activate([
            barView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            barView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            barView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            barView.heightAnchor.constraint(equalToConstant: 52),

            countLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            countLabel.topAnchor.constraint(equalTo: barView.bottomAnchor, constant: 8),

            dropdownView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dropdownView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dropdownView.topAnchor.constraint(equalTo: barView.bottomAnchor),

            panelView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            panelView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            panelView.topAnchor.constraint(equalTo: view.topAnchor),
            panelView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        countLabel.text = "\(DemoData.fakeResultCount(store.selection)) products found"
    }
}

struct UIKitDemoRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        UINavigationController(rootViewController: UIKitDemoViewController())
    }
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
