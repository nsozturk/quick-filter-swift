import Foundation

/// A `min`/`max` range value for a `range` facet.
public struct RangeValue: Equatable, Codable, Sendable {
    public var min: Double?
    public var max: Double?

    public init(min: Double? = nil, max: Double? = nil) {
        self.min = min
        self.max = max
    }

    public var isEmpty: Bool { min == nil && max == nil }
}

/// Single source of truth. Two sections: option-based facets (single/multi/toggle)
/// store `[String]` under `options`; range facets store `RangeValue` under `ranges`.
public struct Selection: Equatable, Codable, Sendable {
    public var options: [String: [String]]
    public var ranges: [String: RangeValue]

    public init(options: [String: [String]] = [:], ranges: [String: RangeValue] = [:]) {
        self.options = options
        self.ranges = ranges
    }

    public static let empty = Selection()
}

/// Which side the side panel opens from.
public enum PanelSide: String, Codable, Sendable {
    case left
    case right
}

/// Which of the two detailed-filter panel layouts to render. Shared by both
/// the UIKit and SwiftUI UI modules (a pure presentation choice, not part of
/// the reducer/state).
public enum FilterPanelVariant: String, Codable, Sendable {
    /// Single panel, group list -> tap -> detail (with a back button). Trendyol-style.
    case drilldown
    /// Left rail + right content, both visible at once. Amazon-style.
    case masterDetail
}
