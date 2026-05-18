import SwiftUI

struct WorkoutDetailView: View {
    let session: WorkoutSession

    var body: some View {
        List {
            Section("Summary") {
                LabeledContent("Date", value: LiftFormatters.shortDate.string(from: session.date))
                LabeledContent("Duration", value: LiftFormatters.duration(session.duration))
                if !session.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(session.notes)
                }
            }

            ForEach(session.exercises.sorted { $0.orderIndex < $1.orderIndex }) { exercise in
                Section(exercise.exerciseNameSnapshot) {
                    if exercise.sets.isEmpty {
                        Text("No sets")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(exercise.sets.sorted { $0.setNumber < $1.setNumber }) { set in
                            HStack {
                                Text("Set \(set.setNumber)")
                                Spacer()
                                Text("\(LiftFormatters.weight(set.weight)) lb x \(set.reps)")
                                if let rpe = set.rpe {
                                    Text("RPE \(LiftFormatters.weight(rpe))")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(session.title)
    }
}
