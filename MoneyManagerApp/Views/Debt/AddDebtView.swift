import SwiftUI
import SwiftData

struct AddDebtView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MoneyCategory.name) private var categories: [MoneyCategory]
    @State private var viewModel = AddDebtViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Picker("Jenis", selection: $viewModel.direction) {
                    Text("Aku berutang").tag(DebtDirection.iOwe)
                    Text("Orang berutang ke aku").tag(DebtDirection.theyOweMe)
                }

                Section("Detail") {
                    TextField("Nama orang", text: $viewModel.personName)
                    TextField("Nominal", text: $viewModel.amount)
                        .keyboardType(.numberPad)
                    Picker("Kategori", selection: $viewModel.categoryID) {
                        Text("Pilih kategori").tag("")
                        ForEach(viewModel.debtCategories(from: categories)) { category in
                            Text(category.name).tag(category.uid)
                        }
                    }
                    Toggle("Ada jatuh tempo", isOn: $viewModel.hasDueDate)
                    if viewModel.hasDueDate {
                        DatePicker("Jatuh Tempo", selection: $viewModel.dueDate, displayedComponents: .date)
                    }
                    TextField("Catatan", text: $viewModel.note)
                }
            }
            .navigationTitle("Tambah Utang")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        viewModel.save(modelContext: modelContext, categories: categories)
                        dismiss()
                    }
                    .disabled(viewModel.numericAmount <= 0)
                }
            }
            .onAppear { viewModel.setDefaultCategory(categories: categories) }
        }
    }
}
