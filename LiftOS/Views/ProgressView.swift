import SwiftData
import SwiftUI

struct ProgressView: View {
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]

    private var recentSessions: [WorkoutSession] {
        sessions.filter { $0.date >= startOfLast30Days }
    }

    private var previousSessions: [WorkoutSession] {
        sessions.filter { $0.date < startOfLast30Days && $0.date >= startOfPrevious30Days }
    }

    private var totalDuration: TimeInterval {
        recentSessions.reduce(0) { $0 + $1.duration }
    }

    private var previousDuration: TimeInterval {
        previousSessions.reduce(0) { $0 + $1.duration }
    }

    private var totalVolume: Double {
        recentSessions.reduce(0) { $0 + $1.displayTotalVolume }
    }

    private var durationTrend: String {
        guard previousDuration > 0 else { return "No previous 30-day baseline" }
        let change = ((totalDuration - previousDuration) / previousDuration) * 100
        return "\(change >= 0 ? "+" : "")\(Int(change))% vs previous 30 days"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    activityCalendar
                    activitySummary
                    strainPerformance
                    cardioLoad
                    strengthSection
                    strengthProgression
                }
                .padding()
            }
            .navigationTitle("Fitness")
        }
    }

    private var activityCalendar: some View {
        FitnessCard(title: "Activity Calendar") {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 10), spacing: 6) {
                ForEach(calendarDays) { day in
                    RoundedRectangle(cornerRadius: 5)
                        .fill(color(for: day.activityCount))
                        .frame(height: 24)
                        .overlay {
                            Text("\(Calendar.current.component(.day, from: day.date))")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(day.activityCount == 0 ? .secondary : .white)
                        }
                }
            }
        }
    }

    private var activitySummary: some View {
        FitnessCard(title: "Activity Summary") {
            HStack {
                StatBlock(title: "Last 30 Days", value: LiftFormatters.duration(totalDuration))
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(durationTrend)
                        .font(.subheadline.weight(.semibold))
                    Text("\(recentSessions.count) logged workouts")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var strainPerformance: some View {
        FitnessCard(title: "Strain Performance") {
            HStack(alignment: .top) {
                StatBlock(title: "Average Strain", value: "72")
                Spacer()
                TrendPlaceholder(status: "Above target")
            }
        }
    }

    private var cardioLoad: some View {
        FitnessCard(title: "Cardio Load") {
            HStack {
                StatBlock(title: "Load Score", value: "41")
                Spacer()
                Text("Maintaining")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.green)
            }
        }
    }

    private var strengthSection: some View {
        FitnessCard(title: "Strength") {
            VStack(alignment: .leading, spacing: 14) {
                StatBlock(title: "Total Lift Volume", value: "\(LiftFormatters.weight(totalVolume)) lb")

                ForEach(muscleGroups) { group in
                    HStack {
                        Text(group.name)
                            .font(.subheadline)
                        Spacer()
                        Text(group.volume)
                            .font(.subheadline.weight(.semibold))
                    }
                    .padding(.vertical, 3)
                }
            }
        }
    }

    private var strengthProgression: some View {
        FitnessCard(title: "Strength Progression") {
            VStack(alignment: .leading, spacing: 12) {
                if exerciseSummaries.isEmpty {
                    Text("Log workouts to see best lifts, PRs, and stalling trends.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(exerciseSummaries.prefix(5)) { summary in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(summary.exerciseName)
                                    .font(.subheadline.weight(.semibold))
                                Text("\(summary.sessionsLogged) sessions · improving")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(LiftFormatters.weight(summary.bestWeight)) lb")
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                }
            }
        }
    }

    private var startOfLast30Days: Date {
        Calendar.current.date(byAdding: .day, value: -29, to: Calendar.current.startOfDay(for: .now)) ?? .now
    }

    private var startOfPrevious30Days: Date {
        Calendar.current.date(byAdding: .day, value: -30, to: startOfLast30Days) ?? .now
    }

    private var last30Days: [Date] {
        (0..<30).compactMap {
            Calendar.current.date(byAdding: .day, value: $0, to: startOfLast30Days)
        }
    }

    private var calendarDays: [CalendarDay] {
        last30Days.map { day in
            CalendarDay(date: day, activityCount: activityCount(on: day))
        }
    }

    private var muscleGroups: [MuscleGroupVolume] {
        [
            MuscleGroupVolume(name: "Chest", volume: "Placeholder"),
            MuscleGroupVolume(name: "Back", volume: "Placeholder"),
            MuscleGroupVolume(name: "Legs", volume: "Placeholder"),
            MuscleGroupVolume(name: "Arms", volume: "Placeholder"),
            MuscleGroupVolume(name: "Shoulders", volume: "Placeholder"),
            MuscleGroupVolume(name: "Core", volume: "Placeholder")
        ]
    }

    private var exerciseSummaries: [ExerciseProgressSummary] {
        var summaries: [String: ExerciseProgressSummary] = [:]

        for session in recentSessions {
            for workoutExercise in session.exercises {
                let workingSets = workoutExercise.sets.filter { !$0.isWarmup }
                guard !workingSets.isEmpty else { continue }

                let bestWeight = workingSets.map(\.weight).max() ?? 0
                var summary = summaries[workoutExercise.exerciseNameSnapshot] ?? ExerciseProgressSummary(
                    exerciseName: workoutExercise.exerciseNameSnapshot,
                    bestWeight: 0,
                    sessionsLogged: 0
                )
                summary.bestWeight = max(summary.bestWeight, bestWeight)
                summary.sessionsLogged += 1
                summaries[workoutExercise.exerciseNameSnapshot] = summary
            }
        }

        return summaries.values.sorted { $0.bestWeight > $1.bestWeight }
    }

    private func activityCount(on day: Date) -> Int {
        sessions.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }.count
    }

    private func color(for count: Int) -> Color {
        switch count {
        case 0: .white.opacity(0.08)
        case 1: .green.opacity(0.45)
        case 2: .green.opacity(0.7)
        default: .green
        }
    }
}

private struct FitnessCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content
        }
        .padding(16)
        .background(.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
    }
}

private struct StatBlock: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title3.weight(.semibold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private struct TrendPlaceholder: View {
    let status: String

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            Text(status)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.green)
            HStack(alignment: .bottom, spacing: 4) {
                ForEach([12, 18, 14, 22, 19, 26, 24], id: \.self) { height in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(.green.opacity(0.65))
                        .frame(width: 8, height: CGFloat(height))
                }
            }
        }
    }
}

private struct MuscleGroupVolume: Identifiable {
    let id = UUID()
    let name: String
    let volume: String
}

private struct CalendarDay: Identifiable {
    var id: Date { date }
    let date: Date
    let activityCount: Int
}

private struct ExerciseProgressSummary: Identifiable {
    var id: String { exerciseName }
    var exerciseName: String
    var bestWeight: Double
    var sessionsLogged: Int
}
