import SwiftUI
import QuickFilterCore

/// SwiftUI port of `<FilterSidePanel>`. Mount once per screen as an overlay
/// (e.g. `.overlay(FilterSidePanel(...))` on your screen's root view) — it
/// manages its own visibility via `store.panelOpen`.
public struct FilterSidePanel: View {
    @ObservedObject var store: FilterStore
    let variant: FilterPanelVariant
    let side: PanelSide
    /// When `false`, the panel appears/disappears without a slide animation
    /// (used for `masterDetail`, matching the RN `animated={false}` prop).
    let animated: Bool
    let groupIds: [String]

    @Environment(\.quickFilterTheme) private var theme
    @Environment(\.quickFilterStrings) private var strings

    public init(
        store: FilterStore,
        variant: FilterPanelVariant = .drilldown,
        side: PanelSide = .right,
        animated: Bool = true,
        groupIds: [String]
    ) {
        self.store = store
        self.variant = variant
        self.side = side
        self.animated = animated
        self.groupIds = groupIds
    }

    public var body: some View {
        ZStack(alignment: side == .left ? .leading : .trailing) {
            if store.panelOpen {
                Color(quickFilter: theme.colors.backdrop)
                    .ignoresSafeArea()
                    .onTapGesture { store.closePanel() }
                    .transition(.opacity)

                panelContent
                    .frame(width: variant == .masterDetail ? 420 : 320)
                    .background(Color(quickFilter: theme.colors.surface))
                    .ignoresSafeArea(edges: .vertical)
                    .transition(animated ? .move(edge: side == .left ? .leading : .trailing) : .identity)
                    .gesture(dragToDismiss)
            }
        }
        .animation(animated ? .easeOut(duration: 0.28) : nil, value: store.panelOpen)
    }

    private var dragToDismiss: some Gesture {
        DragGesture()
            .onEnded { value in
                let translation = side == .left ? value.translation.width : -value.translation.width
                if translation < -100 {
                    store.closePanel()
                }
            }
    }

    @ViewBuilder
    private var panelContent: some View {
        VStack(spacing: 0) {
            header
            Divider()
            Group {
                if variant == .masterDetail {
                    HStack(spacing: 0) {
                        SidePanelRail(store: store, groupIds: groupIds)
                        detail
                    }
                } else {
                    detail
                }
            }
            .frame(maxHeight: .infinity)
            footer
        }
    }

    private var header: some View {
        HStack {
            if variant == .drilldown, store.activePanelGroupId != nil {
                Button {
                    store.setPanelGroup(nil)
                } label: {
                    Image(systemName: "chevron.left")
                }
            } else {
                Button {
                    store.closePanel()
                } label: {
                    Image(systemName: "xmark")
                }
            }
            Text(strings.filter)
                .font(.system(size: 17, weight: .bold))
            Spacer()
            Button(strings.clear) {
                store.clearAll()
            }
        }
        .padding(16)
    }

    @ViewBuilder
    private var detail: some View {
        let activeGroup = store.activePanelGroupId ?? (variant == .masterDetail ? groupIds.first : nil)
        if let activeGroup {
            ScrollView {
                FacetBody(store: store, facetId: activeGroup)
                    .padding(16)
            }
        } else {
            // drilldown master list
            List(groupIds, id: \.self) { facetId in
                let facet = store.facet(facetId)
                let count = facet.map { store.facetCount($0.id) } ?? 0
                Button {
                    store.setPanelGroup(facetId)
                } label: {
                    HStack {
                        Text(facet?.label ?? facetId)
                        Spacer()
                        if count > 0 {
                            Text("\(count)")
                                .foregroundColor(.secondary)
                        }
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(.plain)
        }
    }

    private var footer: some View {
        Button {
            store.commitAll()
            store.closePanel()
        } label: {
            Text(strings.resultCount(store.resultCount.count ?? 0))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .background(Color(quickFilter: theme.colors.cta))
        .foregroundColor(Color(quickFilter: theme.colors.ctaText))
        .clipShape(RoundedRectangle(cornerRadius: CGFloat(theme.radius.button)))
        .padding(16)
    }
}
