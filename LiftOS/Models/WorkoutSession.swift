import Foundation
import SwiftData

@Model
final class WorkoutSession {
    @Attribute(.unique) var id: UUID
    var title: String
    var date: Date
    var duration: TimeInterval
    var totalVolume: Double
    var totalSets: Int
    var prCount: Int
    @Relationship(deleteRule: .cascade) var exercises: [WorkoutExercise]
    var notes: String

    init(
        id: UUID = UUID(),
        title: String,
        date: Date = .now,
        duration: TimeInterval = 0,
        totalVolume: Double = 0,
        totalSets: Int = 0,
        prCount: Int = 0,
        exercises: [WorkoutExercise] = [],
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.duration = duration
        self.totalVolume = totalVolume
        self.totalSets = totalSets
        self.prCount = prCount
        self.exercises = exercises
        self.notes = notes
    }

    var displayTotalVolume: Double {
        totalVolume > 0 ? totalVolume : calculatedTotalVolume
    }

    var displayTotalSets: Int {
        totalSets > 0 ? totalSets : calculatedTotalSets
    }

    private var calculatedTotalVolume: Double {
        exercises.reduce(0) { sessionTotal, exercise in
            sessionTotal + exercise.sets.filter { !$0.isWarmup }.reduce(0) { setTotal, set in
                setTotal + (set.weight * Double(set.reps))
            }
        }
    }

    private var calculatedTotalSets: Int {
        exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { !$0.isWarmup }.count
        }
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
