import SwiftUI
import QuickFilterCore
import QuickFilterSwiftUI

struct ElectronicsDemoView: View {
    @StateObject private var store: FilterStore

    init() {
        _store = StateObject(wrappedValue: FilterStore(
            facets: DemoData.facets,
            chips: DemoData.chips,
            resolveResultCount: { selection in
                try? await Task.sleep(nanoseconds: 200_000_000)
                return DemoData.fakeResultCount(selection)
            }
        ))
    }

    var body: some View {
        QuickFilterThemeProvider(theme: QuickFilterDefaultTheme.dark) {
            NavigationStack {
                VStack(spacing: 0) {
                    QuickFilterBar(store: store)
                    Divider()
                    ZStack(alignment: .top) {
                        ProductGrid(count: DemoData.fakeResultCount(store.selection))
                        FilterDropdown(store: store)
                    }
                }
                .navigationTitle("Electronics")
                .background(Color.black)
                .overlay(
                    FilterSheet(store: store, groupIds: DemoData.panelGroups, presentation: .sheet, sectionMaxHeight: 280)
                )
            }
        }
        .preferredColorScheme(.dark)
    }
}
