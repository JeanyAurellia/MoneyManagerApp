import SwiftUI
import SwiftData

struct BudgetTransferView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Budget.name) private var budgets: [Budget]
    @Query(sort: \MoneyTransaction.date, order: .reverse) private var transactions: [MoneyTransaction]
    @Query(sort: \BudgetAdjustment.createdAt, order: .reverse) private var adjustments: [BudgetAdjustment]

    @State private var viewModel = BudgetTransferViewModel()

    private var fromRemaining: Double {
        viewModel.remainingFromBudget(budgets: budgets, transactions: transactions, adjustments: adjustments)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Pindahkan jatah minggu ini") {
                    Picker("Dari", selection: $viewModel.fromID) {
                        Text("Pilih budget").tag("")
                        ForEach(viewModel.weeklyBudgets(from: budgets)) { Text($0.name).tag($0.uid) }
                    }
                    Picker("Ke", selection: $viewModel.toID) {
                        Text("Pilih budget").tag("")
                        ForEach(viewModel.weeklyBudgets(from: budgets)) { Text($0.name).tag($0.uid) }
                    }
                    TextField("Nominal", text: $viewModel.amount)
                        .keyboardType(.numberPad)
                    TextField("Catatan opsional", text: $viewModel.note)
                }

                if let fromBudget = viewModel.fromBudget(from: budgets) {
                    Section("Sisa budget asal") {
                        LabeledContent(fromBudget.name, value: MoneyFormat.idr(fromRemaining))
                        if viewModel.numericAmount > max(0, fromRemaining) {
                            Text("Nominal melebihi sisa budget asal. Kurangi nominal supaya budget asal tidak langsung over.")
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
            .navigationTitle("Pindah Budget")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        viewModel.save(modelContext: modelContext, budgets: budgets)
                        dismiss()
                    }
                    .disabled(!viewModel.canSave(budgets: budgets, transactions: transactions, adjustments: adjustments))
                }
            }
            .onAppear { viewModel.setDefaults(budgets: budgets) }
        }
    }
}
