import SwiftData
import SwiftUI

struct DashboardView: View {
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]
    @Query(filter: #Predicate<TrainingSplit> { $0.isActive }) private var activeSplits: [TrainingSplit]

    private var weeklyWorkoutCount: Int {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? .now
        return sessions.filter { $0.date >= weekAgo }.count
    }

    var body: some View {
        NavigationStack {
            List {
                Section("This Week") {
                    LabeledContent("Workouts Completed", value: "\(weeklyWorkoutCount)")
                }

                Section("Current Split") {
                    if let split = activeSplits.first {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(split.name)
                                .font(.headline)
                            Text("\(split.days.count) training days")
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text("No active split yet")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Last Workout") {
                    if let lastWorkout = sessions.first {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(lastWorkout.title)
                                .font(.headline)
                            Text(LiftFormatters.shortDate.string(from: lastWorkout.date))
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text("No workouts saved yet")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Dashboard")
        }
    }
}
