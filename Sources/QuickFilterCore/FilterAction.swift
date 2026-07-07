import Foundation

/// Reducer actions. Two apply paths:
/// - draft* + commit*  -> deferred (dropdown / side panel / sheet)
/// - instant*           -> toggle/segment chip (committed immediately)
public enum FilterAction: Sendable {
    // --- UI: dropdown ---
    case openDropdown(facetId: String)
    case closeDropdown
    // --- UI: side panel ---
    case openPanel(side: PanelSide?, activeGroupId: String?)
    case closePanel
    case setPanelGroup(facetId: String?)
    // --- draft (deferred) ---
    case seedDraft(facetId: String)
    case seedDrafts(facetIds: [String])
    case draftToggleOption(facetId: String, optionId: String, multi: Bool)
    case draftSetOptions(facetId: String, optionIds: [String])
    case draftSetRange(facetId: String, range: RangeValue)
    case draftClearFacet(facetId: String)
    case commitFacet(facetId: String)
    case commitAll
    case discardDrafts
    // --- instant ---
    case instantToggleOption(facetId: String, optionId: String, multi: Bool)
    case instantSetOptions(facetId: String, optionIds: [String])
    case instantSetRange(facetId: String, range: RangeValue)
    // --- global ---
    case removeFacet(facetId: String)
    case clearAll
    /// controlled mode: sync committed with an external value.
    case syncCommitted(selection: Selection)
}
