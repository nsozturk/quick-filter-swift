import Foundation

/// All visible labels come from outside (none are hard-coded). The consumer can
/// fully override any field.
public struct QuickFilterStrings: Sendable {
    public var sort: String
    public var filter: String
    public var apply: String
    public var clear: String
    public var clearAll: String
    public var selectAll: String
    public var reset: String
    public var close: String
    public var back: String
    public var priceMin: String
    public var priceMax: String
    public var searchPlaceholder: @Sendable (String) -> String
    public var resultCount: @Sendable (Int) -> String
    public var facetCount: @Sendable (Int) -> String
    /// Accessibility label for a removable chip's remove button.
    public var removeLabel: @Sendable (String) -> String

    public init(
        sort: String, filter: String, apply: String, clear: String, clearAll: String,
        selectAll: String, reset: String, close: String, back: String,
        priceMin: String, priceMax: String,
        searchPlaceholder: @escaping @Sendable (String) -> String,
        resultCount: @escaping @Sendable (Int) -> String,
        facetCount: @escaping @Sendable (Int) -> String,
        removeLabel: @escaping @Sendable (String) -> String
    ) {
        self.sort = sort
        self.filter = filter
        self.apply = apply
        self.clear = clear
        self.clearAll = clearAll
        self.selectAll = selectAll
        self.reset = reset
        self.close = close
        self.back = back
        self.priceMin = priceMin
        self.priceMax = priceMax
        self.searchPlaceholder = searchPlaceholder
        self.resultCount = resultCount
        self.facetCount = facetCount
        self.removeLabel = removeLabel
    }
}

public func formatNumber(_ n: Int, locale: Locale = Locale(identifier: "en_US")) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.locale = locale
    return formatter.string(from: NSNumber(value: n)) ?? String(n)
}

public enum QuickFilterStringsEN {
    public static let strings = QuickFilterStrings(
        sort: "Sort",
        filter: "Filter",
        apply: "Apply",
        clear: "Clear",
        clearAll: "Clear all",
        selectAll: "Select all",
        reset: "Reset",
        close: "Close",
        back: "Back",
        priceMin: "Min",
        priceMax: "Max",
        searchPlaceholder: { label in "Search \(label)" },
        resultCount: { n in "Show \(formatNumber(n)) results" },
        facetCount: { n in "\(n)" },
        removeLabel: { label in "Remove \(label)" }
    )
}

public enum QuickFilterStringsTR {
    public static let strings = QuickFilterStrings(
        sort: "Sırala",
        filter: "Filtrele",
        apply: "Uygula",
        clear: "Temizle",
        clearAll: "Tümünü temizle",
        selectAll: "Hepsini seç",
        reset: "Sıfırla",
        close: "Kapat",
        back: "Geri",
        priceMin: "Min",
        priceMax: "Maks",
        searchPlaceholder: { label in "\(label) ara" },
        resultCount: { n in "\(formatNumber(n, locale: Locale(identifier: "tr_TR"))) sonucu göster" },
        facetCount: { n in "\(n)" },
        removeLabel: { label in "\(label) kaldır" }
    )
}
