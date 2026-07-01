import Foundation
import Observation
import SwiftData

@Observable
final class AddTransactionViewModel {
    var title = ""
    var amount = ""
    var date = Date()
    var kind: TransactionKind = .expense
    var paymentSource: PaymentSource = .wallet
    var selectedWalletID = ""
    var selectedCategoryID = ""
    var payerName = ""
    var note = ""

    var numericAmount: Double { Double(amount) ?? 0 }

    func filteredCategories(from categories: [MoneyCategory]) -> [MoneyCategory] {
        categories.filter { $0.kind == (kind == .income ? .income : .expense) }
    }

    func selectedWallet(from wallets: [Wallet]) -> Wallet? {
        wallets.first { $0.uid == selectedWalletID }
    }

    func selectedCategory(from categories: [MoneyCategory]) -> MoneyCategory? {
        filteredCategories(from: categories).first { $0.uid == selectedCategoryID }
    }

    func setDefaults(wallets: [Wallet], categories: [MoneyCategory]) {
        if selectedWalletID.isEmpty { selectedWalletID = wallets.first?.uid ?? "" }
        if selectedCategoryID.isEmpty { selectedCategoryID = filteredCategories(from: categories).first?.uid ?? "" }
    }

    func resetCategoryIfNeeded(categories: [MoneyCategory]) {
        selectedCategoryID = filteredCategories(from: categories).first?.uid ?? ""
    }

    func canSave(wallets: [Wallet], categories: [MoneyCategory]) -> Bool {
        numericAmount > 0 && selectedCategory(from: categories) != nil && (kind == .expense && paymentSource == .paidByOther || selectedWallet(from: wallets) != nil)
    }

    func save(modelContext: ModelContext, wallets: [Wallet], categories: [MoneyCategory]) {
        guard numericAmount > 0 else { return }
        let wallet = selectedWallet(from: wallets)
        let category = selectedCategory(from: categories)

        if kind == .expense {
            let tx = MoneyTransaction(
                title: title.isEmpty ? "Pengeluaran" : title,
                amount: numericAmount,
                date: date,
                kind: .expense,
                paymentSource: paymentSource,
                wallet: paymentSource == .wallet ? wallet : nil,
                category: category,
                note: note,
                payerName: paymentSource == .paidByOther ? payerName : nil
            )
            modelContext.insert(tx)

            if paymentSource == .wallet {
                wallet?.balance -= numericAmount
            } else {
                let debt = DebtRecord(
                    personName: payerName.isEmpty ? "Orang lain" : payerName,
                    amount: numericAmount,
                    direction: .iOwe,
                    category: category,
                    note: title
                )
                tx.linkedDebt = debt
                modelContext.insert(debt)
            }
        } else {
            let tx = MoneyTransaction(
                title: title.isEmpty ? "Pemasukan" : title,
                amount: numericAmount,
                date: date,
                kind: .income,
                wallet: wallet,
                category: category,
                note: note
            )
            wallet?.balance += numericAmount
            modelContext.insert(tx)
        }
    }
}
