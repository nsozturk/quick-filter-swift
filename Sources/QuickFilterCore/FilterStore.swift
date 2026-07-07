import Foundation
#if canImport(Combine)
import Combine
#endif

public struct ResultCountState: Equatable, Sendable {
    public enum Status: String, Sendable { case idle, loading, ready }
    public var count: Int?
    public var status: Status
    public init(count: Int? = nil, status: Status = .idle) {
        self.count = count
        self.status = status
    }
}

/// Provided by the consumer app: returns the number of matching results for a
/// selection. May suspend (network/DB lookup); the store debounces calls.
public typealias ResultCountResolver = @Sendable (Selection) async -> Int

/// Derived, read-only view of a chip's UI state (mirrors the RN `useChip` hook).
public struct ChipState {
    public let label: String
    public let kind: ChipKind
    public let active: Bool
    public let open: Bool
    public let count: Int
    public let badge: Int
    public let removable: Bool
}

/// The headless state machine: owns `FilterState`, applies `FilterAction`s via
/// `FilterReducer`, and derives every value the UI needs (mirrors the RN
/// `FilterProvider` + hooks). One store per screen.
@MainActor
public final class FilterStore: ObservableObject {
    @Published public private(set) var state: FilterState
    @Published public private(set) var resultCount = ResultCountState()

    public let facets: [Facet]
    public let chips: [ChipSpec]
    public var defaultApplyMode: ApplyMode?
    public var onSelectionChange: (@Sendable (Selection) -> Void)?
    public var resolveResultCount: ResultCountResolver?
    public var resultCountDebounceMs: Int

    private let isControlled: Bool
    private var debounceTask: Task<Void, Never>?

    public init(
        facets: [Facet],
        chips: [ChipSpec],
        selection: Selection? = nil,
        defaultSelection: Selection? = nil,
        defaultApplyMode: ApplyMode? = nil,
        resultCountDebounceMs: Int = 250,
        defaultPanelSide: PanelSide = .right,
        onSelectionChange: (@Sendable (Selection) -> Void)? = nil,
        resolveResultCount: ResultCountResolver? = nil
    ) {
        self.facets = facets
        self.chips = chips
        self.isControlled = selection != nil
        self.state = FilterState.initial(selection ?? defaultSelection, defaultSide: defaultPanelSide)
        self.defaultApplyMode = defaultApplyMode
        self.resultCountDebounceMs = resultCountDebounceMs
        self.onSelectionChange = onSelectionChange
        self.resolveResultCount = resolveResultCount
        scheduleResultCount()
    }

    // MARK: - Dispatch

    public func dispatch(_ action: FilterAction) {
        let previousCommitted = state.committed
        state = FilterReducer.reduce(state, action)
        if state.committed != previousCommitted {
            onSelectionChange?(state.committed)
            scheduleResultCount()
        }
    }

    /// Controlled mode: call when the external `selection` prop changes.
    public func syncControlledSelection(_ selection: Selection) {
        guard isControlled, selection != state.committed else { return }
        dispatch(.syncCommitted(selection: selection))
    }

    // MARK: - Lookups

    public func facet(_ id: String) -> Facet? {
        facets.first { $0.id == id }
    }

    // MARK: - useFilter() equivalent

    public var selection: Selection { state.committed }

    public var activeCount: Int { FilterSelectors.activeCount(state.committed, facets) }

    public func isFacetActive(_ facetId: String) -> Bool {
        guard let facet = facet(facetId) else { return false }
        return FilterSelectors.isFacetActive(state.committed, facet)
    }

    public func facetCount(_ facetId: String) -> Int {
        guard let facet = facet(facetId) else { return 0 }
        return FilterSelectors.facetCount(state.committed, facet)
    }

    public var openDropdownFacetId: String? { state.ui.openDropdownFacetId }
    public var panelOpen: Bool { state.ui.panel.open }
    public var panelSide: PanelSide { state.ui.panel.side }
    public var activePanelGroupId: String? { state.ui.panel.activeGroupId }

    public func openDropdown(_ facetId: String) { dispatch(.openDropdown(facetId: facetId)) }
    public func closeDropdown() { dispatch(.closeDropdown) }
    public func openPanel(side: PanelSide? = nil) { dispatch(.openPanel(side: side, activeGroupId: nil)) }
    public func closePanel() { dispatch(.closePanel) }
    public func setPanelGroup(_ facetId: String?) { dispatch(.setPanelGroup(facetId: facetId)) }
    public func commitAll() { dispatch(.commitAll) }
    public func clearAll() { dispatch(.clearAll) }
    public func removeFacet(_ facetId: String) { dispatch(.removeFacet(facetId: facetId)) }

    // MARK: - useFacet(facetId) equivalent

    public func applyMode(for facetId: String) -> ApplyMode {
        guard let facet = facet(facetId) else { return .deferred }
        return FilterSelectors.resolveApplyMode(facet, fallback: defaultApplyMode)
    }

    public func isFacetOpen(_ facetId: String) -> Bool {
        state.ui.openDropdownFacetId == facetId ||
            (state.ui.panel.open && state.ui.panel.activeGroupId == facetId)
    }

    public func optionValue(for facetId: String) -> [String] {
        if let draft = state.drafts.options[facetId] { return draft }
        return state.committed.options[facetId] ?? []
    }

    public func rangeValue(for facetId: String) -> RangeValue {
        if let draft = state.drafts.ranges[facetId] { return draft }
        return state.committed.ranges[facetId] ?? RangeValue()
    }

    public func isOptionSelected(_ facetId: String, _ optionId: String) -> Bool {
        optionValue(for: facetId).contains(optionId)
    }

    public func toggleOption(facetId: String, optionId: String) {
        let multi = facet(facetId)?.kind == .multi
        switch applyMode(for: facetId) {
        case .instant:
            dispatch(.instantToggleOption(facetId: facetId, optionId: optionId, multi: multi))
        case .deferred:
            dispatch(.draftToggleOption(facetId: facetId, optionId: optionId, multi: multi))
        }
    }

    public func setOptions(facetId: String, optionIds: [String]) {
        switch applyMode(for: facetId) {
        case .instant:
            dispatch(.instantSetOptions(facetId: facetId, optionIds: optionIds))
        case .deferred:
            dispatch(.draftSetOptions(facetId: facetId, optionIds: optionIds))
        }
    }

    public func setRange(facetId: String, range: RangeValue) {
        switch applyMode(for: facetId) {
        case .instant:
            dispatch(.instantSetRange(facetId: facetId, range: range))
        case .deferred:
            dispatch(.draftSetRange(facetId: facetId, range: range))
        }
    }

    public func selectAll(facetId: String) {
        setOptions(facetId: facetId, optionIds: (facet(facetId)?.options ?? []).map(\.id))
    }

    public func clearFacet(facetId: String) {
        switch applyMode(for: facetId) {
        case .instant:
            dispatch(.instantSetOptions(facetId: facetId, optionIds: []))
            dispatch(.instantSetRange(facetId: facetId, range: RangeValue()))
        case .deferred:
            dispatch(.draftClearFacet(facetId: facetId))
        }
    }

    public func commitFacet(_ facetId: String) { dispatch(.commitFacet(facetId: facetId)) }

    public func visibleOptions(facetId: String, searchQuery: String) -> [FacetOption] {
        guard let facet = facet(facetId) else { return [] }
        let options = facet.options ?? []
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard facet.searchable, !trimmed.isEmpty else { return options }
        let q = trimmed.lowercased()
        return options.filter { $0.label.lowercased().contains(q) }
    }

    // MARK: - useChip(spec) equivalent

    public func chipState(for spec: ChipSpec) -> ChipState {
        let facet = facet(spec.facetId)
        let label = spec.label ?? facet?.label ?? spec.facetId
        let active = facet.map { FilterSelectors.isFacetActive(state.committed, $0) } ?? false
        let open = state.ui.openDropdownFacetId == spec.facetId
        let count = facet.map { FilterSelectors.facetCount(state.committed, $0) } ?? 0

        let badgeKind = spec.badge ?? (spec.kind == .action ? .activeCount : spec.kind == .dropdown ? .facetCount : .none)
        let badge: Int
        switch badgeKind {
        case .activeCount: badge = activeCount
        case .facetCount: badge = count
        case .none: badge = 0
        }

        return ChipState(
            label: label, kind: spec.kind, active: active, open: open,
            count: count, badge: badge, removable: spec.removable
        )
    }

    public func chipTapped(_ spec: ChipSpec) {
        switch spec.kind {
        case .action:
            if spec.opens == .sidePanel {
                dispatch(.openPanel(side: nil, activeGroupId: nil))
            } else {
                dispatch(.openDropdown(facetId: spec.facetId))
            }
        case .toggle:
            let facet = facet(spec.facetId)
            if let optionId = spec.optionId ?? facet?.options?.first?.id {
                dispatch(.instantToggleOption(facetId: spec.facetId, optionId: optionId, multi: facet?.kind == .multi))
            }
        case .dropdown, .segment:
            dispatch(.openDropdown(facetId: spec.facetId))
        }
    }

    public func chipRemoved(_ spec: ChipSpec) {
        dispatch(.removeFacet(facetId: spec.facetId))
    }

    // MARK: - Live result count

    private func scheduleResultCount() {
        guard let resolver = resolveResultCount else { return }
        debounceTask?.cancel()
        let selection = FilterSelectors.effectiveSelection(state)
        let previousCount = resultCount.count
        resultCount = ResultCountState(count: previousCount, status: .loading)
        let debounceMs = resultCountDebounceMs
        debounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(debounceMs) * 1_000_000)
            guard !Task.isCancelled else { return }
            let value = await resolver(selection)
            guard !Task.isCancelled else { return }
            self?.resultCount = ResultCountState(count: value, status: .ready)
        }
    }
}
