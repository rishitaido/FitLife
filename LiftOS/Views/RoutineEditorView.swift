import SwiftData
import SwiftUI

struct RoutineEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Exercise.name) private var savedExercises: [Exercise]

    private let routine: Routine?
    @State private var routineName: String
    @State private var plannedExercises: [DraftPlannedExercise]
    @State private var isShowingExercisePicker = false
    @State private var validationMessage = ""

    init(routine: Routine? = nil) {
        self.routine = routine
        _routineName = State(initialValue: routine?.name ?? "")
        _plannedExercises = State(initialValue: routine?.exercises.sorted { $0.orderIndex < $1.orderIndex }.map(DraftPlannedExercise.init) ?? [])
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        routineNameField
                        ForEach($plannedExercises) { $exercise in
                            RoutineExerciseBlock(exercise: $exercise) {
                                removeExercise(exercise.id)
                            }
                        }
                        AddExerciseButton {
                            isShowingExercisePicker = true
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(routine == nil ? "Create Routine" : "Edit Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.blue)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(routine == nil ? "Save" : "Update") { saveRoutine() }
                        .fontWeight(.semibold)
                        .foregroundStyle(.blue)
                }
            }
            .sheet(isPresented: $isShowingExercisePicker) {
                ExercisePickerView { addExercise($0) }
            }
            .alert("Routine needs changes", isPresented: Binding(get: { !validationMessage.isEmpty }, set: { if !$0 { validationMessage = "" } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(validationMessage)
            }
        }
    }

    private var routineNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Routine name")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.gray)
                .textCase(.uppercase)
            TextField("push", text: $routineName)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .textInputAutocapitalization(.words)
                .padding(14)
                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private func addExercise(_ exercise: SampleRoutineExercise) {
        plannedExercises.append(DraftPlannedExercise(name: exercise.name, primaryMuscle: exercise.primaryMuscle, equipment: exercise.equipment, movementPattern: exercise.movementPattern, orderIndex: plannedExercises.count, plannedSets: [DraftPlannedSet(setNumber: 1)]))
    }

    private func removeExercise(_ id: UUID) {
        plannedExercises.removeAll { $0.id == id }
        for index in plannedExercises.indices {
            plannedExercises[index].orderIndex = index
        }
    }

    private func saveRoutine() {
        let trimmedName = routineName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { validationMessage = "Name the routine before saving."; return }
        guard !plannedExercises.isEmpty else { validationMessage = "Add at least one exercise."; return }
        guard plannedExercises.allSatisfy({ !$0.plannedSets.isEmpty }) else { validationMessage = "Every exercise needs at least one planned set."; return }
        guard plannedExercises.allSatisfy({ $0.plannedSets.allSatisfy { Double($0.weightText) != nil && Int($0.repsText) != nil } }) else {
            validationMessage = "Each set needs valid lbs and reps."
            return
        }

        let storedRoutine = routine ?? Routine(name: trimmedName)
        storedRoutine.name = trimmedName
        storedRoutine.updatedAt = .now
        storedRoutine.exercises = plannedExercises.enumerated().map { exerciseIndex, draftExercise in
            let plannedExercise = PlannedExercise(exercise: storedExercise(for: draftExercise), exerciseNameSnapshot: draftExercise.name, orderIndex: exerciseIndex, notes: draftExercise.notes, restTimerSeconds: draftExercise.restTimerSeconds)
            plannedExercise.plannedSets = draftExercise.plannedSets.enumerated().map { setIndex, draftSet in
                PlannedSet(setNumber: setIndex + 1, weight: Double(draftSet.weightText) ?? 0, reps: Int(draftSet.repsText) ?? 0, isWarmup: draftSet.isWarmup)
            }
            return plannedExercise
        }
        if routine == nil { modelContext.insert(storedRoutine) }
        dismiss()
    }

    private func storedExercise(for draftExercise: DraftPlannedExercise) -> Exercise {
        if let existing = savedExercises.first(where: { $0.name == draftExercise.name }) { return existing }
        let exercise = Exercise(name: draftExercise.name, category: draftExercise.equipment, muscleGroup: draftExercise.primaryMuscle, primaryMuscle: draftExercise.primaryMuscle, equipment: draftExercise.equipment, movementPattern: draftExercise.movementPattern, isCustom: false)
        modelContext.insert(exercise)
        return exercise
    }
}

struct RoutineExerciseBlock: View {
    @Binding var exercise: DraftPlannedExercise
    let removeExercise: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 44, height: 44)
                    .overlay { Image(systemName: "figure.strengthtraining.traditional").foregroundStyle(.gray) }
                VStack(alignment: .leading, spacing: 6) {
                    Text(exercise.name)
                        .font(.headline)
                        .foregroundStyle(.blue)
                    TextField("Add routine notes here", text: $exercise.notes, axis: .vertical)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .lineLimit(1...3)
                    Label("Rest Timer: \(exercise.restTimerSeconds == nil ? "OFF" : "\(exercise.restTimerSeconds ?? 0)s")", systemImage: "timer")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
                Spacer()
                Menu {
                    Button(role: .destructive, action: removeExercise) { Label("Remove Exercise", systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis")
                        .frame(width: 34, height: 34)
                        .foregroundStyle(.white)
                }
            }

            HStack {
                Text("SET").frame(width: 52, alignment: .leading)
                Text("LBS").frame(maxWidth: .infinity, alignment: .leading)
                Text("REPS").frame(maxWidth: .infinity, alignment: .leading)
                Text("").frame(width: 34)
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.gray)

            ForEach($exercise.plannedSets) { $set in
                PlannedSetRow(set: $set) { removeSet(set.id) }
            }

            Button { addSet() } label: {
                Label("Add Set", systemImage: "plus")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
        }
        .padding(14)
        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))
    }

    private func addSet() {
        exercise.plannedSets.append(DraftPlannedSet(setNumber: exercise.plannedSets.count + 1))
    }

    private func removeSet(_ id: UUID) {
        exercise.plannedSets.removeAll { $0.id == id }
        for index in exercise.plannedSets.indices {
            exercise.plannedSets[index].setNumber = index + 1
        }
    }
}

struct PlannedSetRow: View {
    @Binding var set: DraftPlannedSet
    let removeSet: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button { set.isWarmup.toggle() } label: {
                Text(set.isWarmup ? "W" : "\(set.setNumber)")
                    .font(.subheadline.weight(.semibold))
                    .frame(width: 42, height: 38)
                    .background(set.isWarmup ? Color.orange.opacity(0.22) : Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                    .foregroundStyle(set.isWarmup ? .orange : .white)
            }
            TextField("0", text: $set.weightText)
                .keyboardType(.decimalPad)
                .foregroundStyle(.white)
                .padding(10)
                .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 8))
            TextField("0", text: $set.repsText)
                .keyboardType(.numberPad)
                .foregroundStyle(.white)
                .padding(10)
                .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 8))
            Button(role: .destructive, action: removeSet) {
                Image(systemName: "trash").frame(width: 34, height: 34)
            }
            .foregroundStyle(.gray)
        }
    }
}

struct AddExerciseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Add Exercise", systemImage: "plus")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
        }
        .buttonStyle(.borderedProminent)
        .tint(.blue)
    }
}

struct ExercisePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedMuscle = "All"
    @State private var selectedEquipment = "All"
    let onSelect: (SampleRoutineExercise) -> Void

    private var muscles: [String] { ["All"] + Array(Set(SampleRoutineExercise.library.map(\.primaryMuscle))).sorted() }
    private var equipment: [String] { ["All"] + Array(Set(SampleRoutineExercise.library.map(\.equipment))).sorted() }
    private var filteredExercises: [SampleRoutineExercise] {
        SampleRoutineExercise.library.filter { exercise in
            (searchText.isEmpty || exercise.name.localizedCaseInsensitiveContains(searchText)) &&
            (selectedMuscle == "All" || exercise.primaryMuscle == selectedMuscle) &&
            (selectedEquipment == "All" || exercise.equipment == selectedEquipment)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Muscle", selection: $selectedMuscle) { ForEach(muscles, id: \.self, content: Text.init) }
                    Picker("Equipment", selection: $selectedEquipment) { ForEach(equipment, id: \.self, content: Text.init) }
                }
                Section("Exercises") {
                    ForEach(filteredExercises) { exercise in
                        Button {
                            onSelect(exercise)
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(Color.white.opacity(0.1))
                                    .frame(width: 38, height: 38)
                                    .overlay { Image(systemName: "dumbbell").foregroundStyle(.gray) }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(exercise.name).foregroundStyle(.primary)
                                    Text("\(exercise.primaryMuscle) · \(exercise.equipment)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Exercise")
            .searchable(text: $searchText, prompt: "Search exercises")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
        }
    }
}

struct DraftPlannedExercise: Identifiable {
    let id: UUID
    var name: String
    var primaryMuscle: String
    var equipment: String
    var movementPattern: String
    var orderIndex: Int
    var notes: String
    var restTimerSeconds: Int?
    var plannedSets: [DraftPlannedSet]

    init(id: UUID = UUID(), name: String, primaryMuscle: String = "", equipment: String = "", movementPattern: String = "", orderIndex: Int, notes: String = "", restTimerSeconds: Int? = nil, plannedSets: [DraftPlannedSet] = []) {
        self.id = id
        self.name = name
        self.primaryMuscle = primaryMuscle
        self.equipment = equipment
        self.movementPattern = movementPattern
        self.orderIndex = orderIndex
        self.notes = notes
        self.restTimerSeconds = restTimerSeconds
        self.plannedSets = plannedSets
    }

    init(plannedExercise: PlannedExercise) {
        id = plannedExercise.id
        name = plannedExercise.exerciseNameSnapshot
        primaryMuscle = plannedExercise.exercise?.primaryMuscle ?? ""
        equipment = plannedExercise.exercise?.equipment ?? ""
        movementPattern = plannedExercise.exercise?.movementPattern ?? ""
        orderIndex = plannedExercise.orderIndex
        notes = plannedExercise.notes
        restTimerSeconds = plannedExercise.restTimerSeconds
        plannedSets = plannedExercise.plannedSets.sorted { $0.setNumber < $1.setNumber }.map(DraftPlannedSet.init)
    }
}

struct DraftPlannedSet: Identifiable {
    let id: UUID
    var setNumber: Int
    var weightText: String
    var repsText: String
    var isWarmup: Bool

    init(id: UUID = UUID(), setNumber: Int, weightText: String = "", repsText: String = "", isWarmup: Bool = false) {
        self.id = id
        self.setNumber = setNumber
        self.weightText = weightText
        self.repsText = repsText
        self.isWarmup = isWarmup
    }

    init(plannedSet: PlannedSet) {
        id = plannedSet.id
        setNumber = plannedSet.setNumber
        weightText = plannedSet.weight.formatted(.number.precision(.fractionLength(0...1)))
        repsText = "\(plannedSet.reps)"
        isWarmup = plannedSet.isWarmup
    }
}

struct SampleRoutineExercise: Identifiable {
    let id = UUID()
    let name: String
    let primaryMuscle: String
    let equipment: String
    let movementPattern: String

    static let library = [
        SampleRoutineExercise(name: "Butterfly (Pec Deck)", primaryMuscle: "Chest", equipment: "Machine", movementPattern: "Fly"),
        SampleRoutineExercise(name: "Incline Chest Press (Machine)", primaryMuscle: "Chest", equipment: "Machine", movementPattern: "Press"),
        SampleRoutineExercise(name: "Shoulder Press (Machine)", primaryMuscle: "Shoulders", equipment: "Machine", movementPattern: "Press"),
        SampleRoutineExercise(name: "Lat Pulldown (Cable)", primaryMuscle: "Back", equipment: "Cable", movementPattern: "Pull"),
        SampleRoutineExercise(name: "Seated Row (Machine)", primaryMuscle: "Back", equipment: "Machine", movementPattern: "Row"),
        SampleRoutineExercise(name: "Leg Press (Machine)", primaryMuscle: "Legs", equipment: "Machine", movementPattern: "Squat"),
        SampleRoutineExercise(name: "Leg Extension", primaryMuscle: "Quads", equipment: "Machine", movementPattern: "Extension"),
        SampleRoutineExercise(name: "Seated Leg Curl", primaryMuscle: "Hamstrings", equipment: "Machine", movementPattern: "Curl"),
        SampleRoutineExercise(name: "Crunch (Machine)", primaryMuscle: "Abs", equipment: "Machine", movementPattern: "Core")
    ]
}
