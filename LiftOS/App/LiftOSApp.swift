import SwiftData
import SwiftUI

@main
struct LiftOSApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Exercise.self,
            TrainingSplit.self,
            SplitDay.self,
            WorkoutSession.self,
            WorkoutExercise.self,
            WorkoutSet.self,
            UserGoal.self,
            DailyHealthSnapshot.self,
            TimelineEvent.self,
            Routine.self,
            PlannedExercise.self,
            PlannedSet.self
        ])
    }
}
