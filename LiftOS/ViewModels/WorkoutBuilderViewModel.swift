import Foundation
import Observation
import SwiftData

@Observable
final class WorkoutBuilderViewModel {
    var title = "Workout"
    var notes = ""
    var draftExercises: [DraftWorkoutExercise] = []

    private let startedAt = Date()

    init() {}

    init(routine: Routine) {
        title = routine.name
        draftExercises = routine.exercises
            .sorted { $0.orderIndex < $1.orderIndex }
            .map { plannedExercise in
                DraftWorkoutExercise(
                    exerciseNameSnapshot: plannedExercise.exerciseNameSnapshot,
                    orderIndex: plannedExercise.orderIndex,
                    sets: plannedExercise.plannedSets
                        .sorted { $0.setNumber < $1.setNumber }
                        .map { plannedSet in
                            DraftWorkoutSet(
                                setNumber: plannedSet.setNumber,
                                weight: plannedSet.weight,
                                reps: plannedSet.reps,
                                rpe: nil,
                                isWarmup: plannedSet.isWarmup
                            )
                        }
                )
            }
    }

    var canSave: Bool {
        draftExercises.contains { !$0.sets.isEmpty }
    }

    func addExercise(named name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        draftExercises.append(
            DraftWorkoutExercise(
                exerciseNameSnapshot: trimmedName,
                orderIndex: draftExercises.count
            )
        )
    }

    func addSet(to exerciseID: UUID, weightText: String, repsText: String, rpeText: String, isWarmup: Bool) {
        guard
            let exerciseIndex = draftExercises.firstIndex(where: { $0.id == exerciseID }),
            let weight = Double(weightText),
            let reps = Int(repsText),
            reps > 0
        else {
            return
        }

        let rpe = Double(rpeText)
        let setNumber = draftExercises[exerciseIndex].sets.count + 1
        draftExercises[exerciseIndex].sets.append(
            DraftWorkoutSet(
                setNumber: setNumber,
                weight: weight,
                reps: reps,
                rpe: rpe,
                isWarmup: isWarmup
            )
        )
    }

    func removeExercise(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            draftExercises.remove(at: index)
        }
        for index in draftExercises.indices {
            draftExercises[index].orderIndex = index
        }
    }

    func saveWorkout(in modelContext: ModelContext) {
        let session = WorkoutSession(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Workout" : title,
            duration: Date().timeIntervalSince(startedAt),
            notes: notes
        )

        session.exercises = draftExercises.enumerated().map { exerciseIndex, draftExercise in
            let workoutExercise = WorkoutExercise(
                exerciseNameSnapshot: draftExercise.exerciseNameSnapshot,
                orderIndex: exerciseIndex
            )
            workoutExercise.sets = draftExercise.sets.map { draftSet in
                WorkoutSet(
                    setNumber: draftSet.setNumber,
                    weight: draftSet.weight,
                    reps: draftSet.reps,
                    rpe: draftSet.rpe,
                    isWarmup: draftSet.isWarmup
                )
            }
            return workoutExercise
        }
        session.totalVolume = session.displayTotalVolume
        session.totalSets = session.displayTotalSets
        session.prCount = 0

        modelContext.insert(session)
    }
}

struct DraftWorkoutExercise: Identifiable {
    let id = UUID()
    var exerciseNameSnapshot: String
    var orderIndex: Int
    var sets: [DraftWorkoutSet] = []
}

struct DraftWorkoutSet: Identifiable {
    let id = UUID()
    var setNumber: Int
    var weight: Double
    var reps: Int
    var rpe: Double?
    var isWarmup: Bool
}
