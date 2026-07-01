import SwiftUI
import SwiftData

@main
struct MoneyManagerApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(for: [
            Wallet.self,
            MoneyCategory.self,
            Budget.self,
            BudgetAdjustment.self,
            MoneyTransaction.self,
            DebtRecord.self,
            DebtPayment.self,
            IncomeSourcePlan.self
        ])
    }
}
