import UIKit
import QuickFilterCore

/// Router mirroring `<FacetBody>`: renders a `CheckboxListView` for
/// `single | multi | toggle` facets, or a `RangeView` for `range` facets.
public enum FacetBodyView {
    @MainActor
    public static func make(store: FilterStore, facetId: String, appearance: QuickFilterAppearance = .default) -> UIView {
        guard let facet = store.facet(facetId) else { return UIView() }
        switch facet.kind {
        case .range:
            return RangeView(store: store, facetId: facetId, appearance: appearance)
        case .single, .multi, .toggle:
            return CheckboxListView(store: store, facetId: facetId, appearance: appearance)
        }
    }
}
