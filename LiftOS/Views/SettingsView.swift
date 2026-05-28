import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("HealthKit") {
                    LabeledContent("Permission Status", value: "Not requested")
                    Text("HealthKit read permissions will be added after the workout logger and dashboard are stable.")
                        .foregroundStyle(.secondary)
                }

                Section("Data") {
                    LabeledContent("Storage", value: "Local")
                    Text("No backend, cloud sync, social features, subscriptions, or manual calorie logging are planned for MVP.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
