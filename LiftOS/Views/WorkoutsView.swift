import SwiftData
import SwiftUI

struct WorkoutsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]
    @State private var isStartingWorkout = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        isStartingWorkout = true
                    } label: {
                        Label("Start Workout", systemImage: "play.fill")
                    }

                    NavigationLink {
                        ExerciseManagerView()
                    } label: {
                        Label("Manage Exercises", systemImage: "dumbbell")
                    }
                }

                Section("Saved Workouts") {
                    if sessions.isEmpty {
                        Text("No saved workouts yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(sessions) { session in
                            NavigationLink {
                                WorkoutDetailView(session: session)
                            } label: {
                                WorkoutSessionRow(session: session)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Workouts")
            .sheet(isPresented: $isStartingWorkout) {
                ActiveWorkoutView()
            }
        }
    }
}

private struct WorkoutSessionRow: View {
    let session: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(session.title)
                .font(.headline)
            Text("\(LiftFormatters.shortDate.string(from: session.date)) · \(session.exercises.count) exercises · \(LiftFormatters.duration(session.duration))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
