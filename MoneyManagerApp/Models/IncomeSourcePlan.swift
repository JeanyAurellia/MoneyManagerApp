import Foundation
import SwiftData

/// Rencana sumber dana untuk budget.
/// Contoh: Gaji = 5.730.000, Hadiah = 0, Freelance = 0.
/// Ini sengaja dipisahkan dari transaksi income aktual, supaya user bisa membuat budget sebelum income benar-benar masuk ke wallet.
@Model
final class IncomeSourcePlan {
    var uid: String
    var monthlyAmount: Double
    var isIncludedInBudgetPlan: Bool
    var createdAt: Date
    var updatedAt: Date
    var category: MoneyCategory?

    init(category: MoneyCategory?, monthlyAmount: Double = 0, isIncludedInBudgetPlan: Bool = false) {
        self.uid = UUID().uuidString
        self.category = category
        self.monthlyAmount = monthlyAmount
        self.isIncludedInBudgetPlan = isIncludedInBudgetPlan
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
