import Foundation

/// 1:1 port of the reference reducer's semantics (`react-native-quick-filter`,
/// `src/core/reducer.ts`) — see that file for the authoritative spec this mirrors.
public enum FilterReducer {

    // --- immutable Selection helpers ---------------------------------------

    /// Committed setter: DELETES the key for an empty value (clean payload).
    static func commitOption(_ sel: Selection, _ facetId: String, _ value: [String]) -> Selection {
        var next = sel
        if value.isEmpty {
            next.options.removeValue(forKey: facetId)
        } else {
            next.options[facetId] = value
        }
        return next
    }

    static func commitRange(_ sel: Selection, _ facetId: String, _ range: RangeValue) -> Selection {
        var next = sel
        if range.isEmpty {
            next.ranges.removeValue(forKey: facetId)
        } else {
            next.ranges[facetId] = range
        }
        return next
    }

    /// Draft setter: KEEPS the empty value (key presence = "open/being edited").
    static func draftOption(_ sel: Selection, _ facetId: String, _ value: [String]) -> Selection {
        var next = sel
        next.options[facetId] = value
        return next
    }

    static func draftRange(_ sel: Selection, _ facetId: String, _ range: RangeValue) -> Selection {
        var next = sel
        next.ranges[facetId] = range
        return next
    }

    static func withoutFacet(_ sel: Selection, _ facetId: String) -> Selection {
        var next = sel
        next.options.removeValue(forKey: facetId)
        next.ranges.removeValue(forKey: facetId)
        return next
    }

    /// committed -> drafts: copies a facet's current value into the draft.
    static func seedDraft(_ state: FilterState, _ facetId: String) -> Selection {
        let withOption = draftOption(state.drafts, facetId, state.committed.options[facetId] ?? [])
        return draftRange(withOption, facetId, state.committed.ranges[facetId] ?? RangeValue())
    }

    /// draft -> committed: applies a single facet and removes it from drafts.
    static func commitFacetState(_ state: FilterState, _ facetId: String) -> FilterState {
        var committed = state.committed
        if state.drafts.options[facetId] != nil {
            committed = commitOption(committed, facetId, state.drafts.options[facetId] ?? [])
        }
        if state.drafts.ranges[facetId] != nil {
            committed = commitRange(committed, facetId, state.drafts.ranges[facetId] ?? RangeValue())
        }
        var next = state
        next.committed = committed
        next.drafts = withoutFacet(state.drafts, facetId)
        return next
    }

    static func draftFacetIds(_ drafts: Selection) -> [String] {
        var seen = Set<String>()
        var ordered: [String] = []
        for key in drafts.options.keys where !seen.contains(key) {
            seen.insert(key)
            ordered.append(key)
        }
        for key in drafts.ranges.keys where !seen.contains(key) {
            seen.insert(key)
            ordered.append(key)
        }
        return ordered
    }

    // --- reducer -------------------------------------------------------------

    public static func reduce(_ state: FilterState, _ action: FilterAction) -> FilterState {
        switch action {
        case let .openDropdown(facetId):
            var next = state
            next.drafts = seedDraft(state, facetId)
            next.ui.openDropdownFacetId = facetId
            return next

        case .closeDropdown:
            var next = state
            if let openId = state.ui.openDropdownFacetId {
                next.drafts = withoutFacet(state.drafts, openId)
            }
            next.ui.openDropdownFacetId = nil
            return next

        case let .openPanel(side, activeGroupId):
            let resolvedGroupId = activeGroupId ?? state.ui.panel.activeGroupId
            var next = state
            if let resolvedGroupId {
                next.drafts = seedDraft(state, resolvedGroupId)
            }
            next.ui.panel = PanelUIState(
                open: true,
                side: side ?? state.ui.panel.side,
                activeGroupId: resolvedGroupId
            )
            return next

        case .closePanel:
            // Cancel: open drafts are discarded. (The apply flow calls commitAll first.)
            var next = state
            next.drafts = .empty
            next.ui.panel.open = false
            return next

        case let .setPanelGroup(facetId):
            var next = state
            if let facetId {
                next.drafts = seedDraft(state, facetId)
            }
            next.ui.panel.activeGroupId = facetId
            return next

        case let .seedDraft(facetId):
            var next = state
            next.drafts = seedDraft(state, facetId)
            return next

        case let .seedDrafts(facetIds):
            var next = state
            for facetId in facetIds {
                next.drafts = seedDraft(next, facetId)
            }
            return next

        case let .draftToggleOption(facetId, optionId, multi):
            let current = state.drafts.options[facetId] ?? []
            let next: [String]
            if multi {
                next = toggleInArray(current, optionId)
            } else {
                next = current.contains(optionId) ? [] : [optionId]
            }
            var nextState = state
            nextState.drafts = draftOption(state.drafts, facetId, next)
            return nextState

        case let .draftSetOptions(facetId, optionIds):
            var next = state
            next.drafts = draftOption(state.drafts, facetId, optionIds)
            return next

        case let .draftSetRange(facetId, range):
            var next = state
            next.drafts = draftRange(state.drafts, facetId, range)
            return next

        case let .draftClearFacet(facetId):
            var next = state
            let withoutOptions = draftOption(state.drafts, facetId, [])
            next.drafts = draftRange(withoutOptions, facetId, RangeValue())
            return next

        case let .commitFacet(facetId):
            return commitFacetState(state, facetId)

        case .commitAll:
            var next = state
            for facetId in draftFacetIds(state.drafts) {
                next = commitFacetState(next, facetId)
            }
            return next

        case .discardDrafts:
            var next = state
            next.drafts = .empty
            return next

        case let .instantToggleOption(facetId, optionId, multi):
            let current = state.committed.options[facetId] ?? []
            let next: [String]
            if multi {
                next = toggleInArray(current, optionId)
            } else {
                next = current.contains(optionId) ? [] : [optionId]
            }
            var nextState = state
            nextState.committed = commitOption(state.committed, facetId, next)
            return nextState

        case let .instantSetOptions(facetId, optionIds):
            var next = state
            next.committed = commitOption(state.committed, facetId, optionIds)
            return next

        case let .instantSetRange(facetId, range):
            var next = state
            next.committed = commitRange(state.committed, facetId, range)
            return next

        case let .removeFacet(facetId):
            var next = state
            next.committed = withoutFacet(state.committed, facetId)
            next.drafts = withoutFacet(state.drafts, facetId)
            return next

        case .clearAll:
            var next = state
            next.committed = .empty
            next.drafts = .empty
            return next

        case let .syncCommitted(selection):
            var next = state
            next.committed = selection
            return next
        }
    }
}

/// Toggle presence of `value` in `array` (add if absent, remove if present) — order-preserving.
func toggleInArray(_ array: [String], _ value: String) -> [String] {
    if let idx = array.firstIndex(of: value) {
        var next = array
        next.remove(at: idx)
        return next
    }
    return array + [value]
}
