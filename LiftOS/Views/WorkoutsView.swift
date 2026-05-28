import SwiftData
import SwiftUI

struct WorkoutsView: View {
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]
    @Query(sort: \Routine.updatedAt, order: .reverse) private var routines: [Routine]
    @State private var isStartingWorkout = false
    @State private var routineToStart: Routine?
    @State private var isCreatingRoutine = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Button {
                        isStartingWorkout = true
                    } label: {
                        Label("Start Empty Workout", systemImage: "play.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                    routineActions
                    routinesSection
                    recentHistorySection
                }
                .padding()
            }
            .navigationTitle("Workout")
            .sheet(isPresented: $isStartingWorkout) {
                ActiveWorkoutView()
            }
            .sheet(item: $routineToStart) { routine in
                ActiveWorkoutView(routine: routine)
            }
            .fullScreenCover(isPresented: $isCreatingRoutine) {
                RoutineEditorView()
            }
        }
    }

    private var routineActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Routines")
                .font(.headline)

            HStack(spacing: 12) {
                NavigationLink {
                    SplitsView()
                } label: {
                    Label("Manage", systemImage: "square.grid.2x2")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button {
                    isCreatingRoutine = true
                } label: {
                    Label("New Routine", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(16)
        .background(.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
    }

    private var routinesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("My Routines")
                    .font(.headline)
                Spacer()
                NavigationLink("Manage", destination: SplitsView())
                    .font(.subheadline)
            }

            if routines.isEmpty {
                Text("Create a routine to start from a saved plan.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
            } else {
                ForEach(routines) { routine in
                    RoutineCard(routine: routine) {
                        routineToStart = routine
                    }
                }
            }
        }
    }

    private var recentHistorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Workouts")
                .font(.headline)

            if sessions.isEmpty {
                Text("Saved workouts will appear here after you log them.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
            } else {
                ForEach(sessions.prefix(3)) { session in
                    NavigationLink {
                        WorkoutDetailView(session: session)
                    } label: {
                        WorkoutFeedCard(session: session)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct RoutineCard: View {
    let routine: Routine
    let startRoutine: () -> Void
    @State private var isEditingRoutine = false

    private var exercisePreview: String {
        let exercises = routine.exercises
            .sorted { $0.orderIndex < $1.orderIndex }
            .map(\.exerciseNameSnapshot)
            .prefix(4)

        if exercises.isEmpty {
            return "No exercises planned"
        }

        return exercises.joined(separator: ", ")
    }

    private var setCount: Int {
        routine.exercises.reduce(0) { total, exercise in
            total + exercise.plannedSets.count
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(routine.name)
                        .font(.headline)
                    Text(exercisePreview)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                Menu {
                    Button("Edit Routine") {
                        isEditingRoutine = true
                    }
                    Button("Duplicate") {}
                    Button("Archive", role: .destructive) {}
                } label: {
                    Image(systemName: "ellipsis")
                        .frame(width: 34, height: 34)
                        .background(.white.opacity(0.08), in: Circle())
                }
            }

            HStack(spacing: 12) {
                Label("\(routine.exercises.count) exercises", systemImage: "dumbbell")
                Label("\(setCount) sets", systemImage: "list.number")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Button(action: startRoutine) {
                Label("Start Routine", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
        }
        .padding(16)
        .background(.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
        .fullScreenCover(isPresented: $isEditingRoutine) {
            RoutineEditorView(routine: routine)
        }
    }
}

struct WorkoutFeedCard: View {
    let session: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.title)
                        .font(.headline)
                    Text("\(LiftFormatters.shortDate.string(from: session.date)) · \(LiftFormatters.duration(session.duration))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if session.prCount > 0 {
                    Text("\(session.prCount) PR")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.yellow)
                }
            }

            HStack {
                Label(LiftFormatters.weight(session.displayTotalVolume), systemImage: "scalemass")
                Label("\(session.displayTotalSets) sets", systemImage: "list.number")
                Label("\(session.exercises.count) exercises", systemImage: "dumbbell")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            if !session.exercises.isEmpty {
                Text(session.exercises.sorted { $0.orderIndex < $1.orderIndex }.map(\.exerciseNameSnapshot).prefix(4).joined(separator: ", "))
                    .font(.subheadline)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .background(.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
    }
}
