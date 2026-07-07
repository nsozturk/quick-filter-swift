import SwiftUI
import QuickFilterCore

/// SwiftUI port of `<FilterDropdown>`: a card that drops down below the bar
/// for whichever facet's dropdown chip is open, with a Clear/Apply footer.
/// Mount once per screen, below your `QuickFilterBar`.
public struct FilterDropdown: View {
    @ObservedObject var store: FilterStore

    @Environment(\.quickFilterTheme) private var theme
    @Environment(\.quickFilterStrings) private var strings

    public init(store: FilterStore) {
        self.store = store
    }

    public var body: some View {
        if let facetId = store.openDropdownFacetId {
            VStack(spacing: 0) {
                FacetBody(store: store, facetId: facetId)
                    .padding(16)

                HStack {
                    Button(strings.clear) {
                        store.clearFacet(facetId: facetId)
                    }
                    Spacer()
                    Button(strings.apply) {
                        store.commitFacet(facetId)
                        store.closeDropdown()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color(quickFilter: theme.colors.cta))
                    .foregroundColor(Color(quickFilter: theme.colors.ctaText))
                    .clipShape(RoundedRectangle(cornerRadius: CGFloat(theme.radius.button)))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
            .background(Color(quickFilter: theme.colors.surface))
            .clipShape(RoundedRectangle(cornerRadius: CGFloat(theme.radius.panel)))
            .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
            .padding(.horizontal, 12)
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}
