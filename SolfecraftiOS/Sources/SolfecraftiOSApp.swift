import SwiftUI

@main
struct SolfecraftiOSApp: App {
    @State private var store = SolfecraftStore()

    var body: some Scene {
        WindowGroup {
            SolfecraftRootView(store: store)
        }
    }
}
