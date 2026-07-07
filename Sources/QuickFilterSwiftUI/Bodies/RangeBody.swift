import SwiftUI
import QuickFilterCore

/// SwiftUI port of `RangeBody`: Min/Max numeric fields + preset chips.
public struct RangeBody: View {
    @ObservedObject var store: FilterStore
    let facetId: String
    @State private var minText = ""
    @State private var maxText = ""

    @Environment(\.quickFilterTheme) private var theme
    @Environment(\.quickFilterStrings) private var strings

    public init(store: FilterStore, facetId: String) {
        self.store = store
        self.facetId = facetId
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                TextField(strings.priceMin, text: $minText)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: minText) { _ in applyFields() }
                TextField(strings.priceMax, text: $maxText)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: maxText) { _ in applyFields() }
            }

            if let presets = store.facet(facetId)?.presets, !presets.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(presets) { preset in
                            Button(preset.label) {
                                store.setRange(facetId: facetId, range: RangeValue(min: preset.min, max: preset.max))
                                syncFields()
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color(quickFilter: theme.colors.chipBg))
                            .clipShape(Capsule())
                        }
                    }
                }
            }
        }
        .onAppear(perform: syncFields)
    }

    private func applyFields() {
        let min = Double(minText)
        let max = Double(maxText)
        store.setRange(facetId: facetId, range: RangeValue(min: min, max: max))
    }

    private func syncFields() {
        let range = store.rangeValue(for: facetId)
        minText = range.min.map { String(format: "%.0f", $0) } ?? ""
        maxText = range.max.map { String(format: "%.0f", $0) } ?? ""
    }
}

/// Router mirroring `<FacetBody>`.
public struct FacetBody: View {
    @ObservedObject var store: FilterStore
    let facetId: String

    public init(store: FilterStore, facetId: String) {
        self.store = store
        self.facetId = facetId
    }

    public var body: some View {
        if store.facet(facetId)?.kind == .range {
            RangeBody(store: store, facetId: facetId)
        } else {
            CheckboxListBody(store: store, facetId: facetId)
        }
    }
}
