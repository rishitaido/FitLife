import Foundation
import SwiftData

@Model
final class Exercise {
    @Attribute(.unique) var id: UUID
    var name: String
    var category: String
    var muscleGroup: String
    var defaultRepMin: Int
    var defaultRepMax: Int
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        category: String = "",
        muscleGroup: String = "",
        defaultRepMin: Int = 6,
        defaultRepMax: Int = 10,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.muscleGroup = muscleGroup
        self.defaultRepMin = defaultRepMin
        self.defaultRepMax = defaultRepMax
        self.createdAt = createdAt
    }
}
