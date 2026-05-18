import Foundation

struct ProgressionSuggestion: Identifiable {
    let id = UUID()
    let exerciseName: String
    let recommendationType: RecommendationType
    let suggestedWeight: Double?
    let suggestedRepTarget: Int?
    let explanation: String
}

enum RecommendationType: String {
    case increaseWeight
    case repeatWeight
    case addReps
    case deload
    case insufficientData
}
