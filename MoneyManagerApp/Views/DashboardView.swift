import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query(sort: \MoneyTransaction.date, order: .reverse) private var transactions: [MoneyTransaction]
    @Query private var wallets: [Wallet]
    @Query(sort: \Budget.name) private var budgets: [Budget]
    @Query private var debts: [DebtRecord]
    @Query(sort: \BudgetAdjustment.createdAt, order: .reverse) private var adjustments: [BudgetAdjustment]
    @Query private var incomeSourcePlans: [IncomeSourcePlan]

    @State private var viewModel = DashboardViewModel()
    @State private var incomeSummaryViewModel = IncomeBudgetSummaryViewModel()
    @State private var showAddTransaction = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    balanceCard
                    incomePlanningCard
                    summaryGrid
                    budgetPreview
                    recentTransactions
                }
                .padding()
            }
            .navigationTitle("Dompetku")
            .toolbar {
                Button { showAddTransaction = true } label: {
                    Image(systemName: "plus.circle.fill")
                }
            }
            .sheet(isPresented: $showAddTransaction) {
                AddTransactionView()
            }
        }
    }

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Total Saldo")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(MoneyFormat.idr(viewModel.totalBalance(wallets: wallets)))
                .font(.largeTitle.bold())
            Text("Utang aktif: \(MoneyFormat.idr(viewModel.activeDebtTotal(debts: debts)))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var incomePlanningCard: some View {
        let income = incomeSummaryViewModel.plannedBudgetIncome(sources: incomeSourcePlans)
        let planned = incomeSummaryViewModel.monthlyBudgetAllocation(budgets: budgets)
        let remaining = income - planned

        return VStack(alignment: .leading, spacing: 8) {
            Text("Rencana Income")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack {
                Text("Sumber aktif")
                Spacer()
                Text(MoneyFormat.idr(income)).monospacedDigit()
            }
            HStack {
                Text("Budget")
                Spacer()
                Text(MoneyFormat.idr(planned)).monospacedDigit()
            }
            Text(incomeSummaryViewModel.includedSourceNames(sources: incomeSourcePlans))
                .font(.caption2)
                .foregroundStyle(.secondary)
            Divider()
            HStack {
                Text(remaining >= 0 ? "Sisa uang" : "Budget melebihi income")
                    .fontWeight(.semibold)
                Spacer()
                Text(MoneyFormat.idr(abs(remaining)))
                    .monospacedDigit()
                    .fontWeight(.bold)
                    .foregroundStyle(remaining >= 0 ? Color.green : Color.red)
            }
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var summaryGrid: some View {
        HStack(spacing: 12) {
            SummaryCard(title: "Pemasukan", value: MoneyFormat.idr(viewModel.totalIncome(transactions: transactions)), systemImage: "arrow.down.circle")
            SummaryCard(title: "Pengeluaran", value: MoneyFormat.idr(viewModel.totalExpense(transactions: transactions)), systemImage: "arrow.up.circle")
        }
    }

    private var budgetPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Budget Aktif")
                .font(.headline)
            if budgets.isEmpty {
                Text("Belum ada budget.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(budgets.prefix(3)) { budget in
                    let snapshot = viewModel.budgetSnapshot(for: budget, transactions: transactions, adjustments: adjustments)
                    BudgetProgressRow(budget: budget, snapshot: snapshot)
                }
            }
        }
    }

    private var recentTransactions: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Transaksi Terakhir")
                .font(.headline)
            if transactions.isEmpty {
                Text("Belum ada transaksi.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(transactions.prefix(5)) { tx in
                    TransactionRow(transaction: tx)
                }
            }
        }
    }
}
