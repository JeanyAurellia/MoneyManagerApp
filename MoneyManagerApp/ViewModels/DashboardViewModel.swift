import Foundation
import Observation

@Observable
final class DashboardViewModel {
    func totalBalance(wallets: [Wallet]) -> Double {
        wallets.reduce(0) { $0 + $1.balance }
    }

    func totalExpense(transactions: [MoneyTransaction]) -> Double {
        transactions.filter { $0.kind == .expense }.reduce(0) { $0 + $1.amount }
    }

    func totalIncome(transactions: [MoneyTransaction]) -> Double {
        transactions.filter { $0.kind == .income }.reduce(0) { $0 + $1.amount }
    }

    func activeDebtTotal(debts: [DebtRecord]) -> Double {
        debts
            .filter { $0.status != .paid && $0.direction == .iOwe }
            .reduce(0) { $0 + $1.remainingAmount }
    }

    func budgetSnapshot(for budget: Budget, transactions: [MoneyTransaction], adjustments: [BudgetAdjustment]) -> BudgetSnapshot {
        BudgetCalculator.snapshot(for: budget, transactions: transactions, adjustments: adjustments)
    }
}
