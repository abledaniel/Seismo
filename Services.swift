import Foundation
struct ServiceError: LocalizedError {
    let errorDescription: String?
}
enum USGSService {
    static func fetch(from start: Date, to end: Date, minMagnitude: Double, region: CaliforniaRegion,
                      sort: QuerySort = .time) async throws -> [Earthquake] {
        let b = region.bounds
        let parameters: [String: String] = [
            "format": "geojson", "starttime": start.ISO8601Format(), "endtime": end.ISO8601Format(),
            "minmagnitude": String(minMagnitude), "orderby": sort == .time ? "time" : "magnitude", "limit": "400",
            "minlatitude": String(b.minLat), "maxlatitude": String(b.maxLat),
            "minlongitude": String(b.minLon), "maxlongitude": String(b.maxLon)
        ]
        var components = URLComponents(string: "https://earthquake.usgs.gov/fdsnws/event/1/query")!
        components.queryItems = parameters.map { URLQueryItem(name: $0.key, value: $0.value) }
        let (data, response) = try await URLSession.shared.data(from: components.url!)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status == 204 { return [] }
        guard status == 200 else { throw ServiceError(errorDescription: "USGS responded with status \(status).") }
        return try JSONDecoder().decode(USGSResponse.self, from: data).features.compactMap(Earthquake.init(feature:))
    }
}
enum GeminiService {
    private struct Reply: Decodable {
        struct Candidate: Decodable {
            struct Content: Decodable {
                struct Part: Decodable { let text: String? }
                let parts: [Part]
            }
            let content: Content
        }
        struct Failure: Decodable { let message: String }
        let candidates: [Candidate]?
        let error: Failure?
    }
    static func explain(_ quake: Earthquake, story: String?, apiKey: String) async throws -> String {
        let prompt = """
        Explain this California earthquake for students and residents with no science background, \
        in two or three short plain-text paragraphs with no markdown. Cover what happened, the likely \
        fault system, what people probably felt, and any historical significance. \
        If you are unsure about details, say so instead of inventing them.
        Location: \(quake.place), date: \(quake.time.formatted(date: .long, time: .shortened)), \
        magnitude: \(quake.magnitudeText), depth: \(quake.depthKm.map { "\(Int($0)) km" } ?? "unknown"), \
        felt reports: \(quake.feltReports ?? 0). \(story ?? "")
        """
        let body: [String: Any] = ["contents": [["parts": [["text": prompt]]]]]
        let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-lite-latest:generateContent")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = ["content-type": "application/json", "x-goog-api-key": apiKey]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, _) = try await URLSession.shared.data(for: request)
        let reply = try JSONDecoder().decode(Reply.self, from: data)
        if let error = reply.error { throw ServiceError(errorDescription: error.message) }
        return reply.candidates?.first?.content.parts.compactMap(\.text).joined() ?? ""
    }
}
