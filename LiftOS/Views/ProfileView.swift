import SwiftData
import SwiftUI

struct ProfileView: View {
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]

    private var weeklySessions: [WorkoutSession] {
        sessions.filter { $0.date >= startOfWeek }
    }

    private var weeklyDuration: TimeInterval {
        weeklySessions.reduce(0) { $0 + $1.duration }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    userHeader
                    weeklyTimeline
                    dashboardButtons
                    loggedWorkoutsFeed
                }
                .padding()
            }
            .navigationTitle("Profile")
        }
    }

    private var userHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Circle()
                    .fill(.blue.opacity(0.22))
                    .frame(width: 72, height: 72)
                    .overlay {
                        Text("R")
                            .font(.title.weight(.bold))
                    }

                VStack(alignment: .leading, spacing: 6) {
                    Text("rishi")
                        .font(.title2.weight(.semibold))
                    Text("Local workout profile")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                NavigationLink {
                    SettingsView()
                } label: {
                    Image(systemName: "gearshape")
                        .frame(width: 38, height: 38)
                        .background(.white.opacity(0.08), in: Circle())
                }
            }

            HStack {
                ProfileStat(title: "Total Workouts", value: "\(sessions.count)")
                ProfileStat(title: "This Week", value: LiftFormatters.duration(weeklyDuration))
            }
        }
        .padding(16)
        .background(.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
    }

    private var weeklyTimeline: some View {
        ProfileCard(title: "This Week") {
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(daysInCurrentWeek, id: \.self) { day in
                    let duration = duration(on: day)
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(duration > 0 ? .green : .white.opacity(0.08))
                            .frame(height: barHeight(for: duration))
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 112)
        }
    }

    private var dashboardButtons: some View {
        ProfileCard(title: "Dashboard") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                NavigationLink(destination: PlaceholderDashboardScreen(title: "Statistics")) {
                    DashboardShortcut(title: "Statistics", icon: "chart.xyaxis.line")
                }
                NavigationLink(destination: ExerciseManagerView()) {
                    DashboardShortcut(title: "Exercises", icon: "dumbbell")
                }
                NavigationLink(destination: PlaceholderDashboardScreen(title: "Measures")) {
                    DashboardShortcut(title: "Measures", icon: "scalemass")
                }
                NavigationLink(destination: PlaceholderDashboardScreen(title: "Calendar")) {
                    DashboardShortcut(title: "Calendar", icon: "calendar")
                }
            }
        }
    }

    private var loggedWorkoutsFeed: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Logged Workouts")
                .font(.headline)

            if sessions.isEmpty {
                Text("Completed workouts will appear here after you save them.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.gray.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
            } else {
                ForEach(sessions) { session in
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

    private var startOfWeek: Date {
        let interval = Calendar.current.dateInterval(of: .weekOfYear, for: .now)
        return interval?.start ?? Calendar.current.startOfDay(for: .now)
    }

    private var daysInCurrentWeek: [Date] {
        (0..<7).compactMap {
            Calendar.current.date(byAdding: .day, value: $0, to: startOfWeek)
        }
    }

    private func duration(on day: Date) -> TimeInterval {
        sessions
            .filter { Calendar.current.isDate($0.date, inSameDayAs: day) }
            .reduce(0) { $0 + $1.duration }
    }

    private func barHeight(for duration: TimeInterval) -> CGFloat {
        guard duration > 0 else { return 14 }
        let minutes = CGFloat(duration / 60)
        return min(max(minutes * 1.2, 22), 82)
    }
}

private struct ProfileCard<Content: View>: View {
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

private struct ProfileStat: View {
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct DashboardShortcut: View {
    let title: String
    let icon: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 28, height: 28)
            Text(title)
                .font(.subheadline.weight(.semibold))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct PlaceholderDashboardScreen: View {
    let title: String

    var body: some View {
        List {
            Text("This section is a placeholder for the MVP.")
                .foregroundStyle(.secondary)
        }
        .navigationTitle(title)
    }
}
