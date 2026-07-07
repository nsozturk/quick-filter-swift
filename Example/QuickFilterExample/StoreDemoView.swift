import SwiftUI
import QuickFilterCore
import QuickFilterSwiftUI

struct StoreDemoView: View {
    @StateObject private var store: FilterStore

    init() {
        _store = StateObject(wrappedValue: FilterStore(
            facets: DemoData.facets,
            chips: DemoData.chips,
            defaultPanelSide: .left,
            resolveResultCount: { selection in
                try? await Task.sleep(nanoseconds: 200_000_000)
                return DemoData.fakeResultCount(selection)
            }
        ))
    }

    var body: some View {
        QuickFilterThemeProvider {
            NavigationStack {
                VStack(spacing: 0) {
                    QuickFilterBar(store: store)
                    Divider()
                    ZStack(alignment: .top) {
                        ProductGrid(count: DemoData.fakeResultCount(store.selection))
                        FilterDropdown(store: store)
                    }
                }
                .navigationTitle("Store")
                .overlay(
                    FilterSidePanel(store: store, variant: .masterDetail, side: .left, animated: false, groupIds: DemoData.panelGroups)
                )
            }
        }
    }
}

struct ProductGrid: View {
    let count: Int
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            Text("\(count.formatted()) products found")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.top, 10)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(0..<min(12, max(count, 1)), id: \.self) { index in
                    VStack(alignment: .leading, spacing: 8) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.systemGray6))
                            .frame(height: 110)
                        Text("Product #\(index + 1)")
                            .font(.system(size: 14, weight: .semibold))
                        Text("$\(199 + index * 60)")
                            .font(.system(size: 15, weight: .heavy))
                            .foregroundColor(.blue)
                    }
                    .padding(10)
                    .background(Color(.systemBackground))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.systemGray5)))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(.horizontal, 8)
        }
        .background(Color(.systemGray6).opacity(0.4))
    }
}
