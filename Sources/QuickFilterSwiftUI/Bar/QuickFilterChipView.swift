import SwiftUI
import QuickFilterCore

/// SwiftUI port of `<Chip>`: renders one chip, styled by its derived `ChipState`.
public struct QuickFilterChipView: View {
    @ObservedObject var store: FilterStore
    let spec: ChipSpec

    @Environment(\.quickFilterTheme) private var theme
    @Environment(\.quickFilterStrings) private var strings

    public init(store: FilterStore, spec: ChipSpec) {
        self.store = store
        self.spec = spec
    }

    public var body: some View {
        let state = store.chipState(for: spec)
        HStack(spacing: 6) {
            Text(state.label)
                .font(.system(size: 14, weight: .semibold))
            if spec.kind == .dropdown || spec.kind == .segment {
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .bold))
                    .rotationEffect(.degrees(state.open ? 180 : 0))
            }
            if state.badge > 0 {
                Text("\(state.badge)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color(quickFilter: theme.colors.badgeText))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color(quickFilter: theme.colors.badgeBg))
                    .clipShape(Capsule())
            }
            if spec.removable && state.active && spec.kind == .toggle {
                Button {
                    store.chipRemoved(spec)
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                }
                .accessibilityLabel(strings.removeLabel(state.label))
            }
        }
        .padding(.horizontal, CGFloat(theme.spacing.chipPadX))
        .padding(.vertical, CGFloat(theme.spacing.chipPadY))
        .foregroundColor(chipForeground(state: state))
        .background(chipBackground(state: state))
        .overlay(
            Capsule().stroke(
                state.active && theme.chipActiveStyle == .outline
                    ? Color(quickFilter: theme.colors.chipActiveBorder)
                    : .clear,
                lineWidth: 1
            )
        )
        .clipShape(Capsule())
        .contentShape(Capsule())
        .onTapGesture { store.chipTapped(spec) }
    }

    private func chipBackground(state: ChipState) -> Color {
        guard state.active else { return Color(quickFilter: theme.colors.chipBg) }
        return theme.chipActiveStyle == .fill
            ? Color(quickFilter: theme.colors.chipActiveBorder)
            : Color(quickFilter: theme.colors.chipActiveBg)
    }

    private func chipForeground(state: ChipState) -> Color {
        guard state.active else { return Color(quickFilter: theme.colors.chipText) }
        return theme.chipActiveStyle == .fill
            ? Color(quickFilter: theme.colors.accentText)
            : Color(quickFilter: theme.colors.chipActiveBorder)
    }
}

/// SwiftUI port of `<QuickFilterBar>`: a horizontally scrolling row of chips.
public struct QuickFilterBar: View {
    @ObservedObject var store: FilterStore

    public init(store: FilterStore) {
        self.store = store
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(store.chips.enumerated()), id: \.offset) { _, spec in
                    QuickFilterChipView(store: store, spec: spec)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
    }
}
