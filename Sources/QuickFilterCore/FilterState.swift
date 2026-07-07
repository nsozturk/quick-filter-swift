import Foundation

public struct PanelUIState: Equatable, Sendable {
    public var open: Bool
    public var side: PanelSide
    public var activeGroupId: String?

    public init(open: Bool = false, side: PanelSide = .right, activeGroupId: String? = nil) {
        self.open = open
        self.side = side
        self.activeGroupId = activeGroupId
    }
}

public struct FilterUIState: Equatable, Sendable {
    public var openDropdownFacetId: String?
    public var panel: PanelUIState

    public init(openDropdownFacetId: String? = nil, panel: PanelUIState = PanelUIState()) {
        self.openDropdownFacetId = openDropdownFacetId
        self.panel = panel
    }
}

public struct FilterState: Equatable, Sendable {
    /// Applied selection (single source of truth).
    public var committed: Selection
    /// Temporary selection being edited in the open dropdown/panel (deferred apply).
    public var drafts: Selection
    public var ui: FilterUIState

    public init(committed: Selection = .empty, drafts: Selection = .empty, ui: FilterUIState = FilterUIState()) {
        self.committed = committed
        self.drafts = drafts
        self.ui = ui
    }

    public static func initial(_ selection: Selection? = nil, defaultSide: PanelSide = .right) -> FilterState {
        FilterState(committed: selection ?? .empty, ui: FilterUIState(panel: PanelUIState(side: defaultSide)))
    }
}
