import SwiftUI
@main
struct EarthquakeExplorerApp: App {
    @StateObject private var savedStore = SavedStore()
    @AppStorage("appearance") private var appearance = AppearanceMode.system
    var body: some Scene {
        WindowGroup {
            TabView {
                HomeMapView().tabItem { Label("Map", systemImage: "map") }
                SearchView().tabItem { Label("Search", systemImage: "magnifyingglass") }
                HistoryView().tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
                SavedView().tabItem { Label("Saved", systemImage: "bookmark") }
                SettingsView().tabItem { Label("Settings", systemImage: "gearshape") }
            }
            .environmentObject(savedStore)
            .preferredColorScheme(appearance.colorScheme)
        }
    }
}
