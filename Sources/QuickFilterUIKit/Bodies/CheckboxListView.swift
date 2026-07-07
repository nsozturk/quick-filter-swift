import UIKit
import QuickFilterCore

/// UIKit port of `CheckboxListBody` / `RadioListBody`: a search field (if
/// `facet.searchable`), a "Select all" / "Clear all" toggle (if `facet.selectAll`
/// and `facet.kind == .multi`), and a list of option rows. Works for `single`
/// (radio-like, exclusive) and `multi` (checkbox, additive) facets alike — the
/// exclusivity is entirely handled by `FilterStore.toggleOption`.
public final class CheckboxListView: UIView {
    private let store: FilterStore
    private let facetId: String
    private let appearance: QuickFilterAppearance

    private let searchField = UITextField()
    private let selectAllButton = UIButton(type: .system)
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var searchQuery = ""
    private var options: [FacetOption] = []

    public var onChange: (() -> Void)?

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

    private var facet: Facet? { store.facet(facetId) }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])

        if facet?.searchable == true {
            searchField.borderStyle = .roundedRect
            searchField.placeholder = appearance.strings.searchPlaceholder(facet?.label ?? "")
            searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
            stack.addArrangedSubview(searchField)
        }

        if facet?.selectAll == true, facet?.kind == .multi {
            selectAllButton.contentHorizontalAlignment = .leading
            selectAllButton.addTarget(self, action: #selector(toggleSelectAll), for: .touchUpInside)
            stack.addArrangedSubview(selectAllButton)
        }

        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "option")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 44
        tableView.isScrollEnabled = false
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(tableView)
        updateTableHeightConstraint()
    }

    private var tableHeightConstraint: NSLayoutConstraint?

    private func updateTableHeightConstraint() {
        tableHeightConstraint?.isActive = false
        let height = CGFloat(options.count) * tableView.rowHeight
        let constraint = tableView.heightAnchor.constraint(equalToConstant: height)
        constraint.isActive = true
        tableHeightConstraint = constraint
    }

    @objc private func searchChanged() {
        searchQuery = searchField.text ?? ""
        reload()
    }

    @objc private func toggleSelectAll() {
        guard let facet else { return }
        let total = facet.options?.count ?? 0
        let selected = store.optionValue(for: facetId).count
        if total > 0 && selected >= total {
            store.clearFacet(facetId: facetId)
        } else {
            store.selectAll(facetId: facetId)
        }
        onChange?()
        reloadSelectionOnly()
    }

    public func reload() {
        options = store.visibleOptions(facetId: facetId, searchQuery: searchQuery)
        updateTableHeightConstraint()
        tableView.reloadData()
        reloadSelectionOnly()
    }

    private func reloadSelectionOnly() {
        guard let facet else { return }
        let total = facet.options?.count ?? 0
        let selected = store.optionValue(for: facetId).count
        let allSelected = total > 0 && selected >= total
        selectAllButton.setTitle(allSelected ? appearance.strings.clearAll : appearance.strings.selectAll, for: .normal)
    }
}

extension CheckboxListView: UITableViewDataSource, UITableViewDelegate {
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { options.count }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "option", for: indexPath)
        let option = options[indexPath.row]
        var config = UIListContentConfiguration.cell()
        config.text = option.count.map { "\(option.label) (\($0))" } ?? option.label
        cell.contentConfiguration = config
        let selected = store.isOptionSelected(facetId, option.id)
        cell.accessoryType = selected ? .checkmark : .none
        cell.selectionStyle = .none
        return cell
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let option = options[indexPath.row]
        store.toggleOption(facetId: facetId, optionId: option.id)
        tableView.deselectRow(at: indexPath, animated: false)
        onChange?()
        reload()
    }
}
