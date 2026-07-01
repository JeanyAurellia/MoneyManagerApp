import Foundation
import SwiftData

@Model
final class DebtRecord {
    var uid: String
    var personName: String
    var originalAmount: Double
    var remainingAmount: Double
    var directionRaw: String
    var statusRaw: String
    var dueDate: Date?
    var note: String
    var createdAt: Date
    var category: MoneyCategory?

    var direction: DebtDirection {
        get { DebtDirection(rawValue: directionRaw) ?? .iOwe }
        set { directionRaw = newValue.rawValue }
    }

    var status: DebtStatus {
        get { DebtStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    init(
        personName: String,
        amount: Double,
        direction: DebtDirection,
        category: MoneyCategory? = nil,
        dueDate: Date? = nil,
        note: String = ""
    ) {
        self.uid = UUID().uuidString
        self.personName = personName
        self.originalAmount = amount
        self.remainingAmount = amount
        self.directionRaw = direction.rawValue
        self.statusRaw = DebtStatus.active.rawValue
        self.category = category
        self.dueDate = dueDate
        self.note = note
        self.createdAt = Date()
    }

    func applyPayment(_ amount: Double) {
        remainingAmount = max(0, remainingAmount - amount)
        if remainingAmount == 0 {
            status = .paid
        } else if remainingAmount < originalAmount {
            status = .partial
        } else {
            status = .active
        }
    }
}
