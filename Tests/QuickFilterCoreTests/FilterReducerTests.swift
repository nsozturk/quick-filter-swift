import XCTest
@testable import QuickFilterCore

@MainActor
final class FilterReducerTests: XCTestCase {

    private let brand = Facet(id: "brand", label: "Brand", kind: .multi, options: [
        FacetOption(id: "nike", label: "Nike"),
        FacetOption(id: "adidas", label: "Adidas"),
    ])
    private let sort = Facet(id: "sort", label: "Sort", kind: .single, options: [
        FacetOption(id: "recommended", label: "Recommended"),
        FacetOption(id: "priceAsc", label: "Price: Low to High"),
    ])
    private let price = Facet(id: "price", label: "Price", kind: .range, min: 0, max: 5000)
    private let express = Facet(id: "express", label: "Express", kind: .toggle, options: [
        FacetOption(id: "on", label: "Express"),
    ])

    // MARK: - Instant apply (toggle facet)

    func testInstantToggleAppliesImmediately() {
        let state = FilterState.initial()
        let next = FilterReducer.reduce(state, .instantToggleOption(facetId: "express", optionId: "on", multi: false))
        XCTAssertEqual(next.committed.options["express"], ["on"])
    }

    func testInstantToggleOffRemovesKeyEntirely() {
        var state = FilterState.initial()
        state = FilterReducer.reduce(state, .instantToggleOption(facetId: "express", optionId: "on", multi: false))
        state = FilterReducer.reduce(state, .instantToggleOption(facetId: "express", optionId: "on", multi: false))
        XCTAssertNil(state.committed.options["express"], "committed setter deletes the key for an empty value")
    }

    // MARK: - Deferred apply (dropdown / panel draft -> commit)

    func testDraftDoesNotAffectCommittedUntilCommit() {
        var state = FilterState.initial()
        state = FilterReducer.reduce(state, .openDropdown(facetId: "brand"))
        state = FilterReducer.reduce(state, .draftToggleOption(facetId: "brand", optionId: "nike", multi: true))
        XCTAssertNil(state.committed.options["brand"], "draft must not leak into committed before commit")
        XCTAssertEqual(state.drafts.options["brand"], ["nike"])

        state = FilterReducer.reduce(state, .commitFacet(facetId: "brand"))
        XCTAssertEqual(state.committed.options["brand"], ["nike"])
        XCTAssertNil(state.drafts.options["brand"], "drafts are cleared for a facet once committed")
    }

    func testCloseDropdownDiscardsUncommittedDraft() {
        var state = FilterState.initial()
        state = FilterReducer.reduce(state, .openDropdown(facetId: "brand"))
        state = FilterReducer.reduce(state, .draftToggleOption(facetId: "brand", optionId: "nike", multi: true))
        state = FilterReducer.reduce(state, .closeDropdown)
        XCTAssertNil(state.committed.options["brand"])
        XCTAssertNil(state.drafts.options["brand"])
    }

    func testOpenDropdownSeedsDraftFromCommitted() {
        var state = FilterState.initial(Selection(options: ["brand": ["nike"]]))
        state = FilterReducer.reduce(state, .openDropdown(facetId: "brand"))
        XCTAssertEqual(state.drafts.options["brand"], ["nike"], "opening a dropdown seeds its draft from the committed value")
    }

    // MARK: - Single-select toggling (radio-like behaviour for `single` kind facets)

    func testSingleKindDraftToggleReplacesSelection() {
        var state = FilterState.initial()
        state = FilterReducer.reduce(state, .draftToggleOption(facetId: "sort", optionId: "recommended", multi: false))
        state = FilterReducer.reduce(state, .draftToggleOption(facetId: "sort", optionId: "priceAsc", multi: false))
        XCTAssertEqual(state.drafts.options["sort"], ["priceAsc"], "single-kind toggling a different option replaces, not appends")
    }

    func testSingleKindToggleOffClearsSelection() {
        var state = FilterState.initial()
        state = FilterReducer.reduce(state, .draftToggleOption(facetId: "sort", optionId: "recommended", multi: false))
        state = FilterReducer.reduce(state, .draftToggleOption(facetId: "sort", optionId: "recommended", multi: false))
        XCTAssertEqual(state.drafts.options["sort"], [])
    }

    // MARK: - Select all / clear (checkbox list body)

    func testSelectAllThenClearFacet() {
        let store = FilterStore(facets: [brand], chips: [])
        store.openDropdown("brand")
        store.selectAll(facetId: "brand")
        XCTAssertEqual(Set(store.optionValue(for: "brand")), Set(["nike", "adidas"]))

        store.clearFacet(facetId: "brand")
        XCTAssertEqual(store.optionValue(for: "brand"), [])
    }

    // MARK: - Range facets: empty semantics

    func testRangeIsRemovedFromCommittedWhenBothBoundsAreNil() {
        var state = FilterState.initial()
        state = FilterReducer.reduce(state, .instantSetRange(facetId: "price", range: RangeValue(min: 100, max: 300)))
        XCTAssertEqual(state.committed.ranges["price"], RangeValue(min: 100, max: 300))

        state = FilterReducer.reduce(state, .instantSetRange(facetId: "price", range: RangeValue()))
        XCTAssertNil(state.committed.ranges["price"])
    }

    // MARK: - commitAll (side panel / sheet "Apply")

    func testCommitAllAppliesEveryDraftedFacet() {
        let store = FilterStore(facets: [brand, price], chips: [])
        store.openPanel(side: .left)
        store.setOptions(facetId: "brand", optionIds: ["adidas"])
        store.setRange(facetId: "price", range: RangeValue(min: 0, max: 300))
        XCTAssertNil(store.selection.options["brand"], "not committed yet")

        store.commitAll()
        XCTAssertEqual(store.selection.options["brand"], ["adidas"])
        XCTAssertEqual(store.selection.ranges["price"], RangeValue(min: 0, max: 300))
    }

    func testClosePanelWithoutCommitDiscardsAllDrafts() {
        let store = FilterStore(facets: [brand, price], chips: [])
        store.openPanel(side: .left)
        store.setOptions(facetId: "brand", optionIds: ["adidas"])
        store.closePanel()
        XCTAssertNil(store.selection.options["brand"])
        XCTAssertFalse(store.panelOpen)
    }

    // MARK: - Selectors: activeCount / facetCount

    func testActiveCountCountsOnlyNonEmptyFacets() {
        let sel = Selection(options: ["brand": ["nike"]], ranges: [:])
        XCTAssertEqual(FilterSelectors.activeCount(sel, [brand, sort, price]), 1)
    }

    func testFacetCountForOptionAndRangeFacets() {
        let sel = Selection(options: ["brand": ["nike", "adidas"]], ranges: ["price": RangeValue(min: 0, max: 100)])
        XCTAssertEqual(FilterSelectors.facetCount(sel, brand), 2)
        XCTAssertEqual(FilterSelectors.facetCount(sel, price), 1)
    }

    // MARK: - effectiveSelection: live preview overlays drafts on committed

    func testEffectiveSelectionOverlaysOpenDraftOnCommitted() {
        let store = FilterStore(facets: [brand], chips: [], selection: Selection(options: ["brand": ["nike"]]))
        store.openDropdown("brand")
        store.setOptions(facetId: "brand", optionIds: ["nike", "adidas"])
        let effective = FilterSelectors.effectiveSelection(store.state)
        XCTAssertEqual(Set(effective.options["brand"] ?? []), Set(["nike", "adidas"]))
        XCTAssertEqual(store.selection.options["brand"], ["nike"], "committed unaffected until commit")
    }

    // MARK: - resolveApplyMode

    func testResolveApplyModeDefaultsToggleInstantOthersDeferred() {
        XCTAssertEqual(FilterSelectors.resolveApplyMode(express), .instant)
        XCTAssertEqual(FilterSelectors.resolveApplyMode(brand), .deferred)
    }

    func testResolveApplyModeFacetOverrideWins() {
        var f = brand
        f.applyMode = .instant
        XCTAssertEqual(FilterSelectors.resolveApplyMode(f, fallback: .deferred), .instant)
    }

    // MARK: - Controlled mode sync

    func testControlledSyncUpdatesCommittedWithoutFiringOnChangeLoop() {
        var receivedChanges = 0
        let store = FilterStore(
            facets: [brand], chips: [],
            selection: Selection.empty,
            onSelectionChange: { _ in receivedChanges += 1 }
        )
        store.syncControlledSelection(Selection(options: ["brand": ["nike"]]))
        XCTAssertEqual(store.selection.options["brand"], ["nike"])
        XCTAssertEqual(receivedChanges, 1)

        // Re-syncing the same value must be a no-op (guards oscillation).
        store.syncControlledSelection(Selection(options: ["brand": ["nike"]]))
        XCTAssertEqual(receivedChanges, 1)
    }

    // MARK: - removeFacet / clearAll

    func testRemoveFacetClearsBothCommittedAndDraft() {
        var state = FilterState.initial(Selection(options: ["brand": ["nike"]]))
        state = FilterReducer.reduce(state, .openDropdown(facetId: "brand"))
        state = FilterReducer.reduce(state, .removeFacet(facetId: "brand"))
        XCTAssertNil(state.committed.options["brand"])
        XCTAssertNil(state.drafts.options["brand"])
    }

    func testClearAllResetsCommittedAndDrafts() {
        var state = FilterState.initial(Selection(options: ["brand": ["nike"]], ranges: ["price": RangeValue(min: 0, max: 100)]))
        state = FilterReducer.reduce(state, .clearAll)
        XCTAssertTrue(state.committed.options.isEmpty)
        XCTAssertTrue(state.committed.ranges.isEmpty)
    }

    // MARK: - Chip derived state

    func testActionChipDefaultBadgeIsActiveCount() {
        let store = FilterStore(
            facets: [brand, sort],
            chips: [],
            selection: Selection(options: ["brand": ["nike"]])
        )
        let spec = ChipSpec(facetId: "filter", kind: .action, opens: .sidePanel)
        XCTAssertEqual(store.chipState(for: spec).badge, 1)
    }

    func testDropdownChipDefaultBadgeIsFacetCount() {
        let store = FilterStore(facets: [brand], chips: [], selection: Selection(options: ["brand": ["nike", "adidas"]]))
        let spec = ChipSpec(facetId: "brand", kind: .dropdown)
        XCTAssertEqual(store.chipState(for: spec).badge, 2)
    }
}
