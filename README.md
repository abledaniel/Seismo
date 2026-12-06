# Earthquake Explorer (California)

An iOS app for exploring recent and historical California earthquakes on an interactive map. Users filter by date, magnitude and region, tap any earthquake for details and an AI-generated explanation, and save earthquakes with personal notes.

**Course:** CPSC 411, Fall 2026
**Team members:** _Add names here (or "Solo")_
**Repository:** _Add your GitHub URL here_

## Features

- Live map of California earthquakes, with markers sized and colored by magnitude; quakes from the last 24 hours pulse
- Map filters for region, time range and minimum magnitude
- Search the USGS catalog by date range, region, magnitude and sort order
- Detail screen with facts, location map, USGS link, AI explanation and personal notes
- History tab with six landmark California earthquakes
- Saved earthquakes that persist after the app closes
- Settings for default region, Light/Dark appearance and the Gemini API key

## Frontend stack

- **Language:** Swift 5.9
- **UI:** SwiftUI, with MapKit for the interactive maps
- **Architecture:** MVVM-style: models (`Models.swift`), networking (`Services.swift`), observable stores that act as view models (`Stores.swift`), and one file per screen
- **Persistence:** `Codable` + JSON file, and `@AppStorage` (`UserDefaults`)
- **Third-party packages:** none

## Screens

Map, Search, Earthquake Detail, History, Saved, Settings. Navigation uses `TabView`, `NavigationStack`, `NavigationLink(value:)` and `navigationDestination`.

## APIs

- **USGS Earthquake Catalog** (public, no key): <https://earthquake.usgs.gov/fdsnws/event/1/>
  Example: `GET https://earthquake.usgs.gov/fdsnws/event/1/query?format=geojson&starttime=...&minmagnitude=2.5&minlatitude=32.4&maxlatitude=42.1&minlongitude=-124.6&maxlongitude=-114.1`
- **Google Gemini** (extra credit, free tier): writes plain-language explanations using `gemini-flash-lite-latest`. The user enters their own key in Settings; it is stored on the device with `@AppStorage` and never committed to the repo.

## Persistence

- Saved earthquakes and notes: JSON file in the app's Documents folder
- Default region, appearance and API key: `UserDefaults` via `@AppStorage`

## Requirement map

| Requirement | Where |
|---|---|
| Struct | `Earthquake`, `MapFilter`, `SavedEarthquake`, `FamousEarthquake` (Models.swift) |
| Class | `QuakeFeed` (loads API results for Map and Search), `SavedStore` (Stores.swift) |
| Enum | `MagnitudeCategory`, `CaliforniaRegion`, `LoadState`; picker enums share the `Option` protocol (Models.swift) |
| Array | `QuakeFeed.quakes`, `SavedStore.saved`, `FamousEarthquake.all` |
| Dictionary | USGS query parameters, Gemini request body and headers (Services.swift) |
| Set | `savedIDs` (Stores.swift) |
| Tuple | `CaliforniaRegion.bounds`, detail screen `facts` |
| Optional | `magnitude`, `depthKm`, `feltReports`, `selected`, `explanation` |
| SwiftUI elements | Map, List, Form, DatePicker, Slider, Picker, Menu, TextField, SecureField, Button, Grid, ScrollView, Link, ProgressView |
| Animations | Pulsing recent-quake markers, spring marker selection, slide-up summary card, animated map camera, bookmark bounce |
| Light/Dark Mode | Semantic system colors only; appearance override in Settings |

## Setup

1. Requires iOS 17+ and Xcode 15+ (or Swift Playgrounds 4.4+).
2. Clone this repository: `git clone <repo URL>`
3. Open `EarthquakeExplorer.swiftpm` in Xcode and run it on an iPhone simulator or device. No configuration is needed for the USGS API.
4. Optional: create a free Gemini API key at <https://aistudio.google.com>, then paste it into **Settings → AI Explanations** in the app.

## Deployment

The app is not published to the App Store. It is demonstrated by running it locally in the Xcode iOS Simulator or on a physical iPhone. Source code: _add your GitHub repository URL_.

## Screenshots

Place images in a `Screenshots` folder next to this README.

| Map | Search | Detail |
|---|---|---|
| ![Map](Screenshots/map.png) | ![Search](Screenshots/search.png) | ![Detail](Screenshots/detail.png) |

| History | Saved | Settings |
|---|---|---|
| ![History](Screenshots/history.png) | ![Saved](Screenshots/saved.png) | ![Settings](Screenshots/settings.png) |

| Dark Mode |
|---|
| ![Dark Mode](Screenshots/dark.png) |

## Known limitations

- Region filters use rectangular bounding boxes; events not labeled as California are filtered out.
- The API key is stored in UserDefaults rather than the Keychain to keep the code short.
- The map shows at most 400 earthquakes per request.
- History entries are curated summaries with approximate figures.
- AI explanations require the user's own API key and may contain mistakes.
