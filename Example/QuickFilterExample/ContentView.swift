import SwiftUI

struct ContentView: View {
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            StoreDemoView()
                .tabItem { Label("Store", systemImage: "bag") }
                .tag(0)

            ElectronicsDemoView()
                .tabItem { Label("Electronics", systemImage: "tv") }
                .tag(1)

            UIKitDemoRepresentable()
                .ignoresSafeArea()
                .tabItem { Label("UIKit", systemImage: "square.stack") }
                .tag(2)
        }
    }
}
