import SwiftUI
import QuickFilterCore

/// SwiftUI port of `CheckboxListBody` / `RadioListBody`: search field (if
/// searchable), a select-all/clear-all toggle (if `selectAll` on a `multi`
/// facet), and the option rows. Works for `single` (exclusive) and `multi`
/// (additive) — exclusivity is handled entirely by `FilterStore.toggleOption`.
public struct CheckboxListBody: View {
    @ObservedObject var store: FilterStore
    let facetId: String
    @State private var searchQuery = ""

    @Environment(\.quickFilterTheme) private var theme
    @Environment(\.quickFilterStrings) private var strings

    public init(store: FilterStore, facetId: String) {
        self.store = store
        self.facetId = facetId
    }

    public var body: some View {
        let facet = store.facet(facetId)
        VStack(alignment: .leading, spacing: 10) {
            if facet?.searchable == true {
                TextField(strings.searchPlaceholder(facet?.label ?? ""), text: $searchQuery)
                    .textFieldStyle(.roundedBorder)
            }

            if facet?.selectAll == true, facet?.kind == .multi {
                let total = facet?.options?.count ?? 0
                let selected = store.optionValue(for: facetId).count
                let allSelected = total > 0 && selected >= total
                Button(allSelected ? strings.clearAll : strings.selectAll) {
                    if allSelected {
                        store.clearFacet(facetId: facetId)
                    } else {
                        store.selectAll(facetId: facetId)
                    }
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(quickFilter: theme.colors.accent))
            }

            let columns = facet?.columns ?? 1
            if columns == 2 {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 12) {
                    optionRows
                }
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    optionRows
                }
            }
        }
    }

    @ViewBuilder
    private var optionRows: some View {
        ForEach(store.visibleOptions(facetId: facetId, searchQuery: searchQuery)) { option in
            let selected = store.isOptionSelected(facetId, option.id)
            Button {
                store.toggleOption(facetId: facetId, optionId: option.id)
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: selected ? "checkmark.square.fill" : "square")
                        .foregroundColor(selected ? Color(quickFilter: theme.colors.accent) : Color(quickFilter: theme.colors.border))
                    Text(option.count.map { "\(option.label) (\($0))" } ?? option.label)
                        .font(.system(size: 15))
                        .foregroundColor(Color(quickFilter: theme.colors.text))
                        .lineLimit(2)
                        .minimumScaleFactor(0.9)
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)
        }
    }
}
