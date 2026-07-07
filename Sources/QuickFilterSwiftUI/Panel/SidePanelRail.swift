import SwiftUI
import QuickFilterCore

/// SwiftUI port of `<SidePanelRail>`: the Amazon-style left navigation column
/// in the `masterDetail` variant.
public struct SidePanelRail: View {
    static let width: CGFloat = 96

    @ObservedObject var store: FilterStore
    let groupIds: [String]

    @Environment(\.quickFilterTheme) private var theme

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(groupIds, id: \.self) { facetId in
                let facet = store.facet(facetId)
                let active = facetId == store.activePanelGroupId
                let count = facet.map { store.facetCount($0.id) } ?? 0

                Button {
                    store.setPanelGroup(facetId)
                } label: {
                    HStack(spacing: 4) {
                        Rectangle()
                            .fill(active ? Color(quickFilter: theme.colors.accent) : .clear)
                            .frame(width: 3, height: 28)
                        Text(facet?.label ?? facetId)
                            .font(.system(size: 13, weight: active ? .bold : .medium))
                            .foregroundColor(active ? Color(quickFilter: theme.colors.accent) : Color(quickFilter: theme.colors.text))
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                        if count > 0 {
                            Text("\(count)")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(Color(quickFilter: theme.colors.badgeText))
                                .frame(width: 14, height: 14)
                                .background(Color(quickFilter: theme.colors.badgeBg))
                                .clipShape(Circle())
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 14)
                    .padding(.horizontal, 4)
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .frame(width: Self.width)
        .background(Color(quickFilter: theme.colors.surfaceAlt))
    }
}
