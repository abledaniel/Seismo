import SwiftUI
struct SettingsView: View {
    @AppStorage("defaultRegion") private var defaultRegion = CaliforniaRegion.all
    @AppStorage("appearance") private var appearance = AppearanceMode.system
    @AppStorage("geminiAPIKey") private var apiKey = ""
    var body: some View {
        NavigationStack {
            Form {
                Section("Preferences") {
                    EnumPicker(title: "Default map region", selection: $defaultRegion)
                    EnumPicker(title: "Appearance", selection: $appearance).pickerStyle(.segmented)
                }
                Section {
                    SecureField("Paste your Gemini API key", text: $apiKey)
                } header: {
                    Text("AI Explanations")
                } footer: {
                    Text("Saved on this device only. It is never part of the source code or GitHub repo.")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
