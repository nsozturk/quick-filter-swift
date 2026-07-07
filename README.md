# QuickFilterKit

<p align="center">
  <img src="https://img.shields.io/badge/version-v0.1.0-2563EB" alt="version v0.1.0">
  <img src="https://img.shields.io/badge/license-MIT-2563EB" alt="license MIT">
  <img src="https://img.shields.io/badge/Swift-5.9%2B-FA7343?logo=swift&logoColor=white" alt="Swift 5.9+">
  <img src="https://img.shields.io/badge/platforms-iOS%2016%2B-000000?logo=apple&logoColor=white" alt="platforms iOS 16+">
  <img src="https://img.shields.io/badge/UIKit%20%7C%20SwiftUI-included-007AFF" alt="UIKit and SwiftUI included">
</p>

<p align="center">
  <img src="docs/media/hero.png" alt="QuickFilterKit — chip bar, dropdowns and a slide-in filter panel for UIKit and SwiftUI" width="100%">
</p>

The **Swift port** of [`react-native-quick-filter`](https://github.com/nsozturk/react-native-quick-filter) —
a quick-filter flow (chip bar, dropdowns, and a slide-in filter panel/sheet) for
native iOS apps. Ships **both** a UIKit UI and a SwiftUI UI on top of one
shared, headless core — pick whichever your app uses, or mix both (see the
example app, which does exactly that).

## Screenshots

| Store (SwiftUI, master-detail) | Electronics (SwiftUI, dark) | UIKit demo (drilldown) |
|:---:|:---:|:---:|
| ![Store SwiftUI](docs/media/store-swiftui.png) | ![Electronics dark](docs/media/electronics-dark-swiftui.png) | ![UIKit demo](docs/media/uikit-demo.png) |

## Modules

| Target | What |
|---|---|
| `QuickFilterCore` | Headless state machine: `Facet`/`ChipSpec`/`Selection` models, `FilterReducer`, `FilterSelectors`, `FilterStore` (an `ObservableObject`), theme + i18n data types. No UI dependency — builds on macOS too. |
| `QuickFilterUIKit` | UIKit components: `QuickFilterBarView`, `FilterDropdownView`, `FilterSidePanelView` (drilldown + masterDetail), `FilterSheetViewController` (+ `FilterSheetPresenter` coordinator), facet body views. |
| `QuickFilterSwiftUI` | SwiftUI components: `QuickFilterBar`, `FilterDropdown`, `FilterSidePanel` (drilldown + masterDetail), `FilterSheet` (native `.sheet`/`.fullScreenCover`), facet body views, `QuickFilterThemeProvider`. |

## Install (Swift Package Manager)

```swift
.package(url: "https://github.com/nsozturk/quick-filter-swift", from: "0.1.0")
```

Then depend on `QuickFilterCore` plus `QuickFilterUIKit` and/or `QuickFilterSwiftUI` for whichever UI you use.

Requires **iOS 16+** (native `.sheet` detents), Swift 5.9+.

## Quick start — SwiftUI

```swift
import QuickFilterCore
import QuickFilterSwiftUI

let facets: [Facet] = [
    Facet(id: "sort", label: "Sort", kind: .single, options: [
        FacetOption(id: "recommended", label: "Recommended"),
    ]),
    Facet(id: "brand", label: "Brand", kind: .multi, options: [...], searchable: true, selectAll: true),
    Facet(id: "price", label: "Price", kind: .range, min: 0, max: 5000),
]
let chips: [ChipSpec] = [
    ChipSpec(facetId: "filter", kind: .action, label: "Filter", opens: .sidePanel),
    ChipSpec(facetId: "sort", kind: .dropdown, label: "Sort"),
    ChipSpec(facetId: "brand", kind: .dropdown),
    ChipSpec(facetId: "price", kind: .dropdown),
]

struct ProductListScreen: View {
    @StateObject private var store = FilterStore(
        facets: facets, chips: chips,
        resolveResultCount: { selection in await fetchCount(selection) }
    )

    var body: some View {
        VStack {
            QuickFilterBar(store: store)
            // your product list, filtered by `store.selection`
        }
        .overlay(FilterSidePanel(store: store, variant: .masterDetail, side: .left, groupIds: ["brand", "price"]))
    }
}
```

## Quick start — UIKit

```swift
import QuickFilterCore
import QuickFilterUIKit

let store = FilterStore(facets: facets, chips: chips, resolveResultCount: { await fetchCount($0) })
let barView = QuickFilterBarView(store: store)
let dropdownView = FilterDropdownView(store: store)
let panelView = FilterSidePanelView(store: store, variant: .drilldown, groupIds: ["brand", "price"])
// add as subviews, pin with Auto Layout — see the example app's UIKitDemoViewController.swift
```

## The three detailed-filter presentations

All share one `FilterStore` — mount whichever fits your screen:

```swift
FilterSidePanel(store: store, variant: .drilldown, side: .right, groupIds: groups)                       // Trendyol-style
FilterSidePanel(store: store, variant: .masterDetail, side: .left, animated: false, groupIds: groups)    // Amazon-style
FilterSheet(store: store, groupIds: groups, presentation: .sheet, sectionMaxHeight: 280)                 // MediaMarkt-style
```

## Theming & i18n

```swift
QuickFilterThemeProvider(theme: QuickFilterDefaultTheme.dark, strings: QuickFilterStringsTR.strings) {
    // ...
}
```

UIKit components take a `QuickFilterAppearance(theme:strings:)` initializer parameter instead (no environment
system in UIKit) — default is light + English.

## ⚠️ A note on `theme.radius.chip` (999, the "pill" convention)

`QuickFilterTheme.radius.chip` is `999` — a CSS/React-Native-style convention meaning
"round the corners all the way to a capsule," which those platforms auto-clamp to
half the view's height. **`CALayer.cornerRadius` does NOT auto-clamp** — passing 999
straight through produces a degenerate mask that clips the *entire* layer to nothing
(this exact bug was hit and fixed while building `ChipButton`; see its
`layoutSubviews()` override). If you build custom UIKit chrome using `theme.radius.chip`,
always clamp: `layer.cornerRadius = min(CGFloat(theme.radius.chip), bounds.height / 2)`,
computed in `layoutSubviews()` (after real bounds are known), never at construction time.
SwiftUI's `RoundedRectangle`/`Capsule` do not have this problem.

## Example app

`Example/` — an Xcode project (generated via [XcodeGen](https://github.com/yonaskolb/XcodeGen)
from `project.yml`) with three tabs: **Store** (SwiftUI, master-detail panel), **Electronics**
(SwiftUI, dark, sheet), **UIKit** (a real UIKit screen built from `QuickFilterUIKit`, drilldown panel).

```sh
cd Example
xcodegen generate
xcodebuild -project QuickFilterExample.xcodeproj -scheme QuickFilterExample \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' build
```

## Development

```sh
swift build --target QuickFilterCore      # fast host-side (macOS) check of the headless core
swift test --filter QuickFilterCoreTests  # requires full Xcode (DEVELOPER_DIR set), not just CLT
```

`QuickFilterUIKit`/`QuickFilterSwiftUI` require an iOS SDK to compile (they import UIKit/SwiftUI) —
build them via the example app's `xcodebuild` invocation above, not plain `swift build`.

## Sibling ports

Part of the `quick-filter` family — the same headless model, three platforms:

- [`react-native-quick-filter`](https://github.com/nsozturk/react-native-quick-filter) — React Native / Expo
- [`quick-filter-kotlin`](https://github.com/nsozturk/quick-filter-kotlin) — Android (Views + Jetpack Compose)

## License

MIT — same as the parent [`react-native-quick-filter`](https://github.com/nsozturk/react-native-quick-filter) project.
