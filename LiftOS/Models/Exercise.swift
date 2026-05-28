import Foundation
import SwiftData

@Model
final class Exercise {
    @Attribute(.unique) var id: UUID
    var name: String
    var category: String
    var muscleGroup: String
    var primaryMuscle: String
    var secondaryMuscles: [String]
    var equipment: String
    var movementPattern: String
    var thumbnailName: String
    var isCustom: Bool
    var defaultRepMin: Int
    var defaultRepMax: Int
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        category: String = "",
        muscleGroup: String = "",
        primaryMuscle: String = "",
        secondaryMuscles: [String] = [],
        equipment: String = "",
        movementPattern: String = "",
        thumbnailName: String = "",
        isCustom: Bool = true,
        defaultRepMin: Int = 6,
        defaultRepMax: Int = 10,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.muscleGroup = muscleGroup
        self.primaryMuscle = primaryMuscle.isEmpty ? muscleGroup : primaryMuscle
        self.secondaryMuscles = secondaryMuscles
        self.equipment = equipment.isEmpty ? category : equipment
        self.movementPattern = movementPattern
        self.thumbnailName = thumbnailName
        self.isCustom = isCustom
        self.defaultRepMin = defaultRepMin
        self.defaultRepMax = defaultRepMax
        self.createdAt = createdAt
    }
}
