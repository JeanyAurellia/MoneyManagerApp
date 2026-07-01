import SwiftUI
import SwiftData

struct BudgetListView: View {
    @Query(sort: \Budget.name) private var budgets: [Budget]
    @Query(sort: \MoneyTransaction.date, order: .reverse) private var transactions: [MoneyTransaction]
    @Query(sort: \BudgetAdjustment.createdAt, order: .reverse) private var adjustments: [BudgetAdjustment]
    @Query private var incomeSourcePlans: [IncomeSourcePlan]

    @State private var viewModel = BudgetListViewModel()
    @State private var summaryViewModel = IncomeBudgetSummaryViewModel()
    @State private var showAdd = false
    @State private var showTransfer = false
    @State private var showIncomeSources = false

    private var plannedIncome: Double {
        summaryViewModel.plannedBudgetIncome(sources: incomeSourcePlans)
    }

    private var plannedBudget: Double {
        summaryViewModel.monthlyBudgetAllocation(budgets: budgets)
    }

    private var incomeRemaining: Double {
        summaryViewModel.remainingIncome(sources: incomeSourcePlans, budgets: budgets)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    IncomeBudgetSummaryRow(
                        plannedIncome: plannedIncome,
                        plannedBudget: plannedBudget,
                        remaining: incomeRemaining,
                        sourceNames: summaryViewModel.includedSourceNames(sources: incomeSourcePlans)
                    )

                    Button {
                        showIncomeSources = true
                    } label: {
                        Label("Atur sumber dana budget", systemImage: "slider.horizontal.3")
                    }
                } header: {
                    Text("Rencana berdasarkan income")
                } footer: {
                    Text("Budget dibandingkan dengan income yang kamu aktifkan, misalnya Gaji atau Gift. Piutang tidak dihitung sebagai sumber budget karena itu uang balik, bukan income baru.")
                }

                Section {
                    Text("Minggu kalender dipakai Senin–Minggu. Pindah budget hanya mengubah minggu ini, bukan nominal permanen.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Daftar Budget") {
                    ForEach(budgets) { budget in
                        let snapshot = viewModel.snapshot(for: budget, transactions: transactions, adjustments: adjustments)
                        BudgetProgressRow(budget: budget, snapshot: snapshot)
                    }
                }
            }
            .navigationTitle("Budget")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Pindah") { showTransfer = true }
                        .disabled(!viewModel.canOpenTransfer(budgets: budgets))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAdd) { AddBudgetView() }
            .sheet(isPresented: $showTransfer) { BudgetTransferView() }
            .sheet(isPresented: $showIncomeSources) { IncomeSourceSettingsView() }
        }
    }
}

struct IncomeBudgetSummaryRow: View {
    let plannedIncome: Double
    let plannedBudget: Double
    let remaining: Double
    let sourceNames: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Sumber Dana Aktif")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(sourceNames)
                    .font(.subheadline)
            }

            Divider()

            HStack {
                Text("Total income rencana")
                Spacer()
                Text(MoneyFormat.idr(plannedIncome))
                    .monospacedDigit()
            }
            .font(.subheadline)

            HStack {
                Text("Total budget bulan ini")
                Spacer()
                Text(MoneyFormat.idr(plannedBudget))
                    .monospacedDigit()
            }
            .font(.subheadline)

            HStack {
                Text(remaining >= 0 ? "Sisa uang" : "Budget melebihi income")
                Spacer()
                Text(MoneyFormat.idr(abs(remaining)))
                    .monospacedDigit()
                    .fontWeight(.semibold)
                    .foregroundStyle(remaining >= 0 ? Color.green : Color.red)
            }
            .font(.subheadline)
        }
        .padding(.vertical, 4)
    }
}

struct BudgetProgressRow: View {
    let budget: Budget
    let snapshot: BudgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(budget.name)
                        .font(.headline)
                    Text("\(budget.mode.title) • \(BudgetCalculator.currentPeriodTitle(for: budget))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(snapshot.remaining >= 0 ? MoneyFormat.idr(snapshot.remaining) : "Over \(MoneyFormat.idr(abs(snapshot.remaining)))")
                        .font(.subheadline.monospacedDigit().weight(.semibold))
                        .foregroundStyle(snapshot.remaining >= 0 ? Color.primary : Color.red)
                    if snapshot.budgetDebt > 0 {
                        Text("Utang budget \(MoneyFormat.idr(snapshot.budgetDebt))")
                            .font(.caption2)
                            .foregroundStyle(Color.red)
                    }
                }
            }

            ProgressView(value: snapshot.progress)

            VStack(alignment: .leading, spacing: 3) {
                Text("Terpakai \(MoneyFormat.idr(snapshot.spent)) dari \(MoneyFormat.idr(snapshot.displayLimit))")
                if snapshot.rollover != 0 || snapshot.adjustment != 0 {
                    Text("Dasar \(MoneyFormat.idr(snapshot.baseLimit)) • Rollover \(signed(snapshot.rollover)) • Pindahan \(signed(snapshot.adjustment))")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }

    private func signed(_ value: Double) -> String {
        if value > 0 { return "+\(MoneyFormat.idr(value))" }
        if value < 0 { return "-\(MoneyFormat.idr(abs(value)))" }
        return MoneyFormat.idr(0)
    }
}
