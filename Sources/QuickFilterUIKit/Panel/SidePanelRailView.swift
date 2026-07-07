import UIKit
import QuickFilterCore

/// UIKit port of `<SidePanelRail>`: the Amazon-style left navigation column in
/// the `masterDetail` variant — a narrow list of facet groups, each a 2-line
/// shrinkable label + an active indicator bar + a selection-count dot.
public final class SidePanelRailView: UIView {
    public static let width: CGFloat = 96

    private let store: FilterStore
    private let groupIds: [String]
    private let appearance: QuickFilterAppearance
    private let tableView = UITableView(frame: .zero, style: .plain)
    public var onSelect: ((String) -> Void)?

    public init(store: FilterStore, groupIds: [String], appearance: QuickFilterAppearance = .default) {
        self.store = store
        self.groupIds = groupIds
        self.appearance = appearance
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: Self.width).isActive = true
        backgroundColor = UIColor(quickFilter: appearance.theme.colors.surfaceAlt)
        setup()
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func setup() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "group")
        tableView.rowHeight = 56
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: trailingAnchor),
            tableView.topAnchor.constraint(equalTo: topAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    public func reload() { tableView.reloadData() }
}

extension SidePanelRailView: UITableViewDataSource, UITableViewDelegate {
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { groupIds.count }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "group", for: indexPath)
        let facetId = groupIds[indexPath.row]
        let facet = store.facet(facetId)
        let active = facetId == store.activePanelGroupId

        cell.backgroundColor = .clear
        cell.selectionStyle = .none

        let label = UILabel()
        label.text = facet?.label ?? facetId
        label.numberOfLines = 2
        label.font = .systemFont(ofSize: 13, weight: active ? .bold : .medium)
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.75
        label.textColor = active
            ? UIColor(quickFilter: appearance.theme.colors.accent)
            : UIColor(quickFilter: appearance.theme.colors.text)

        let bar = UIView()
        bar.backgroundColor = active ? UIColor(quickFilter: appearance.theme.colors.accent) : .clear
        bar.translatesAutoresizingMaskIntoConstraints = false

        let count = facet.map { store.facetCount($0.id) } ?? 0
        let dot = UILabel()
        dot.text = count > 0 ? "\(count)" : nil
        dot.font = .systemFont(ofSize: 10, weight: .bold)
        dot.textColor = UIColor(quickFilter: appearance.theme.colors.badgeText)
        dot.backgroundColor = UIColor(quickFilter: appearance.theme.colors.badgeBg)
        dot.textAlignment = .center
        dot.layer.cornerRadius = 7
        dot.layer.masksToBounds = true
        dot.translatesAutoresizingMaskIntoConstraints = false

        let hstack = UIStackView(arrangedSubviews: [label, dot])
        hstack.axis = .horizontal
        hstack.spacing = 4
        hstack.alignment = .center
        dot.widthAnchor.constraint(equalToConstant: 14).isActive = true
        dot.heightAnchor.constraint(equalToConstant: 14).isActive = true

        let row = UIStackView(arrangedSubviews: [bar, hstack])
        row.axis = .horizontal
        row.spacing = 6
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        cell.contentView.addSubview(row)
        bar.widthAnchor.constraint(equalToConstant: 3).isActive = true
        bar.heightAnchor.constraint(equalToConstant: 28).isActive = true
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 4),
            row.trailingAnchor.constraint(lessThanOrEqualTo: cell.contentView.trailingAnchor, constant: -4),
            row.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor),
        ])
        return cell
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let facetId = groupIds[indexPath.row]
        onSelect?(facetId)
        tableView.deselectRow(at: indexPath, animated: false)
    }
}
