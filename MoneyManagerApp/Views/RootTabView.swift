import SwiftUI
import SwiftData

struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var wallets: [Wallet]
    @Query private var categories: [MoneyCategory]
    @Query private var incomeSourcePlans: [IncomeSourcePlan]

    private let seeder = AppDataSeeder()

    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Beranda", systemImage: "house") }

            TransactionListView()
                .tabItem { Label("Transaksi", systemImage: "list.bullet") }

            BudgetListView()
                .tabItem { Label("Budget", systemImage: "chart.pie") }

            DebtListView()
                .tabItem { Label("Utang", systemImage: "person.2") }

            ReportView()
                .tabItem { Label("Report", systemImage: "chart.bar") }

            WalletListView()
                .tabItem { Label("Wallet", systemImage: "wallet.pass") }
        }
        .task {
            seeder.seedIfNeeded(modelContext: modelContext, wallets: wallets, categories: categories, incomeSourcePlans: incomeSourcePlans)
        }
    }
}
