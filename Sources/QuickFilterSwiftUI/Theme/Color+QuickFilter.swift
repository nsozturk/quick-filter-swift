import SwiftUI
import QuickFilterCore

extension Color {
    /// Parses `"#RRGGBB"` / `"#RRGGBBAA"` or `"rgba(r,g,b,a)"` / `"rgb(r,g,b)"`
    /// strings, as produced by `QuickFilterColors`.
    init(quickFilter value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("#") {
            self = Color(hexQuickFilter: trimmed)
            return
        }
        if trimmed.hasPrefix("rgba(") || trimmed.hasPrefix("rgb(") {
            self = Color(rgbaQuickFilter: trimmed)
            return
        }
        self = .black
    }

    private init(hexQuickFilter hex: String) {
        var value = hex
        value.removeFirst()
        var rgba: UInt64 = 0
        Scanner(string: value).scanHexInt64(&rgba)
        let length = value.count
        let r, g, b, a: Double
        if length == 8 {
            r = Double((rgba & 0xFF00_0000) >> 24) / 255
            g = Double((rgba & 0x00FF_0000) >> 16) / 255
            b = Double((rgba & 0x0000_FF00) >> 8) / 255
            a = Double(rgba & 0x0000_00FF) / 255
        } else {
            r = Double((rgba & 0xFF0000) >> 16) / 255
            g = Double((rgba & 0x00FF00) >> 8) / 255
            b = Double(rgba & 0x0000FF) / 255
            a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }

    private init(rgbaQuickFilter value: String) {
        let inner = value
            .replacingOccurrences(of: "rgba(", with: "")
            .replacingOccurrences(of: "rgb(", with: "")
            .replacingOccurrences(of: ")", with: "")
        let nums = inner.split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
        guard nums.count >= 3 else {
            self = .black
            return
        }
        let alpha = nums.count >= 4 ? nums[3] : 1
        self.init(.sRGB, red: nums[0] / 255, green: nums[1] / 255, blue: nums[2] / 255, opacity: alpha)
    }
}

private struct QuickFilterThemeKey: EnvironmentKey {
    static let defaultValue: QuickFilterTheme = QuickFilterDefaultTheme.light
}

private struct QuickFilterStringsKey: EnvironmentKey {
    static let defaultValue: QuickFilterStrings = QuickFilterStringsEN.strings
}

public extension EnvironmentValues {
    var quickFilterTheme: QuickFilterTheme {
        get { self[QuickFilterThemeKey.self] }
        set { self[QuickFilterThemeKey.self] = newValue }
    }
    var quickFilterStrings: QuickFilterStrings {
        get { self[QuickFilterStringsKey.self] }
        set { self[QuickFilterStringsKey.self] = newValue }
    }
}

/// Provides a `QuickFilterTheme` + `QuickFilterStrings` pair to every
/// `QuickFilter*` view below it. Omit for the light theme + English defaults.
public struct QuickFilterThemeProvider<Content: View>: View {
    let theme: QuickFilterTheme
    let strings: QuickFilterStrings
    @ViewBuilder let content: () -> Content

    public init(
        theme: QuickFilterTheme = QuickFilterDefaultTheme.light,
        strings: QuickFilterStrings = QuickFilterStringsEN.strings,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.theme = theme
        self.strings = strings
        self.content = content
    }

    public var body: some View {
        content()
            .environment(\.quickFilterTheme, theme)
            .environment(\.quickFilterStrings, strings)
    }
}
