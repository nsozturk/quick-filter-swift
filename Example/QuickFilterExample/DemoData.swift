import Foundation
import QuickFilterCore

enum DemoData {
    static let facets: [Facet] = [
        Facet(id: "sort", label: "Sort", kind: .single, options: [
            FacetOption(id: "recommended", label: "Recommended"),
            FacetOption(id: "priceAsc", label: "Price: Low to High"),
            FacetOption(id: "priceDesc", label: "Price: High to Low"),
        ]),
        Facet(id: "category", label: "Category", kind: .multi, options: [
            FacetOption(id: "shoes", label: "Shoes"),
            FacetOption(id: "bags", label: "Bags"),
            FacetOption(id: "clothing", label: "Clothing"),
            FacetOption(id: "accessories", label: "Accessories"),
            FacetOption(id: "sports", label: "Sports & Outdoor"),
        ], searchable: true, selectAll: true),
        Facet(id: "brand", label: "Brand", kind: .multi, options: [
            FacetOption(id: "nike", label: "Nike"),
            FacetOption(id: "adidas", label: "Adidas"),
            FacetOption(id: "puma", label: "Puma"),
            FacetOption(id: "newBalance", label: "New Balance"),
            FacetOption(id: "converse", label: "Converse"),
            FacetOption(id: "vans", label: "Vans"),
            FacetOption(id: "reebok", label: "Reebok"),
            FacetOption(id: "asics", label: "Asics"),
        ], searchable: true, selectAll: true, columns: 2),
        Facet(id: "price", label: "Price", kind: .range, min: 0, max: 5000, presets: [
            RangePreset(id: "p1", label: "$0 – $300", min: 0, max: 300),
            RangePreset(id: "p2", label: "$300 – $600", min: 300, max: 600),
            RangePreset(id: "p3", label: "$600+", min: 600, max: nil),
        ]),
        Facet(id: "express", label: "Express Delivery", kind: .toggle, options: [
            FacetOption(id: "on", label: "Express Delivery"),
        ]),
    ]

    static let chips: [ChipSpec] = [
        ChipSpec(facetId: "filter", kind: .action, label: "Filter", opens: .sidePanel),
        ChipSpec(facetId: "sort", kind: .dropdown, label: "Sort"),
        ChipSpec(facetId: "category", kind: .dropdown),
        ChipSpec(facetId: "brand", kind: .dropdown),
        ChipSpec(facetId: "price", kind: .dropdown),
        ChipSpec(facetId: "express", kind: .toggle, removable: true),
    ]

    static let panelGroups = ["category", "brand", "price"]

    static func fakeResultCount(_ selection: Selection) -> Int {
        var count = 12480
        if let cats = selection.options["category"], !cats.isEmpty { count = count / (cats.count + 1) }
        if let brands = selection.options["brand"], !brands.isEmpty { count = count / (brands.count + 1) }
        if selection.ranges["price"] != nil { count = Int(Double(count) * 0.6) }
        if let express = selection.options["express"], !express.isEmpty { count = Int(Double(count) * 0.3) }
        return max(count, 1)
    }
}
