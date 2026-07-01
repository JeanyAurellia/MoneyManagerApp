import Foundation
import SwiftData

@Model
final class Budget {
    var uid: String
    /// monthly / weeklyFromMonthly = nominal bulanan.
    /// weeklyFixed = nominal mingguan.
    var limit: Double
    var name: String
    var modeRaw: String
    var rolloverEnabled: Bool
    var createdAt: Date
    var category: MoneyCategory?

    var mode: BudgetMode {
        get { BudgetMode(rawValue: modeRaw) ?? .monthly }
        set { modeRaw = newValue.rawValue }
    }

    init(name: String, limit: Double, mode: BudgetMode, category: MoneyCategory?, rolloverEnabled: Bool = true) {
        self.uid = UUID().uuidString
        self.name = name
        self.limit = limit
        self.modeRaw = mode.rawValue
        self.rolloverEnabled = rolloverEnabled
        self.category = category
        self.createdAt = Date()
    }
}

@Model
final class BudgetAdjustment {
    var uid: String
    var amount: Double
    var weekStart: Date
    var note: String
    var createdAt: Date
    var fromBudget: Budget?
    var toBudget: Budget?

    init(amount: Double, weekStart: Date, fromBudget: Budget?, toBudget: Budget?, note: String = "") {
        self.uid = UUID().uuidString
        self.amount = amount
        self.weekStart = weekStart
        self.fromBudget = fromBudget
        self.toBudget = toBudget
        self.note = note
        self.createdAt = Date()
    }
}
