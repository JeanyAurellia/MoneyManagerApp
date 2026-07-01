import Foundation
import Observation
import SwiftData

@Observable
final class AddDebtViewModel {
    var personName = ""
    var amount = ""
    var direction: DebtDirection = .iOwe
    var categoryID = ""
    var hasDueDate = false
    var dueDate = Date()
    var note = ""

    var numericAmount: Double { Double(amount) ?? 0 }

    func debtCategories(from categories: [MoneyCategory]) -> [MoneyCategory] {
        categories.filter { $0.kind == .debt }
    }

    func selectedCategory(from categories: [MoneyCategory]) -> MoneyCategory? {
        debtCategories(from: categories).first { $0.uid == categoryID }
    }

    func setDefaultCategory(categories: [MoneyCategory]) {
        if categoryID.isEmpty { categoryID = debtCategories(from: categories).first?.uid ?? "" }
    }

    func save(modelContext: ModelContext, categories: [MoneyCategory]) {
        guard numericAmount > 0 else { return }
        let debt = DebtRecord(
            personName: personName.isEmpty ? "Orang lain" : personName,
            amount: numericAmount,
            direction: direction,
            category: selectedCategory(from: categories),
            dueDate: hasDueDate ? dueDate : nil,
            note: note
        )
        modelContext.insert(debt)
    }
}

@Observable
final class PayDebtViewModel {
    var amount = ""
    var descriptionText = ""
    var walletID = ""
    var overpaymentChoice: OverpaymentChoice = .treat

    var numericAmount: Double { Double(amount) ?? 0 }

    func selectedWallet(from wallets: [Wallet]) -> Wallet? {
        wallets.first { $0.uid == walletID }
    }

    func overpayment(for debt: DebtRecord) -> Double {
        max(0, numericAmount - debt.remainingAmount)
    }

    func setDefaults(wallets: [Wallet], debt: DebtRecord) {
        if walletID.isEmpty { walletID = wallets.first?.uid ?? "" }
        if amount.isEmpty { amount = String(Int(debt.remainingAmount)) }
    }

    func save(modelContext: ModelContext, wallets: [Wallet], debt: DebtRecord) {
        guard numericAmount > 0, let wallet = selectedWallet(from: wallets) else { return }

        let excess = max(0, numericAmount - debt.remainingAmount)
        wallet.balance -= numericAmount
        let paidToDebt = min(numericAmount, debt.remainingAmount)
        let payment = DebtPayment(amount: paidToDebt, descriptionText: descriptionText, wallet: wallet, debt: debt)
        modelContext.insert(payment)
        debt.applyPayment(paidToDebt)

        let tx = MoneyTransaction(
            title: descriptionText.isEmpty ? "Bayar utang" : descriptionText,
            amount: numericAmount,
            kind: .debtPayment,
            wallet: wallet,
            note: "Pembayaran untuk \(debt.personName)",
            linkedDebt: debt
        )
        modelContext.insert(tx)

        if excess > 0, overpaymentChoice == .createReceivable {
            let receivable = DebtRecord(
                personName: debt.personName,
                amount: excess,
                direction: .theyOweMe,
                category: debt.category,
                note: "Kelebihan pembayaran dari \(descriptionText)"
            )
            modelContext.insert(receivable)
        }
    }
}
