import Foundation
import Observation
import SwiftData

@Observable
final class BudgetListViewModel {
    func snapshot(for budget: Budget, transactions: [MoneyTransaction], adjustments: [BudgetAdjustment]) -> BudgetSnapshot {
        BudgetCalculator.snapshot(for: budget, transactions: transactions, adjustments: adjustments)
    }

    func weeklyBudgets(from budgets: [Budget]) -> [Budget] {
        budgets.filter { $0.mode.isWeekly }
    }

    func canOpenTransfer(budgets: [Budget]) -> Bool {
        weeklyBudgets(from: budgets).count >= 2
    }
}

@Observable
final class AddBudgetViewModel {
    var name = ""
    var limit = ""
    var mode: BudgetMode = .weeklyFromMonthly
    var categoryID = ""
    var rolloverEnabled = true

    var numericLimit: Double { Double(limit) ?? 0 }

    func expenseCategories(from categories: [MoneyCategory]) -> [MoneyCategory] {
        categories.filter { $0.kind == .expense }
    }

    func selectedCategory(from categories: [MoneyCategory]) -> MoneyCategory? {
        expenseCategories(from: categories).first { $0.uid == categoryID }
    }

    func setDefaultCategory(categories: [MoneyCategory]) {
        if categoryID.isEmpty { categoryID = expenseCategories(from: categories).first?.uid ?? "" }
    }

    func mappingPreview() -> [(String, Double)] {
        BudgetCalculator.weeklyMappingPreview(monthlyLimit: numericLimit)
    }

    func save(modelContext: ModelContext, categories: [MoneyCategory]) {
        guard numericLimit > 0 else { return }
        let category = selectedCategory(from: categories)
        let budgetName = name.isEmpty ? category?.name ?? "Budget" : name
        modelContext.insert(Budget(name: budgetName, limit: numericLimit, mode: mode, category: category, rolloverEnabled: rolloverEnabled))
    }
}

@Observable
final class BudgetTransferViewModel {
    var fromID = ""
    var toID = ""
    var amount = ""
    var note = ""

    var numericAmount: Double { Double(amount) ?? 0 }

    func weeklyBudgets(from budgets: [Budget]) -> [Budget] {
        budgets.filter { $0.mode.isWeekly }
    }

    func fromBudget(from budgets: [Budget]) -> Budget? {
        budgets.first { $0.uid == fromID }
    }

    func toBudget(from budgets: [Budget]) -> Budget? {
        budgets.first { $0.uid == toID }
    }

    func setDefaults(budgets: [Budget]) {
        let weekly = weeklyBudgets(from: budgets)
        if fromID.isEmpty { fromID = weekly.first?.uid ?? "" }
        if toID.isEmpty { toID = weekly.dropFirst().first?.uid ?? "" }
    }

    func remainingFromBudget(budgets: [Budget], transactions: [MoneyTransaction], adjustments: [BudgetAdjustment]) -> Double {
        guard let from = fromBudget(from: budgets) else { return 0 }
        return BudgetCalculator.snapshot(for: from, transactions: transactions, adjustments: adjustments).remaining
    }

    func canSave(budgets: [Budget], transactions: [MoneyTransaction], adjustments: [BudgetAdjustment]) -> Bool {
        guard fromBudget(from: budgets) != nil, toBudget(from: budgets) != nil, fromID != toID, numericAmount > 0 else { return false }
        let remaining = remainingFromBudget(budgets: budgets, transactions: transactions, adjustments: adjustments)
        return numericAmount <= max(0, remaining)
    }

    func save(modelContext: ModelContext, budgets: [Budget]) {
        let weekStart = MoneyCalendar.startOfWeek(for: Date())
        modelContext.insert(
            BudgetAdjustment(
                amount: numericAmount,
                weekStart: weekStart,
                fromBudget: fromBudget(from: budgets),
                toBudget: toBudget(from: budgets),
                note: note
            )
        )
    }
}
