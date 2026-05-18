import Foundation
import SwiftData

@Model
final class WorkoutSession {
    @Attribute(.unique) var id: UUID
    var title: String
    var date: Date
    var duration: TimeInterval
    @Relationship(deleteRule: .cascade) var exercises: [WorkoutExercise]
    var notes: String

    init(
        id: UUID = UUID(),
        title: String,
        date: Date = .now,
        duration: TimeInterval = 0,
        exercises: [WorkoutExercise] = [],
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.duration = duration
        self.exercises = exercises
        self.notes = notes
    }
}

@Model
final class WorkoutExercise {
    @Attribute(.unique) var id: UUID
    var exerciseNameSnapshot: String
    @Relationship(deleteRule: .cascade) var sets: [WorkoutSet]
    var orderIndex: Int

    init(
        id: UUID = UUID(),
        exerciseNameSnapshot: String,
        sets: [WorkoutSet] = [],
        orderIndex: Int
    ) {
        self.id = id
        self.exerciseNameSnapshot = exerciseNameSnapshot
        self.sets = sets
        self.orderIndex = orderIndex
    }
}

@Model
final class WorkoutSet {
    @Attribute(.unique) var id: UUID
    var setNumber: Int
    var weight: Double
    var reps: Int
    var rpe: Double?
    var isWarmup: Bool
    var completedAt: Date

    init(
        id: UUID = UUID(),
        setNumber: Int,
        weight: Double,
        reps: Int,
        rpe: Double? = nil,
        isWarmup: Bool = false,
        completedAt: Date = .now
    ) {
        self.id = id
        self.setNumber = setNumber
        self.weight = weight
        self.reps = reps
        self.rpe = rpe
        self.isWarmup = isWarmup
        self.completedAt = completedAt
    }
}
