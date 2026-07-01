import Foundation
import Observation
import SwiftData

@Observable
final class IncomeBudgetSummaryViewModel {
    func monthlyBudgetAllocation(budgets: [Budget]) -> Double {
        budgets.reduce(0) { total, budget in
            total + BudgetCalculator.monthlyPlannedAllocation(for: budget)
        }
    }

    func plannedBudgetIncome(sources: [IncomeSourcePlan]) -> Double {
        sources
            .filter { $0.isIncludedInBudgetPlan }
            .reduce(0) { $0 + $1.monthlyAmount }
    }

    func remainingIncome(sources: [IncomeSourcePlan], budgets: [Budget]) -> Double {
        plannedBudgetIncome(sources: sources) - monthlyBudgetAllocation(budgets: budgets)
    }

    func includedSourceNames(sources: [IncomeSourcePlan]) -> String {
        let names = sources
            .filter { $0.isIncludedInBudgetPlan }
            .compactMap { $0.category?.name }
        return names.isEmpty ? "Belum ada sumber dana aktif" : names.joined(separator: ", ")
    }
}

struct IncomeSourcePlanDraft: Identifiable {
    let id: String
    let plan: IncomeSourcePlan
    var name: String
    var amountText: String
    var isIncluded: Bool

    var numericAmount: Double {
        Double(amountText.replacingOccurrences(of: ".", with: "")) ?? Double(amountText) ?? 0
    }
}

@Observable
final class IncomeSourceSettingsViewModel {
    var drafts: [IncomeSourcePlanDraft] = []

    func load(plans: [IncomeSourcePlan]) {
        drafts = plans
            .sorted { ($0.category?.name ?? "") < ($1.category?.name ?? "") }
            .map { plan in
                IncomeSourcePlanDraft(
                    id: plan.uid,
                    plan: plan,
                    name: plan.category?.name ?? "Income",
                    amountText: String(Int(plan.monthlyAmount)),
                    isIncluded: plan.isIncludedInBudgetPlan
                )
            }
    }

    func totalIncludedIncome() -> Double {
        drafts
            .filter { $0.isIncluded }
            .reduce(0) { $0 + $1.numericAmount }
    }

    func save() {
        for draft in drafts {
            draft.plan.monthlyAmount = draft.numericAmount
            draft.plan.isIncludedInBudgetPlan = draft.isIncluded
            draft.plan.updatedAt = Date()
        }
    }
}
