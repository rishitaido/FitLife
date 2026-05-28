import Foundation
import SwiftData

@Model
final class TrainingSplit {
    @Attribute(.unique) var id: UUID
    var name: String
    @Relationship(deleteRule: .cascade) var days: [SplitDay]
    @Relationship(deleteRule: .cascade) var routines: [Routine]
    var createdAt: Date
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String,
        days: [SplitDay] = [],
        routines: [Routine] = [],
        createdAt: Date = .now,
        isActive: Bool = false
    ) {
        self.id = id
        self.name = name
        self.days = days
        self.routines = routines
        self.createdAt = createdAt
        self.isActive = isActive
    }
}

@Model
final class SplitDay {
    @Attribute(.unique) var id: UUID
    var name: String
    var orderIndex: Int
    var plannedExercises: [String]

    init(
        id: UUID = UUID(),
        name: String,
        orderIndex: Int,
        plannedExercises: [String] = []
    ) {
        self.id = id
        self.name = name
        self.orderIndex = orderIndex
        self.plannedExercises = plannedExercises
    }
}

@Model
final class PlannedExercise {
    @Attribute(.unique) var id: UUID
    var exercise: Exercise?
    var exerciseNameSnapshot: String
    var orderIndex: Int
    var notes: String
    var restTimerSeconds: Int?
    @Relationship(deleteRule: .cascade) var plannedSets: [PlannedSet]

    init(
        id: UUID = UUID(),
        exercise: Exercise? = nil,
        exerciseNameSnapshot: String,
        orderIndex: Int,
        notes: String = "",
        restTimerSeconds: Int? = nil,
        plannedSets: [PlannedSet] = []
    ) {
        self.id = id
        self.exercise = exercise
        self.exerciseNameSnapshot = exerciseNameSnapshot
        self.orderIndex = orderIndex
        self.notes = notes
        self.restTimerSeconds = restTimerSeconds
        self.plannedSets = plannedSets
    }
}

@Model
final class PlannedSet {
    @Attribute(.unique) var id: UUID
    var setNumber: Int
    var weight: Double
    var reps: Int
    var isWarmup: Bool

    init(
        id: UUID = UUID(),
        setNumber: Int,
        weight: Double = 0,
        reps: Int = 0,
        isWarmup: Bool = false
    ) {
        self.id = id
        self.setNumber = setNumber
        self.weight = weight
        self.reps = reps
        self.isWarmup = isWarmup
    }
}
