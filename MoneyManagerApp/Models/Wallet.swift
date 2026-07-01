import Foundation
import SwiftData

@Model
final class Wallet {
    var uid: String
    var name: String
    var balance: Double
    var icon: String
    var createdAt: Date

    init(name: String, balance: Double = 0, icon: String = "wallet.pass") {
        self.uid = UUID().uuidString
        self.name = name
        self.balance = balance
        self.icon = icon
        self.createdAt = Date()
    }
}
