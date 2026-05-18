import SwiftData
import SwiftUI

struct ProgressView: View {
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]

    private var exerciseSummaries: [ExerciseProgressSummary] {
        var summaries: [String: ExerciseProgressSummary] = [:]

        for session in sessions {
            for workoutExercise in session.exercises {
                let workingSets = workoutExercise.sets.filter { !$0.isWarmup }
                guard !workingSets.isEmpty else { continue }

                let bestWeight = workingSets.map(\.weight).max() ?? 0
                let totalVolume = workingSets.reduce(0) { total, set in
                    total + (set.weight * Double(set.reps))
                }

                var summary = summaries[workoutExercise.exerciseNameSnapshot] ?? ExerciseProgressSummary(
                    exerciseName: workoutExercise.exerciseNameSnapshot,
                    bestWeight: 0,
                    totalVolume: 0,
                    sessionsLogged: 0
                )
                summary.bestWeight = max(summary.bestWeight, bestWeight)
                summary.totalVolume += totalVolume
                summary.sessionsLogged += 1
                summaries[workoutExercise.exerciseNameSnapshot] = summary
            }
        }

        return summaries.values.sorted { $0.exerciseName < $1.exerciseName }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Workout History") {
                    LabeledContent("Saved Workouts", value: "\(sessions.count)")
                }

                Section("Exercise Progress") {
                    if exerciseSummaries.isEmpty {
                        Text("Log workouts to see progress.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(exerciseSummaries) { summary in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(summary.exerciseName)
                                    .font(.headline)
                                Text("Best weight \(LiftFormatters.weight(summary.bestWeight)) lb · \(summary.sessionsLogged) sessions")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Progress")
        }
    }
}

private struct ExerciseProgressSummary: Identifiable {
    var id: String { exerciseName }
    var exerciseName: String
    var bestWeight: Double
    var totalVolume: Double
    var sessionsLogged: Int
}
