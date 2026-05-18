import Foundation
import SwiftData

@Model
final class TrainingSplit {
    @Attribute(.unique) var id: UUID
    var name: String
    @Relationship(deleteRule: .cascade) var days: [SplitDay]
    var createdAt: Date
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String,
        days: [SplitDay] = [],
        createdAt: Date = .now,
        isActive: Bool = false
    ) {
        self.id = id
        self.name = name
        self.days = days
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
