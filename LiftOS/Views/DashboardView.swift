import SwiftData
import SwiftUI

struct DashboardView: View {
    @Query(sort: \WorkoutSession.date, order: .reverse) private var sessions: [WorkoutSession]
    @AppStorage("goalType") private var goalType = "Maintain"

    private let snapshot = SampleDashboardData.snapshot
    private let healthMetrics = SampleDashboardData.healthMetrics

    private var timelineEvents: [TimelineDisplayEvent] {
        var events = SampleDashboardData.timeline

        if let workout = sessions.first, Calendar.current.isDateInToday(workout.date) {
            events.insert(
                TimelineDisplayEvent(
                    time: workout.date.formatted(date: .omitted, time: .shortened),
                    icon: "dumbbell.fill",
                    title: workout.title,
                    subtitle: "\(workout.displayTotalSets) sets · \(LiftFormatters.duration(workout.duration))",
                    value: LiftFormatters.weight(workout.displayTotalVolume)
                ),
                at: 1
            )
        }

        return events
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    summaryCard
                    nutritionCard
                    healthMonitorSection
                    timelineSection
                }
                .padding()
            }
            .background(Color(.systemBackground))
            .navigationTitle("Home")
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                ScorePill(title: "Strain", value: snapshot.strainScore, tint: .orange)
                ScorePill(title: "Recovery", value: snapshot.recoveryScore, tint: .green)
                ScorePill(title: "Sleep", value: snapshot.sleepScore, tint: .blue)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Target strain reached.")
                    .font(.title3.weight(.semibold))
                Text("Time to recover and stay consistent.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(.gray.opacity(0.16), in: RoundedRectangle(cornerRadius: 22))
    }

    private var nutritionCard: some View {
        DashboardSection(title: "Nutrition") {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(snapshot.calories)")
                            .font(.title2.weight(.semibold))
                        Text("Calories")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(goalType) target")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.green.opacity(0.18), in: Capsule())
                        .foregroundStyle(.green)
                }

                HStack {
                    MacroValue(title: "Protein", value: "\(Int(snapshot.protein))g")
                    MacroValue(title: "Carbs", value: "\(Int(snapshot.carbs))g")
                    MacroValue(title: "Fat", value: "\(Int(snapshot.fat))g")
                }

                Text("Nutrition will be imported from Apple Health later. No food logging is planned.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var healthMonitorSection: some View {
        DashboardSection(title: "Health Monitor") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(healthMetrics) { metric in
                    HealthMetricCard(metric: metric)
                }
            }
        }
    }

    private var timelineSection: some View {
        DashboardSection(title: "Today") {
            VStack(spacing: 12) {
                ForEach(timelineEvents) { event in
                    HStack(spacing: 12) {
                        Image(systemName: event.icon)
                            .font(.headline)
                            .frame(width: 34, height: 34)
                            .background(.white.opacity(0.08), in: Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text(event.title)
                                .font(.subheadline.weight(.semibold))
                            Text(event.subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 3) {
                            Text(event.time)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let value = event.value {
                                Text(value)
                                    .font(.caption.weight(.semibold))
                            }
                        }
                    }
                    .padding(12)
                    .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }
}

private struct DashboardSection<Content: View>: View {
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

private struct ScorePill: View {
    let title: String
    let value: Double
    let tint: Color

    var body: some View {
        VStack(spacing: 6) {
            Text("\(Int(value))%")
                .font(.title3.weight(.bold))
                .foregroundStyle(tint)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct MacroValue: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.headline)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct HealthMetricCard: View {
    let metric: HealthMetricDisplay

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: metric.icon)
                .foregroundStyle(metric.tint)
            Text(metric.title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(metric.value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct HealthMetricDisplay: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let icon: String
    let tint: Color
}

private struct TimelineDisplayEvent: Identifiable {
    let id = UUID()
    let time: String
    let icon: String
    let title: String
    let subtitle: String
    let value: String?
}

private enum SampleDashboardData {
    static let snapshot = DailyHealthSnapshot(
        strainScore: 78,
        recoveryScore: 64,
        sleepScore: 82,
        calories: 2310,
        protein: 176,
        carbs: 241,
        fat: 72,
        steps: 8400,
        activeEnergy: 620,
        restingHeartRate: 58,
        hrv: 61,
        respiratoryRate: 14.8,
        spo2: 98,
        bodyTemperature: 98.4,
        bodyWeight: 184.2
    )

    static let healthMetrics = [
        HealthMetricDisplay(title: "Respiratory Rate", value: "14.8 br/min", icon: "lungs.fill", tint: .mint),
        HealthMetricDisplay(title: "Resting HR", value: "58 bpm", icon: "heart.fill", tint: .red),
        HealthMetricDisplay(title: "HRV", value: "61 ms", icon: "waveform.path.ecg", tint: .green),
        HealthMetricDisplay(title: "SpO2", value: "98%", icon: "drop.fill", tint: .cyan),
        HealthMetricDisplay(title: "Body Temp", value: "98.4 F", icon: "thermometer.medium", tint: .orange),
        HealthMetricDisplay(title: "Sleep", value: "7h 42m", icon: "moon.zzz.fill", tint: .blue)
    ]

    static let timeline = [
        TimelineDisplayEvent(time: "7:10 AM", icon: "moon.zzz.fill", title: "Sleep", subtitle: "7h 42m · good quality", value: "82%"),
        TimelineDisplayEvent(time: "12:30 PM", icon: "figure.walk", title: "Walk", subtitle: "35 min · easy pace", value: "3.1k steps"),
        TimelineDisplayEvent(time: "6:15 PM", icon: "fork.knife", title: "Nutrition Imported", subtitle: "Calories and macros on target", value: "2310 cal"),
        TimelineDisplayEvent(time: "8:00 PM", icon: "scalemass.fill", title: "Weigh-in", subtitle: "Trend still stable", value: "184.2 lb")
    ]
}
