import SwiftUI
struct SearchView: View {
    @StateObject private var feed = QuakeFeed()
    @State private var startDate = Date.now.addingTimeInterval(-365 * 86_400)
    @State private var endDate = Date.now
    @State private var minMagnitude = 4.0
    @State private var region = CaliforniaRegion.all
    @State private var sort = QuerySort.magnitude
    var body: some View {
        NavigationStack {
            Form {
                Section("Filters") {
                    DatePicker("From", selection: $startDate, in: ...endDate, displayedComponents: .date)
                    DatePicker("To", selection: $endDate, in: startDate...Date.now, displayedComponents: .date)
                    EnumPicker(title: "Region", selection: $region)
                    Text("Minimum magnitude: \(minMagnitude, specifier: "%.1f")")
                    Slider(value: $minMagnitude, in: 0...8, step: 0.5)
                    EnumPicker(title: "Sort by", selection: $sort).pickerStyle(.segmented)
                    Button("Search USGS", systemImage: "magnifyingglass") { Task { await search() } }
                        .disabled(feed.state == .loading)
                }
                StatusView(state: feed.state) { Task { await search() } }
                if feed.state == .loaded {
                    Section("\(feed.quakes.count) results") {
                        ForEach(feed.quakes) { quake in
                            NavigationLink(value: quake) { EarthquakeRow(quake: quake) }
                        }
                    }
                }
            }
            .navigationTitle("Search")
            .navigationDestination(for: Earthquake.self) { EarthquakeDetailView(quake: $0) }
        }
    }
    private func search() async {
        let calendar = Calendar.current
        await feed.load {
            try await USGSService.fetch(from: calendar.startOfDay(for: startDate),
                                        to: min(calendar.startOfDay(for: endDate) + 86_400, .now),
                                        minMagnitude: minMagnitude, region: region, sort: sort)
        }
    }
}
