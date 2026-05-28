import Foundation
import SwiftData

enum GoalType: String, CaseIterable, Codable {
    case cut
    case bulk
    case maintain

    var displayName: String {
        switch self {
        case .cut: "Cut"
        case .bulk: "Bulk"
        case .maintain: "Maintain"
        }
    }
}

@Model
final class UserGoal {
    @Attribute(.unique) var id: UUID
    var goalTypeRaw: String
    var calorieTarget: Int
    var proteinTarget: Int
    var stepTarget: Int
    var sleepTarget: TimeInterval
    var weeklyWeightRateTarget: Double
    var createdAt: Date

    var goalType: GoalType {
        get { GoalType(rawValue: goalTypeRaw) ?? .maintain }
        set { goalTypeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        goalType: GoalType = .maintain,
        calorieTarget: Int = 2400,
        proteinTarget: Int = 180,
        stepTarget: Int = 8000,
        sleepTarget: TimeInterval = 8 * 60 * 60,
        weeklyWeightRateTarget: Double = 0,
        createdAt: Date = .now
    ) {
        self.id = id
        self.goalTypeRaw = goalType.rawValue
        self.calorieTarget = calorieTarget
        self.proteinTarget = proteinTarget
        self.stepTarget = stepTarget
        self.sleepTarget = sleepTarget
        self.weeklyWeightRateTarget = weeklyWeightRateTarget
        self.createdAt = createdAt
    }
}

@Model
final class DailyHealthSnapshot {
    @Attribute(.unique) var id: UUID
    var date: Date
    var strainScore: Double
    var recoveryScore: Double
    var sleepScore: Double
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
    var steps: Int
    var activeEnergy: Double
    var restingHeartRate: Double
    var hrv: Double
    var respiratoryRate: Double
    var spo2: Double
    var bodyTemperature: Double
    var bodyWeight: Double

    init(
        id: UUID = UUID(),
        date: Date = .now,
        strainScore: Double = 0,
        recoveryScore: Double = 0,
        sleepScore: Double = 0,
        calories: Int = 0,
        protein: Double = 0,
        carbs: Double = 0,
        fat: Double = 0,
        steps: Int = 0,
        activeEnergy: Double = 0,
        restingHeartRate: Double = 0,
        hrv: Double = 0,
        respiratoryRate: Double = 0,
        spo2: Double = 0,
        bodyTemperature: Double = 0,
        bodyWeight: Double = 0
    ) {
        self.id = id
        self.date = date
        self.strainScore = strainScore
        self.recoveryScore = recoveryScore
        self.sleepScore = sleepScore
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.steps = steps
        self.activeEnergy = activeEnergy
        self.restingHeartRate = restingHeartRate
        self.hrv = hrv
        self.respiratoryRate = respiratoryRate
        self.spo2 = spo2
        self.bodyTemperature = bodyTemperature
        self.bodyWeight = bodyWeight
    }
}

enum TimelineEventType: String, CaseIterable, Codable {
    case sleep
    case strengthWorkout
    case cardio
    case nutrition
    case weighIn
    case recovery

    var displayName: String {
        switch self {
        case .sleep: "Sleep"
        case .strengthWorkout: "Strength"
        case .cardio: "Cardio"
        case .nutrition: "Nutrition"
        case .weighIn: "Weigh-in"
        case .recovery: "Recovery"
        }
    }
}

@Model
final class TimelineEvent {
    @Attribute(.unique) var id: UUID
    var date: Date
    var typeRaw: String
    var title: String
    var subtitle: String
    var value: Double?

    var type: TimelineEventType {
        get { TimelineEventType(rawValue: typeRaw) ?? .recovery }
        set { typeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        date: Date = .now,
        type: TimelineEventType,
        title: String,
        subtitle: String,
        value: Double? = nil
    ) {
        self.id = id
        self.date = date
        self.typeRaw = type.rawValue
        self.title = title
        self.subtitle = subtitle
        self.value = value
    }
}

@Model
final class Routine {
    @Attribute(.unique) var id: UUID
    var name: String
    @Relationship(deleteRule: .cascade) var exercises: [PlannedExercise]
    var createdAt: Date
    var updatedAt: Date
    var orderIndex: Int

    init(
        id: UUID = UUID(),
        name: String,
        exercises: [PlannedExercise] = [],
        createdAt: Date = .now,
        updatedAt: Date = .now,
        orderIndex: Int = 0
    ) {
        self.id = id
        self.name = name
        self.exercises = exercises
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.orderIndex = orderIndex
    }
}
