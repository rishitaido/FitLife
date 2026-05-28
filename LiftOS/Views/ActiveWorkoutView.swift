import SwiftData
import SwiftUI

struct ActiveWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Exercise.name) private var exercises: [Exercise]

    @State private var viewModel = WorkoutBuilderViewModel()
    @State private var selectedExerciseName = ""
    @State private var exerciseForSet: DraftWorkoutExercise?

    init(routine: Routine? = nil) {
        if let routine {
            _viewModel = State(initialValue: WorkoutBuilderViewModel(routine: routine))
        } else {
            _viewModel = State(initialValue: WorkoutBuilderViewModel())
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Workout") {
                    TextField("Title", text: $viewModel.title)
                    TextField("Notes", text: $viewModel.notes, axis: .vertical)
                }

                Section("Add Exercise") {
                    if exercises.isEmpty {
                        Text("Create exercises from Workouts > Manage Exercises first.")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Exercise", selection: $selectedExerciseName) {
                            Text("Choose").tag("")
                            ForEach(exercises) { exercise in
                                Text(exercise.name).tag(exercise.name)
                            }
                        }

                        Button("Add Exercise") {
                            viewModel.addExercise(named: selectedExerciseName)
                            selectedExerciseName = ""
                        }
                        .disabled(selectedExerciseName.isEmpty)
                    }
                }

                Section("Exercises") {
                    if viewModel.draftExercises.isEmpty {
                        Text("Add an exercise to start logging sets.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.draftExercises) { exercise in
                            DraftExerciseCard(exercise: exercise) {
                                exerciseForSet = exercise
                            }
                        }
                        .onDelete(perform: viewModel.removeExercise)
                    }
                }
            }
            .navigationTitle("Start Workout")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save Workout") {
                        viewModel.saveWorkout(in: modelContext)
                        dismiss()
                    }
                    .disabled(!viewModel.canSave)
                }
            }
            .sheet(item: $exerciseForSet) { exercise in
                AddSetView(exerciseName: exercise.exerciseNameSnapshot) { weightText, repsText, rpeText, isWarmup in
                    viewModel.addSet(
                        to: exercise.id,
                        weightText: weightText,
                        repsText: repsText,
                        rpeText: rpeText,
                        isWarmup: isWarmup
                    )
                }
            }
        }
    }
}

private struct DraftExerciseCard: View {
    let exercise: DraftWorkoutExercise
    let addSet: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(exercise.exerciseNameSnapshot)
                    .font(.headline)
                Spacer()
                Button("Add Set", action: addSet)
                    .buttonStyle(.bordered)
            }

            if exercise.sets.isEmpty {
                Text("No sets yet")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(exercise.sets) { set in
                    HStack {
                        Text("Set \(set.setNumber)")
                        Spacer()
                        Text("\(LiftFormatters.weight(set.weight)) lb x \(set.reps)")
                        if let rpe = set.rpe {
                            Text("RPE \(LiftFormatters.weight(rpe))")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .font(.subheadline)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

private struct AddSetView: View {
    @Environment(\.dismiss) private var dismiss

    let exerciseName: String
    let onSave: (String, String, String, Bool) -> Void

    @State private var weight = ""
    @State private var reps = ""
    @State private var rpe = ""
    @State private var isWarmup = false

    var body: some View {
        NavigationStack {
            Form {
                Section(exerciseName) {
                    TextField("Weight", text: $weight)
                        .keyboardType(.decimalPad)
                    TextField("Reps", text: $reps)
                        .keyboardType(.numberPad)
                    TextField("RPE Optional", text: $rpe)
                        .keyboardType(.decimalPad)
                    Toggle("Warmup Set", isOn: $isWarmup)
                }
            }
            .navigationTitle("Add Set")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add Set") {
                        onSave(weight, reps, rpe, isWarmup)
                        dismiss()
                    }
                    .disabled(Double(weight) == nil || Int(reps) == nil)
                }
            }
        }
    }
}
