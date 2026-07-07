import UIKit
import QuickFilterCore

/// Resolves a `QuickFilterTheme` + `QuickFilterStrings` pair for the UIKit layer.
/// Pass your own via `FilterBarConfiguration` / view-controller initializers, or
/// omit to get the light theme + English strings (zero-config default).
public struct QuickFilterAppearance {
    public var theme: QuickFilterTheme
    public var strings: QuickFilterStrings

    public init(theme: QuickFilterTheme = QuickFilterDefaultTheme.light, strings: QuickFilterStrings = QuickFilterStringsEN.strings) {
        self.theme = theme
        self.strings = strings
    }

    public static let `default` = QuickFilterAppearance()
}
