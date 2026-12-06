import SwiftUI
import MapKit
struct HomeMapView: View {
    @StateObject private var feed = QuakeFeed()
    @State private var filter = MapFilter(region: CaliforniaRegion(rawValue: UserDefaults.standard.string(forKey: "defaultRegion") ?? "") ?? .all)
    @State private var camera = MapCameraPosition.automatic
    @State private var selected: Earthquake?
    @State private var loadedFilter: MapFilter?
    var body: some View {
        NavigationStack {
            Map(position: $camera) {
                ForEach(feed.quakes) { quake in
                    Annotation(quake.magnitudeText, coordinate: quake.coordinate) {
                        QuakeMarker(quake: quake, isSelected: selected?.id == quake.id)
                            .onTapGesture { withAnimation(.spring) { selected = quake } }
                    }
                    .annotationTitles(.hidden)
                }
            }
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            .overlay {
                if ![LoadState.idle, .loaded].contains(feed.state) {
                    StatusView(state: feed.state) { Task { await load(force: true) } }
                        .padding()
                        .background(.regularMaterial, in: .rect(cornerRadius: 12))
                }
            }
            .overlay(alignment: .bottom) {
                if let quake = selected {
                    summaryCard(quake).transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("\(feed.quakes.count) Earthquakes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Menu("Filters", systemImage: "line.3.horizontal.decrease.circle") {
                    EnumPicker(title: "Region", selection: $filter.region).pickerStyle(.menu)
                    EnumPicker(title: "Time Range", selection: $filter.timeRange).pickerStyle(.menu)
                    Picker("Minimum Magnitude", selection: $filter.minMagnitude) {
                        ForEach([1.0, 2.5, 4.0, 5.0], id: \.self) { Text("M \($0, specifier: "%.1f")+").tag($0) }
                    }
                    .pickerStyle(.menu)
                    Button("Refresh", systemImage: "arrow.clockwise") { Task { await load(force: true) } }
                }
            }
            .navigationDestination(for: Earthquake.self) { EarthquakeDetailView(quake: $0) }
            .task(id: filter) { await load() }
            .onChange(of: filter.region) { _, region in
                withAnimation {
                    camera = .region(region.mapRegion)
                    selected = nil
                }
            }
        }
    }
    private func load(force: Bool = false) async {
        guard force || filter != loadedFilter else { return }
        await feed.load {
            try await USGSService.fetch(from: filter.timeRange.startDate, to: .now,
                                        minMagnitude: filter.minMagnitude, region: filter.region)
        }
        if feed.state == .loaded { loadedFilter = filter }
    }
    private func summaryCard(_ quake: Earthquake) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                EarthquakeRow(quake: quake)
                Spacer()
                Button("Close", systemImage: "xmark.circle.fill") { withAnimation(.spring) { selected = nil } }
                    .labelStyle(.iconOnly)
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
            HStack {
                SaveButton(quake: quake).buttonStyle(.bordered)
                Spacer()
                NavigationLink("Details", value: quake).buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(.regularMaterial, in: .rect(cornerRadius: 20))
        .padding()
    }
}
