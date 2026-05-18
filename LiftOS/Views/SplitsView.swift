import SwiftData
import SwiftUI

struct SplitsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TrainingSplit.createdAt, order: .reverse) private var splits: [TrainingSplit]
    @State private var isCreatingSplit = false

    var body: some View {
        NavigationStack {
            List {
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
            .navigationTitle("Splits")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isCreatingSplit = true
                    } label: {
                        Label("Create Split", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isCreatingSplit) {
                CreateSplitView()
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
}

private struct CreateSplitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SplitEditorViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Split") {
                    TextField("Name", text: $viewModel.name)
                }

                Section("Training Days") {
                    TextEditor(text: $viewModel.dayNamesText)
                        .frame(minHeight: 120)
                    Text("One day per line")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Create Split")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.saveSplit(in: modelContext)
                        dismiss()
                    }
                    .disabled(viewModel.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
