import SwiftUI
@MainActor
final class QuakeFeed: ObservableObject {
    @Published private(set) var quakes: [Earthquake] = []
    @Published private(set) var state = LoadState.idle
    func load(_ fetch: () async throws -> [Earthquake]) async {
        state = .loading
        do {
            quakes = try await fetch()
            state = .loaded
        } catch {
            if !Task.isCancelled { state = .failed(error.localizedDescription) }
        }
    }
}
@MainActor
final class SavedStore: ObservableObject {
    private let fileURL = URL.documentsDirectory.appendingPathComponent("saved_earthquakes.json")
    @Published private(set) var saved: [SavedEarthquake] = [] {
        didSet { try? JSONEncoder().encode(saved).write(to: fileURL, options: .atomic) }
    }
    init() {
        saved = (try? JSONDecoder().decode([SavedEarthquake].self, from: Data(contentsOf: fileURL))) ?? []
    }
    var savedIDs: Set<String> { Set(saved.map(\.id)) }
    func isSaved(_ quake: Earthquake) -> Bool { savedIDs.contains(quake.id) }
    func toggle(_ quake: Earthquake) {
        if isSaved(quake) { saved.removeAll { $0.id == quake.id } } else { saved.insert(SavedEarthquake(earthquake: quake), at: 0) }
    }
    func remove(at offsets: IndexSet) { saved.remove(atOffsets: offsets) }
    func note(for id: String) -> Binding<String> {
        Binding(get: { self.saved.first { $0.id == id }?.note ?? "" }, set: { newValue in
            if let index = self.saved.firstIndex(where: { $0.id == id }) { self.saved[index].note = newValue }
        })
    }
}
