import SwiftUI
import SwiftData

struct AddBudgetView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MoneyCategory.name) private var categories: [MoneyCategory]

    @State private var viewModel = AddBudgetViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Budget") {
                    TextField("Nama budget", text: $viewModel.name)
                    TextField(viewModel.mode == .weeklyFixed ? "Nominal per minggu" : "Budget bulanan", text: $viewModel.limit)
                        .keyboardType(.numberPad)
                    Picker("Kategori", selection: $viewModel.categoryID) {
                        Text("Pilih kategori").tag("")
                        ForEach(viewModel.expenseCategories(from: categories)) { cat in
                            Text(cat.name).tag(cat.uid)
                        }
                    }
                }

                Section("Cara hitung") {
                    Picker("Mode", selection: $viewModel.mode) {
                        ForEach(BudgetMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    Text(viewModel.mode.helpText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Toggle("Rollover sisa dan minus", isOn: $viewModel.rolloverEnabled)
                }

                if viewModel.mode == .weeklyFromMonthly, viewModel.numericLimit > 0 {
                    Section("Preview minggu kalender bulan ini") {
                        ForEach(Array(viewModel.mappingPreview().enumerated()), id: \.offset) { _, item in
                            HStack {
                                Text(item.0)
                                Spacer()
                                Text(MoneyFormat.idr(item.1))
                                    .monospacedDigit()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Tambah Budget")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        viewModel.save(modelContext: modelContext, categories: categories)
                        dismiss()
                    }
                    .disabled(viewModel.numericLimit <= 0)
                }
            }
            .onAppear { viewModel.setDefaultCategory(categories: categories) }
        }
    }
}
