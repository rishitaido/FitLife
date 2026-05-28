import SwiftData
import SwiftUI

struct SplitsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TrainingSplit.createdAt, order: .reverse) private var splits: [TrainingSplit]
    @Query(sort: \Routine.updatedAt, order: .reverse) private var routines: [Routine]
    @State private var isCreatingRoutine = false
    @State private var routineToEdit: Routine?

    var body: some View {
        NavigationStack {
            List {
                Section("Routines") {
                    if routines.isEmpty {
                        Text("No routines yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(routines) { routine in
                            Button {
                                routineToEdit = routine
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(routine.name)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text(routine.exercises.sorted { $0.orderIndex < $1.orderIndex }.map(\.exerciseNameSnapshot).joined(separator: " · "))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                        }
                        .onDelete(perform: deleteRoutines)
                    }
                }

                Section("Splits") {
                if splits.isEmpty {
                    Text("No splits yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(splits) { split in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(split.name)
                                    .font(.headline)
                                Spacer()
                                if split.isActive {
                                    Text("Active")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }

                            if split.days.isEmpty {
                                Text("No days added")
                                    .foregroundStyle(.secondary)
                            } else {
                                Text(split.days.sorted { $0.orderIndex < $1.orderIndex }.map(\.name).joined(separator: " · "))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            if !split.isActive {
                                Button("Set Active") {
                                    setActive(split)
                                }
                                .buttonStyle(.bordered)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: deleteSplits)
                }
                }
            }
            .navigationTitle("Routines")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isCreatingRoutine = true
                    } label: {
                        Label("Create Routine", systemImage: "plus")
                    }
                }
            }
            .fullScreenCover(isPresented: $isCreatingRoutine) {
                RoutineEditorView()
            }
            .fullScreenCover(item: $routineToEdit) { routine in
                RoutineEditorView(routine: routine)
            }
        }
    }

    private func setActive(_ selectedSplit: TrainingSplit) {
        for split in splits {
            split.isActive = split.id == selectedSplit.id
        }
    }

    private func deleteSplits(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(splits[index])
        }
    }

    private func deleteRoutines(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(routines[index])
        }
    }
}
