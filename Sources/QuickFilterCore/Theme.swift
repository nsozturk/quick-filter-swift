import Foundation

public enum ColorScheme: String, Codable, Sendable {
    case light
    case dark
}

/// Amazon = outline, Trendyol/LinkedIn = fill.
public enum ChipActiveStyle: String, Codable, Sendable {
    case fill
    case outline
}

/// Hex-encoded color (e.g. "#2563EB") or an rgba() CSS string (e.g. "rgba(0,0,0,0.4)"),
/// kept as plain strings in Core so this module has no UI-framework dependency.
/// The UIKit/SwiftUI layers parse these into `UIColor`/`Color`.
public struct QuickFilterColors: Equatable, Codable, Sendable {
    public var accent: String
    public var accentText: String
    public var success: String
    public var surface: String
    public var surfaceAlt: String
    public var border: String
    public var text: String
    public var textMuted: String
    public var backdrop: String
    public var chipBg: String
    public var chipText: String
    public var chipActiveBg: String
    public var chipActiveBorder: String
    public var badgeBg: String
    public var badgeText: String
    public var cta: String
    public var ctaText: String

    public init(
        accent: String, accentText: String, success: String, surface: String,
        surfaceAlt: String, border: String, text: String, textMuted: String,
        backdrop: String, chipBg: String, chipText: String, chipActiveBg: String,
        chipActiveBorder: String, badgeBg: String, badgeText: String, cta: String,
        ctaText: String
    ) {
        self.accent = accent
        self.accentText = accentText
        self.success = success
        self.surface = surface
        self.surfaceAlt = surfaceAlt
        self.border = border
        self.text = text
        self.textMuted = textMuted
        self.backdrop = backdrop
        self.chipBg = chipBg
        self.chipText = chipText
        self.chipActiveBg = chipActiveBg
        self.chipActiveBorder = chipActiveBorder
        self.badgeBg = badgeBg
        self.badgeText = badgeText
        self.cta = cta
        self.ctaText = ctaText
    }
}

public struct QuickFilterRadius: Equatable, Codable, Sendable {
    public var chip: Double
    public var panel: Double
    public var button: Double
    public init(chip: Double, panel: Double, button: Double) {
        self.chip = chip
        self.panel = panel
        self.button = button
    }
}

public struct QuickFilterSpacing: Equatable, Codable, Sendable {
    public var chipGapX: Double
    public var chipPadX: Double
    public var chipPadY: Double
    public var panelPad: Double
    public init(chipGapX: Double, chipPadX: Double, chipPadY: Double, panelPad: Double) {
        self.chipGapX = chipGapX
        self.chipPadX = chipPadX
        self.chipPadY = chipPadY
        self.panelPad = panelPad
    }
}

public struct QuickFilterTheme: Equatable, Codable, Sendable {
    public var scheme: ColorScheme
    public var colors: QuickFilterColors
    public var radius: QuickFilterRadius
    public var spacing: QuickFilterSpacing
    public var chipActiveStyle: ChipActiveStyle

    public init(
        scheme: ColorScheme, colors: QuickFilterColors, radius: QuickFilterRadius,
        spacing: QuickFilterSpacing, chipActiveStyle: ChipActiveStyle
    ) {
        self.scheme = scheme
        self.colors = colors
        self.radius = radius
        self.spacing = spacing
        self.chipActiveStyle = chipActiveStyle
    }
}

public enum QuickFilterDefaultTheme {
    public static let light = QuickFilterTheme(
        scheme: .light,
        colors: QuickFilterColors(
            accent: "#2563EB", accentText: "#FFFFFF", success: "#16A34A",
            surface: "#FFFFFF", surfaceAlt: "#F3F4F6", border: "#E5E7EB",
            text: "#111827", textMuted: "#6B7280", backdrop: "rgba(0,0,0,0.4)",
            chipBg: "#F3F4F6", chipText: "#111827", chipActiveBg: "#EFF6FF",
            chipActiveBorder: "#2563EB", badgeBg: "#2563EB", badgeText: "#FFFFFF",
            cta: "#2563EB", ctaText: "#FFFFFF"
        ),
        radius: QuickFilterRadius(chip: 999, panel: 16, button: 12),
        spacing: QuickFilterSpacing(chipGapX: 8, chipPadX: 14, chipPadY: 8, panelPad: 16),
        chipActiveStyle: .outline
    )

    /// MediaMarkt-style dark theme.
    public static let dark = QuickFilterTheme(
        scheme: .dark,
        colors: QuickFilterColors(
            accent: "#3B82F6", accentText: "#FFFFFF", success: "#22C55E",
            surface: "#111317", surfaceAlt: "#1C1F26", border: "#2A2E37",
            text: "#F3F4F6", textMuted: "#9CA3AF", backdrop: "rgba(0,0,0,0.6)",
            chipBg: "#1C1F26", chipText: "#F3F4F6", chipActiveBg: "#172554",
            chipActiveBorder: "#3B82F6", badgeBg: "#3B82F6", badgeText: "#FFFFFF",
            cta: "#3B82F6", ctaText: "#FFFFFF"
        ),
        radius: QuickFilterRadius(chip: 999, panel: 16, button: 12),
        spacing: QuickFilterSpacing(chipGapX: 8, chipPadX: 14, chipPadY: 8, panelPad: 16),
        chipActiveStyle: .outline
    )

    public static func merge(_ base: QuickFilterTheme, colors: QuickFilterColors? = nil) -> QuickFilterTheme {
        guard let colors else { return base }
        return QuickFilterTheme(scheme: base.scheme, colors: colors, radius: base.radius, spacing: base.spacing, chipActiveStyle: base.chipActiveStyle)
    }
}
