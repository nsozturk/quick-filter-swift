import Foundation

/// Behaviour type of a chip in the quick-filter bar:
/// - action   : opens a separate UI ("Sort", "Filter"); can carry a badge.
/// - dropdown : opens the facet's dropdown panel on tap; (N) counter on the chip.
/// - toggle   : instant on/off with a single tap; coloured + remove button when active.
/// - segment  : single-select (mutually-exclusive) picker.
public enum ChipKind: String, Codable, Sendable {
    case action
    case dropdown
    case toggle
    case segment
}

public enum ChipBadge: String, Codable, Sendable {
    case activeCount
    case facetCount
    case none
}

public struct ChipSpec: Equatable, Codable, Sendable {
    public var facetId: String
    public var kind: ChipKind
    /// facet.label override.
    public var label: String?
    /// Target option for a toggle chip (default: facet.options[0]).
    public var optionId: String?
    /// Default: action -> activeCount, dropdown -> facetCount.
    public var badge: ChipBadge?
    /// Show remove (x) on a toggle chip.
    public var removable: Bool
    /// Pin the selected chip to the front of the bar.
    public var pinActiveFirst: Bool
    /// What an action chip opens.
    public var opens: Presentation?

    public init(
        facetId: String,
        kind: ChipKind,
        label: String? = nil,
        optionId: String? = nil,
        badge: ChipBadge? = nil,
        removable: Bool = false,
        pinActiveFirst: Bool = false,
        opens: Presentation? = nil
    ) {
        self.facetId = facetId
        self.kind = kind
        self.label = label
        self.optionId = optionId
        self.badge = badge
        self.removable = removable
        self.pinActiveFirst = pinActiveFirst
        self.opens = opens
    }
}
