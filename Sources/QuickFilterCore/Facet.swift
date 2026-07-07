import Foundation

/// A filter dimension (category, brand, price, size, "fast delivery" …).
/// Independent of presentation — the same facet can be rendered on multiple surfaces.
public enum FacetKind: String, Codable, Sendable {
    case single
    case multi
    case range
    case toggle
}

/// Presentation modes for a facet's own surface (dropdown vs. inside the panel/sheet).
public enum Presentation: String, Codable, Sendable {
    case dropdown
    case sidePanel
}

/// `instant` = selection applied immediately; `deferred` = committed via Apply/CTA.
public enum ApplyMode: String, Codable, Sendable {
    case instant
    case deferred
}

public struct FacetOption: Identifiable, Equatable, Codable, Sendable {
    public var id: String
    public var label: String
    /// Faceted count (MediaMarkt-style): "Black (8245)".
    public var count: Int?

    public init(id: String, label: String, count: Int? = nil) {
        self.id = id
        self.label = label
        self.count = count
    }
}

public struct RangePreset: Identifiable, Equatable, Codable, Sendable {
    public var id: String
    public var label: String
    public var min: Double?
    public var max: Double?

    public init(id: String, label: String, min: Double? = nil, max: Double? = nil) {
        self.id = id
        self.label = label
        self.min = min
        self.max = max
    }
}

public struct Facet: Identifiable, Equatable, Codable, Sendable {
    public var id: String
    public var label: String
    public var kind: FacetKind

    /// Options for single | multi | toggle.
    public var options: [FacetOption]?
    /// In-facet search ("Search Brand").
    public var searchable: Bool
    /// "Select All" shortcut for multi-select.
    public var selectAll: Bool
    /// Checkbox list column count (1 or 2).
    public var columns: Int

    /// For range facets.
    public var min: Double?
    public var max: Double?
    public var step: Double?
    public var presets: [RangePreset]?
    public var slider: Bool

    /// Default presentation/apply behaviour overrides.
    public var presentation: Presentation?
    public var applyMode: ApplyMode?

    public init(
        id: String,
        label: String,
        kind: FacetKind,
        options: [FacetOption]? = nil,
        searchable: Bool = false,
        selectAll: Bool = false,
        columns: Int = 1,
        min: Double? = nil,
        max: Double? = nil,
        step: Double? = nil,
        presets: [RangePreset]? = nil,
        slider: Bool = false,
        presentation: Presentation? = nil,
        applyMode: ApplyMode? = nil
    ) {
        self.id = id
        self.label = label
        self.kind = kind
        self.options = options
        self.searchable = searchable
        self.selectAll = selectAll
        self.columns = columns
        self.min = min
        self.max = max
        self.step = step
        self.presets = presets
        self.slider = slider
        self.presentation = presentation
        self.applyMode = applyMode
    }
}
