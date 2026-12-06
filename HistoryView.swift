import SwiftUI
struct HistoryView: View {
    var body: some View {
        NavigationStack {
            List(FamousEarthquake.all) { famous in
                NavigationLink(value: famous.asEarthquake) {
                    HStack(alignment: .top, spacing: 14) {
                        MagnitudeBadge(magnitude: famous.magnitude)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(famous.name).font(.headline)
                            Text(famous.story).font(.subheadline).foregroundStyle(.secondary).lineLimit(3)
                        }
                    }
                }
            }
            .navigationTitle("Famous Earthquakes")
            .navigationDestination(for: Earthquake.self) { EarthquakeDetailView(quake: $0) }
        }
    }
}
