import SwiftUI

struct GoalsView: View {
    private let goalTypes = ["Cut", "Bulk", "Maintain"]

    @AppStorage("goalType") private var goalType = "Maintain"
    @AppStorage("targetWeight") private var targetWeight = ""
    @AppStorage("calorieTarget") private var calorieTarget = ""
    @AppStorage("proteinTarget") private var proteinTarget = ""
    @AppStorage("stepTarget") private var stepTarget = ""
    @AppStorage("weeklyWorkoutTarget") private var weeklyWorkoutTarget = "4"
    @AppStorage("sleepTarget") private var sleepTarget = "8"

    var body: some View {
        NavigationStack {
            Form {
                Section("Goal") {
                    Picker("Goal Type", selection: $goalType) {
                        ForEach(goalTypes, id: \.self) { goal in
                            Text(goal)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(goalGuidance)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Targets") {
                    TextField("Target Weight", text: $targetWeight)
                        .keyboardType(.decimalPad)
                    TextField("Daily Calories", text: $calorieTarget)
                        .keyboardType(.numberPad)
                    TextField("Daily Protein", text: $proteinTarget)
                        .keyboardType(.numberPad)
                    TextField("Daily Steps", text: $stepTarget)
                        .keyboardType(.numberPad)
                    TextField("Workouts Per Week", text: $weeklyWorkoutTarget)
                        .keyboardType(.numberPad)
                    TextField("Sleep Hours", text: $sleepTarget)
                        .keyboardType(.decimalPad)
                }

                Section("Nutrition") {
                    Text("Food will not be logged here. Nutrition totals should come from Apple Health after HealthKit is implemented.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Goals")
        }
    }

    private var goalGuidance: String {
        switch goalType {
        case "Cut":
            return "Aim to lose about 0.5-1.0 lb per week."
        case "Bulk":
            return "Aim to gain about 0.25-0.5 lb per week."
        default:
            return "Keep body weight stable while progressing in training."
        }
    }
}

#Preview {
    GoalsView()
}
