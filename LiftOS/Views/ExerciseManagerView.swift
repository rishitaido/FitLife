import SwiftData
import SwiftUI

struct ExerciseManagerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Exercise.name) private var exercises: [Exercise]

    @State private var name = ""
    @State private var category = ""
    @State private var muscleGroup = ""
    @State private var defaultRepMin = "6"
    @State private var defaultRepMax = "10"

    var body: some View {
        List {
            Section("New Exercise") {
                TextField("Name", text: $name)
                TextField("Category", text: $category)
                TextField("Muscle Group", text: $muscleGroup)
                HStack {
                    TextField("Min Reps", text: $defaultRepMin)
                        .keyboardType(.numberPad)
                    TextField("Max Reps", text: $defaultRepMax)
                        .keyboardType(.numberPad)
                }
                Button("Add Exercise", action: addExercise)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            Section("Exercises") {
                if exercises.isEmpty {
                    Text("No exercises yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(exercises) { exercise in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(exercise.name)
                                .font(.headline)
                            Text(exerciseSubtitle(for: exercise))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete(perform: deleteExercises)
                }
            }
        }
        .navigationTitle("Exercises")
    }

    private func addExercise() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let exercise = Exercise(
            name: trimmedName,
            category: category,
            muscleGroup: muscleGroup,
            defaultRepMin: Int(defaultRepMin) ?? 6,
            defaultRepMax: Int(defaultRepMax) ?? 10
        )
        modelContext.insert(exercise)

        name = ""
        category = ""
        muscleGroup = ""
        defaultRepMin = "6"
        defaultRepMax = "10"
    }

    private func deleteExercises(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(exercises[index])
        }
    }

    private func exerciseSubtitle(for exercise: Exercise) -> String {
        let details = [exercise.category, exercise.muscleGroup]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " · ")

        let repRange = "\(exercise.defaultRepMin)-\(exercise.defaultRepMax) reps"
        return details.isEmpty ? repRange : "\(details) · \(repRange)"
    }
}
