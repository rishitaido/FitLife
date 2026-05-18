import Foundation
import Observation
import SwiftData

@Observable
final class SplitEditorViewModel {
    var name = ""
    var dayNamesText = "Push\nPull\nLegs"

    func saveSplit(in modelContext: ModelContext) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let dayNames = dayNamesText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let split = TrainingSplit(name: trimmedName)
        split.days = dayNames.enumerated().map { index, dayName in
            SplitDay(name: dayName, orderIndex: index)
        }

        modelContext.insert(split)
    }
}
