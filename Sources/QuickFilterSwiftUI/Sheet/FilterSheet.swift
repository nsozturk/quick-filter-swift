import SwiftUI
import QuickFilterCore

public enum FilterSheetPresentation {
    /// `.sheet` with `[.medium, .large]` detents. MediaMarkt-style.
    case sheet
    /// `.fullScreenCover`.
    case fullScreen
}

/// SwiftUI port of `<FilterSheet>`: every facet as a section, presented as a
/// native sheet (or full screen). Mount as a sibling anywhere in your screen —
/// it attaches its own `.sheet`/`.fullScreenCover` modifier and manages
/// visibility via `store.panelOpen`.
public struct FilterSheet: View {
    @ObservedObject var store: FilterStore
    let groupIds: [String]
    let presentation: FilterSheetPresentation
    let sectionMaxHeight: CGFloat

    public init(
        store: FilterStore,
        groupIds: [String],
        presentation: FilterSheetPresentation = .sheet,
        sectionMaxHeight: CGFloat = 280
    ) {
        self.store = store
        self.groupIds = groupIds
        self.presentation = presentation
        self.sectionMaxHeight = sectionMaxHeight
    }

    private var isPresented: Binding<Bool> {
        Binding(
            get: { store.panelOpen },
            set: { newValue in if !newValue { store.closePanel() } }
        )
    }

    public var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .modifier(SheetPresenter(
                isPresented: isPresented,
                presentation: presentation,
                content: { FilterSheetContent(store: store, groupIds: groupIds, sectionMaxHeight: sectionMaxHeight) }
            ))
    }
}

private struct SheetPresenter<SheetContent: View>: ViewModifier {
    let isPresented: Binding<Bool>
    let presentation: FilterSheetPresentation
    @ViewBuilder let content: () -> SheetContent

    func body(content base: Content) -> some View {
        switch presentation {
        case .sheet:
            base.sheet(isPresented: isPresented) {
                content()
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        case .fullScreen:
            base.fullScreenCover(isPresented: isPresented) {
                content()
            }
        }
    }
}

private struct FilterSheetContent: View {
    @ObservedObject var store: FilterStore
    let groupIds: [String]
    let sectionMaxHeight: CGFloat

    @Environment(\.quickFilterTheme) private var theme
    @Environment(\.quickFilterStrings) private var strings

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(strings.filter).font(.system(size: 17, weight: .bold))
                Spacer()
                Button(strings.clear) { store.clearAll() }
            }
            .padding(16)

            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(groupIds, id: \.self) { facetId in
                        if let facet = store.facet(facetId) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(facet.label).font(.system(size: 15, weight: .bold))
                                ScrollView {
                                    FacetBody(store: store, facetId: facetId)
                                }
                                .frame(maxHeight: sectionMaxHeight)
                            }
                            .padding(16)
                            Divider()
                        }
                    }
                }
            }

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
        .background(Color(quickFilter: theme.colors.surface))
        .onAppear {
            store.dispatch(.seedDrafts(facetIds: groupIds))
        }
    }
}
