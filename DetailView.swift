import SwiftUI
import MapKit
struct EarthquakeDetailView: View {
    let quake: Earthquake
    @EnvironmentObject private var savedStore: SavedStore
    @AppStorage("geminiAPIKey") private var apiKey = ""
    @State private var explanation: String?
    @State private var aiState = LoadState.idle
    private var famous: FamousEarthquake? { FamousEarthquake.matching(quake) }
    private var facts: [(label: String, value: String)] {
        let rows: [(String, String?)] = [
            ("Class", quake.category.name),
            ("Depth", quake.depthKm.map { String(format: "%.1f km", $0) }),
            ("Felt reports", quake.feltReports.map { "\($0) people" }),
            ("Coordinates", String(format: "%.3f°, %.3f°", quake.latitude, quake.longitude))
        ]
        return rows.compactMap { row in row.1.map { (label: row.0, value: $0) } }
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 14) {
                    MagnitudeBadge(magnitude: quake.magnitude, size: 64)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(quake.place).font(.title3.bold())
                        Text(quake.time.formatted(date: .long, time: famous == nil ? .shortened : .omitted))
                            .foregroundStyle(.secondary)
                    }
                }
                Map(initialPosition: .region(MKCoordinateRegion(center: quake.coordinate, latitudinalMeters: 200_000,
                                                                longitudinalMeters: 200_000)), interactionModes: []) {
                    Annotation(quake.magnitudeText, coordinate: quake.coordinate) { QuakeMarker(quake: quake, isSelected: true) }
                }
                .frame(height: 200)
                .clipShape(.rect(cornerRadius: 16))
                Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 8) {
                    ForEach(facts.indices, id: \.self) { index in
                        GridRow {
                            Text(facts[index].label).foregroundStyle(.secondary)
                            Text(facts[index].value).fontWeight(.medium)
                        }
                    }
                }
                .card()
                if let story = famous?.story {
                    Label(story, systemImage: "book").card()
                }
                VStack(alignment: .leading, spacing: 12) {
                    Label("AI Explanation", systemImage: "sparkles").font(.headline)
                    if let explanation {
                        Text(explanation).textSelection(.enabled)
                    } else if aiState == .loading {
                        ProgressView("Writing an explanation…")
                    } else {
                        Button("Explain this earthquake", systemImage: "sparkles") { Task { await explain() } }
                            .buttonStyle(.borderedProminent)
                    }
                    if case .failed(let message) = aiState {
                        Text(message).font(.footnote).foregroundStyle(.red)
                    }
                }
                .card()
                .animation(.easeInOut, value: explanation)
                if savedStore.isSaved(quake) {
                    TextField("My notes: did you feel it?", text: savedStore.note(for: quake.id), axis: .vertical)
                        .lineLimit(3...6)
                        .card()
                }
                if let url = quake.detailURL {
                    Link("View on the USGS website", destination: url)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(quake.magnitudeText)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { SaveButton(quake: quake) }
    }
    private func explain() async {
        guard !apiKey.isEmpty else {
            aiState = .failed("Add your Gemini API key in Settings to use AI explanations.")
            return
        }
        aiState = .loading
        do {
            explanation = try await GeminiService.explain(quake, story: famous?.story, apiKey: apiKey)
            aiState = .loaded
        } catch {
            aiState = .failed(error.localizedDescription)
        }
    }
}
