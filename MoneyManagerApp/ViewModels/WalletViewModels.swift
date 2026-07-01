import Foundation
import Observation
import SwiftData

@Observable
final class AddWalletViewModel {
    var name = ""
    var balance = ""
    var icon = "wallet.pass"

    init(wallet: Wallet? = nil) {
        load(wallet: wallet)
    }

    var numericBalance: Double { Double(balance) ?? 0 }

    func load(wallet: Wallet?) {
        guard let wallet else { return }
        name = wallet.name
        balance = String(Int(wallet.balance))
        icon = wallet.icon
    }

    func save(modelContext: ModelContext, wallet: Wallet? = nil) {
        let finalName = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Wallet" : name
        if let wallet {
            wallet.name = finalName
            wallet.balance = numericBalance
            wallet.icon = icon
        } else {
            modelContext.insert(Wallet(name: finalName, balance: numericBalance, icon: icon))
        }
    }
}
