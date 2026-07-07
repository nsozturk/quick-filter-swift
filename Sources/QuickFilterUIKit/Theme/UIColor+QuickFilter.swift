import UIKit

extension UIColor {
    /// Parses `"#RRGGBB"` / `"#RRGGBBAA"` hex strings or `"rgba(r,g,b,a)"` / `"rgb(r,g,b)"`
    /// CSS-style strings, as produced by `QuickFilterColors` (kept as plain strings in
    /// `QuickFilterCore` so that module has zero UIKit/SwiftUI dependency).
    convenience init(quickFilter value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("#") {
            self.init(hexQuickFilter: trimmed)
            return
        }
        if trimmed.hasPrefix("rgba(") || trimmed.hasPrefix("rgb(") {
            self.init(rgbaQuickFilter: trimmed)
            return
        }
        self.init(white: 0, alpha: 1)
    }

    private convenience init(hexQuickFilter hex: String) {
        var value = hex
        value.removeFirst()
        var rgba: UInt64 = 0
        Scanner(string: value).scanHexInt64(&rgba)

        let length = value.count
        let r, g, b, a: CGFloat
        switch length {
        case 8:
            r = CGFloat((rgba & 0xFF00_0000) >> 24) / 255
            g = CGFloat((rgba & 0x00FF_0000) >> 16) / 255
            b = CGFloat((rgba & 0x0000_FF00) >> 8) / 255
            a = CGFloat(rgba & 0x0000_00FF) / 255
        default:
            r = CGFloat((rgba & 0xFF0000) >> 16) / 255
            g = CGFloat((rgba & 0x00FF00) >> 8) / 255
            b = CGFloat(rgba & 0x0000FF) / 255
            a = 1
        }
        self.init(red: r, green: g, blue: b, alpha: a)
    }

    private convenience init(rgbaQuickFilter value: String) {
        let inner = value
            .replacingOccurrences(of: "rgba(", with: "")
            .replacingOccurrences(of: "rgb(", with: "")
            .replacingOccurrences(of: ")", with: "")
        let parts = inner.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        let nums = parts.compactMap { Double($0) }
        guard nums.count >= 3 else {
            self.init(white: 0, alpha: 1)
            return
        }
        let alpha = nums.count >= 4 ? nums[3] : 1
        self.init(red: nums[0] / 255, green: nums[1] / 255, blue: nums[2] / 255, alpha: alpha)
    }
}
