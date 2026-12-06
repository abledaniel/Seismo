import SwiftUI
import MapKit
protocol Option: CaseIterable, Hashable, Identifiable, RawRepresentable where RawValue == String, AllCases == [Self] {}
extension Option {
    var id: String { rawValue }
}
enum MagnitudeCategory: Int {
    case micro, minor, light, moderate, strong, major, great, unknown
    init(magnitude: Double?) {
        self = magnitude.map { MagnitudeCategory(rawValue: min(max(Int($0) - 2, 0), 6))! } ?? .unknown
    }
    var name: String { String(describing: self).capitalized }
    var color: Color { [Color.teal, .green, .yellow, .orange, .red, .purple, .indigo, .gray][rawValue] }
    var onColor: Color { rawValue <= 2 ? .black : .white }
}
enum CaliforniaRegion: String, Option {
    case all = "All California", northern = "Northern California", bayArea = "Bay Area"
    case central = "Central California", southern = "Southern California"
    var bounds: (minLat: Double, maxLat: Double, minLon: Double, maxLon: Double) {
        switch self {
        case .all: (32.4, 42.1, -124.6, -114.1)
        case .northern: (38.5, 42.1, -124.6, -119.9)
        case .bayArea: (36.9, 38.6, -123.1, -121.2)
        case .central: (34.8, 38.5, -122.5, -117.5)
        case .southern: (32.4, 35.0, -121.0, -114.1)
        }
    }
    var mapRegion: MKCoordinateRegion {
        let b = bounds
        return MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: (b.minLat + b.maxLat) / 2, longitude: (b.minLon + b.maxLon) / 2),
            span: MKCoordinateSpan(latitudeDelta: (b.maxLat - b.minLat) * 1.1, longitudeDelta: (b.maxLon - b.minLon) * 1.1))
    }
}
enum TimeRange: String, Option {
    case day = "Past Day", week = "Past Week", month = "Past 30 Days"
    var startDate: Date { .now.addingTimeInterval(-86_400 * (self == .day ? 1 : self == .week ? 7 : 30)) }
}
enum QuerySort: String, Option {
    case time = "Newest", magnitude = "Largest"
}
enum AppearanceMode: String, Option {
    case system = "System", light = "Light", dark = "Dark"
    var colorScheme: ColorScheme? { self == .system ? nil : self == .dark ? .dark : .light }
}
enum LoadState: Equatable {
    case idle, loading, loaded, failed(String)
}
struct MapFilter: Equatable {
    var region = CaliforniaRegion.all
    var timeRange = TimeRange.week
    var minMagnitude = 2.5
}
struct USGSResponse: Decodable {
    struct Feature: Decodable {
        struct Properties: Decodable {
            let mag: Double?
            let place: String?
            let time: Double
            let url: String?
            let felt: Int?
        }
        let id: String
        let properties: Properties
        struct Geometry: Decodable { let coordinates: [Double?] }
        let geometry: Geometry
    }
    let features: [Feature]
}
struct Earthquake: Identifiable, Codable, Hashable {
    let id: String
    let magnitude: Double?
    let place: String
    let time: Date
    let latitude: Double
    let longitude: Double
    var depthKm: Double? = nil
    var feltReports: Int? = nil
    var detailURL: URL? = nil
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
    var category: MagnitudeCategory { MagnitudeCategory(magnitude: magnitude) }
    var magnitudeText: String { magnitude.map { String(format: "M %.1f", $0) } ?? "M –" }
    var isRecent: Bool { time > .now.addingTimeInterval(-86_400) }
}
extension Earthquake {
    init?(feature: USGSResponse.Feature) {
        let p = feature.properties
        let c = feature.geometry.coordinates
        guard c.count == 3, let lon = c[0], let lat = c[1],
              let place = p.place, place.hasSuffix(", CA") || place.hasSuffix("California") else { return nil }
        self.init(id: feature.id, magnitude: p.mag, place: place, time: Date(timeIntervalSince1970: p.time / 1000),
                  latitude: lat, longitude: lon, depthKm: c[2], feltReports: p.felt,
                  detailURL: p.url.flatMap { URL(string: $0) })
    }
}
struct SavedEarthquake: Identifiable, Codable {
    var id: String { earthquake.id }
    let earthquake: Earthquake
    var note = ""
}
struct FamousEarthquake: Identifiable {
    let name: String
    let year: Int, month: Int, day: Int
    let magnitude: Double, latitude: Double, longitude: Double
    let story: String
    var id: String { "famous-\(year)" }
    var asEarthquake: Earthquake {
        Earthquake(id: id, magnitude: magnitude, place: name,
                   time: Calendar.current.date(from: DateComponents(year: year, month: month, day: day)) ?? .distantPast,
                   latitude: latitude, longitude: longitude)
    }
    static func matching(_ quake: Earthquake) -> FamousEarthquake? { all.first { $0.id == quake.id } }
    static let all = [
        FamousEarthquake(name: "1906 San Francisco", year: 1906, month: 4, day: 18, magnitude: 7.9, latitude: 37.75, longitude: -122.55,
                         story: "About 470 km of the San Andreas Fault ruptured before dawn. Fires burned for days, destroying much of the city and killing an estimated 3,000 people. Studying it led to the elastic rebound theory of how faults store and release energy."),
        FamousEarthquake(name: "1933 Long Beach", year: 1933, month: 3, day: 10, magnitude: 6.4, latitude: 33.63, longitude: -117.97,
                         story: "A quake on the Newport–Inglewood Fault killed about 120 people and wrecked unreinforced brick schools, which were empty because it struck in the evening. It led to the Field Act, California's school earthquake-safety law."),
        FamousEarthquake(name: "1971 San Fernando", year: 1971, month: 2, day: 9, magnitude: 6.6, latitude: 34.41, longitude: -118.40,
                         story: "A thrust quake in the San Gabriel foothills collapsed hospital buildings and freeway overpasses, killing about 65 people. It prompted the Alquist-Priolo Fault Zoning Act and stricter hospital safety rules."),
        FamousEarthquake(name: "1989 Loma Prieta", year: 1989, month: 10, day: 17, magnitude: 6.9, latitude: 37.04, longitude: -121.88,
                         story: "Struck just before Game 3 of the World Series on the San Andreas fault zone. Oakland's Cypress Street Viaduct collapsed and part of the Bay Bridge fell; 63 people died. It drove major retrofitting of Bay Area bridges."),
        FamousEarthquake(name: "1994 Northridge", year: 1994, month: 1, day: 17, magnitude: 6.7, latitude: 34.21, longitude: -118.54,
                         story: "A pre-dawn quake on a hidden blind-thrust fault collapsed freeways, killed about 57 people, and became one of the costliest U.S. disasters. It exposed weaknesses in steel-frame buildings and changed building codes."),
        FamousEarthquake(name: "2019 Ridgecrest", year: 2019, month: 7, day: 5, magnitude: 7.1, latitude: 35.77, longitude: -117.60,
                         story: "A magnitude 6.4 foreshock on July 4 was followed by a 7.1 mainshock in the sparsely populated desert, causing few casualties. It was Southern California's largest quake in about 20 years and led to lower thresholds for public early-warning alerts.")
    ]
}
