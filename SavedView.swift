import SwiftUI
struct SavedView: View {
    @EnvironmentObject private var savedStore: SavedStore
    var body: some View {
        NavigationStack {
            List {
                ForEach(savedStore.saved) { item in
                    NavigationLink(value: item.earthquake) {
                        VStack(alignment: .leading, spacing: 4) {
                            EarthquakeRow(quake: item.earthquake)
                            if !item.note.isEmpty {
                                Text(item.note).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }
                        }
                    }
                }
                .onDelete { savedStore.remove(at: $0) }
            }
            .overlay {
                if savedStore.saved.isEmpty {
                    ContentUnavailableView("No Saved Earthquakes", systemImage: "bookmark",
                                           description: Text("Tap the bookmark on any earthquake to keep it here."))
                }
            }
            .navigationTitle("Saved")
            .navigationDestination(for: Earthquake.self) { EarthquakeDetailView(quake: $0) }
        }
    }
}
