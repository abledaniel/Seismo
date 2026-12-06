import SwiftUI
struct MagnitudeBadge: View {
    let magnitude: Double?
    var size: CGFloat = 44
    var body: some View {
        let category = MagnitudeCategory(magnitude: magnitude)
        Text(magnitude.map { String(format: "%.1f", $0) } ?? "–")
            .font(.system(size: size * 0.38, weight: .bold, design: .rounded))
            .foregroundStyle(category.onColor)
            .frame(width: size, height: size)
            .background(category.color.gradient, in: .rect(cornerRadius: size * 0.25))
    }
}
struct QuakeMarker: View {
    let quake: Earthquake
    var isSelected = false
    @State private var pulse = false
    var body: some View {
        let size = max(10, min(44, (quake.magnitude ?? 1) * 7))
        ZStack {
            if quake.isRecent {
                Circle().stroke(quake.category.color, lineWidth: 2)
                    .scaleEffect(pulse ? 2.4 : 1)
                    .opacity(pulse ? 0 : 0.9)
            }
            Circle().fill(quake.category.color.opacity(0.85))
                .overlay(Circle().strokeBorder(.white, lineWidth: isSelected ? 3 : 1))
        }
        .frame(width: size, height: size)
        .scaleEffect(isSelected ? 1.35 : 1)
        .animation(.spring(duration: 0.3, bounce: 0.4), value: isSelected)
        .onAppear { withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) { pulse = true } }
    }
}
struct EarthquakeRow: View {
    let quake: Earthquake
    var body: some View {
        HStack(spacing: 12) {
            MagnitudeBadge(magnitude: quake.magnitude)
            VStack(alignment: .leading, spacing: 2) {
                Text(quake.place).font(.subheadline.weight(.semibold)).lineLimit(2)
                Text(quake.time.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}
struct SaveButton: View {
    let quake: Earthquake
    @EnvironmentObject private var savedStore: SavedStore
    var body: some View {
        let isSaved = savedStore.isSaved(quake)
        Button(isSaved ? "Saved" : "Save", systemImage: isSaved ? "bookmark.fill" : "bookmark") {
            withAnimation { savedStore.toggle(quake) }
        }
        .symbolEffect(.bounce, value: isSaved)
    }
}
struct StatusView: View {
    let state: LoadState
    let retry: () -> Void
    var body: some View {
        switch state {
        case .loading:
            ProgressView("Loading earthquakes…")
        case .failed(let message):
            VStack {
                Label(message, systemImage: "exclamationmark.triangle")
                Button("Try Again", action: retry)
            }
        default:
            EmptyView()
        }
    }
}
struct EnumPicker<T: Option>: View {
    let title: String
    @Binding var selection: T
    var body: some View {
        Picker(title, selection: $selection) {
            ForEach(T.allCases) { Text($0.rawValue).tag($0) }
        }
    }
}
extension View {
    func card() -> some View {
        padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
    }
}
