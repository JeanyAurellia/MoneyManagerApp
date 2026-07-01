import Foundation
import SwiftData

@Model
final class MoneyTransaction {
    var title: String
    var amount: Double
    var date: Date
    var note: String
    var kindRaw: String
    var paymentSourceRaw: String
    var payerName: String?
    var createdAt: Date

    var wallet: Wallet?
    var category: MoneyCategory?
    var linkedDebt: DebtRecord?

    var kind: TransactionKind {
        get { TransactionKind(rawValue: kindRaw) ?? .expense }
        set { kindRaw = newValue.rawValue }
    }

    var paymentSource: PaymentSource {
        get { PaymentSource(rawValue: paymentSourceRaw) ?? .wallet }
        set { paymentSourceRaw = newValue.rawValue }
    }

    init(
        title: String,
        amount: Double,
        date: Date = Date(),
        kind: TransactionKind,
        paymentSource: PaymentSource = .wallet,
        wallet: Wallet? = nil,
        category: MoneyCategory? = nil,
        note: String = "",
        payerName: String? = nil,
        linkedDebt: DebtRecord? = nil
    ) {
        self.title = title
        self.amount = amount
        self.date = date
        self.kindRaw = kind.rawValue
        self.paymentSourceRaw = paymentSource.rawValue
        self.wallet = wallet
        self.category = category
        self.note = note
        self.payerName = payerName
        self.linkedDebt = linkedDebt
        self.createdAt = Date()
    }
}
