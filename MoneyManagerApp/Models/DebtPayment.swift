import Foundation
import SwiftData

@Model
final class DebtPayment {
    var amount: Double
    var date: Date
    var descriptionText: String
    var createdAt: Date
    var wallet: Wallet?
    var debt: DebtRecord?

    init(amount: Double, date: Date = Date(), descriptionText: String, wallet: Wallet?, debt: DebtRecord?) {
        self.amount = amount
        self.date = date
        self.descriptionText = descriptionText
        self.wallet = wallet
        self.debt = debt
        self.createdAt = Date()
    }
}
