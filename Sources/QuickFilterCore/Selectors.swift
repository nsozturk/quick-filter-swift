import Foundation

public enum FilterSelectors {
    public static func facetOptionValue(_ sel: Selection, _ facetId: String) -> [String] {
        sel.options[facetId] ?? []
    }

    public static func facetRangeValue(_ sel: Selection, _ facetId: String) -> RangeValue {
        sel.ranges[facetId] ?? RangeValue()
    }

    public static func isFacetActive(_ sel: Selection, _ facet: Facet) -> Bool {
        if facet.kind == .range {
            return !(sel.ranges[facet.id]?.isEmpty ?? true)
        }
        return (sel.options[facet.id]?.count ?? 0) > 0
    }

    /// How many selections are in this facet (chip (N) counter / master row badge).
    public static func facetCount(_ sel: Selection, _ facet: Facet) -> Int {
        if facet.kind == .range {
            return (sel.ranges[facet.id]?.isEmpty ?? true) ? 0 : 1
        }
        return sel.options[facet.id]?.count ?? 0
    }

    /// How many facets are active ("Filter" badge).
    public static func activeCount(_ sel: Selection, _ facets: [Facet]) -> Int {
        facets.filter { isFacetActive(sel, $0) }.count
    }

    /// Overlays open drafts on top of committed (live result count preview).
    public static func effectiveSelection(_ state: FilterState) -> Selection {
        var options = state.committed.options
        for (key, value) in state.drafts.options {
            options[key] = value
        }
        var ranges = state.committed.ranges
        for (key, value) in state.drafts.ranges {
            ranges[key] = value
        }
        return Selection(options: options, ranges: ranges)
    }

    /// facet.applyMode > provider default > by kind (toggle=instant, others=deferred).
    public static func resolveApplyMode(_ facet: Facet, fallback: ApplyMode? = nil) -> ApplyMode {
        if let mode = facet.applyMode { return mode }
        if let fallback { return fallback }
        return facet.kind == .toggle ? .instant : .deferred
    }
}
