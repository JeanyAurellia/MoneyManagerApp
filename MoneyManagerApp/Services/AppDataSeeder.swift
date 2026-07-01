import Foundation
import SwiftData

struct AppDataSeeder {
    func seedIfNeeded(
        modelContext: ModelContext,
        wallets: [Wallet],
        categories: [MoneyCategory],
        incomeSourcePlans: [IncomeSourcePlan]
    ) {
        if wallets.isEmpty {
            modelContext.insert(Wallet(name: "Cash", balance: 0, icon: "banknote"))
            modelContext.insert(Wallet(name: "BCA", balance: 0, icon: "building.columns"))
        }

        if categories.isEmpty {
            seedCategories(modelContext: modelContext)
        }

        if incomeSourcePlans.isEmpty {
            seedIncomeSourcePlans(modelContext: modelContext, categories: categories)
        }
    }

    private func seedCategories(modelContext: ModelContext) {
        let expense: [(String, String)] = [
            ("Transport online", "car"),
            ("Transport umum", "bus"),
            ("Exploration", "map"),
            ("Pulsa/internet", "wifi"),
            ("Sewa kos", "house"),
            ("Gym", "figure.strengthtraining.traditional"),
            ("Nabung", "banknote"),
            ("Bahan Karbo", "takeoutbag.and.cup.and.straw"),
            ("Lauk Protein", "fork.knife"),
            ("Sayur", "leaf"),
            ("Buah", "apple.logo"),
            ("Bumbu masak dan pertepungan", "cart"),
            ("Snack/minuman", "cup.and.saucer"),
            ("Makan di luar (makanan berat)", "fork.knife.circle"),
            ("Kondimen kopi", "mug"),
            ("Selfreward", "gift"),
            ("Merch", "sparkles"),
            ("Tita", "person.heart"),
            ("Mama", "heart"),
            ("Perlengkapan mandi", "shower"),
            ("Kebutuhan harus di-refill", "arrow.clockwise"),
            ("Peralatan rumah kecil", "shippingbox"),
            ("Skincare", "drop"),
            ("Makeup", "paintpalette"),
            ("Kebutuhan dadakan", "exclamationmark.triangle")
        ]
        expense.forEach { modelContext.insert(MoneyCategory(name: $0.0, kind: .expense, icon: $0.1)) }

        let income: [(String, String)] = [
            ("Gaji", "briefcase"),
            ("Freelance", "laptopcomputer"),
            ("Bonus", "star"),
            ("Gift", "gift"),
            ("Bisnis", "chart.line.uptrend.xyaxis"),
            ("Investasi", "chart.pie"),
            ("Lainnya", "plus.circle")
        ]
        let incomeCategories = income.map { MoneyCategory(name: $0.0, kind: .income, icon: $0.1) }
        incomeCategories.forEach { modelContext.insert($0) }

        let debt: [(String, String)] = [
            ("Dibayari orang", "person.crop.circle.badge.exclamationmark"),
            ("Bayar barang/jasa", "bag"),
            ("Pinjaman", "doc.text"),
            ("Lainnya", "tag")
        ]
        debt.forEach { modelContext.insert(MoneyCategory(name: $0.0, kind: .debt, icon: $0.1)) }

        seedIncomeSourcePlans(modelContext: modelContext, categories: incomeCategories)
    }

    private func seedIncomeSourcePlans(modelContext: ModelContext, categories: [MoneyCategory]) {
        let incomeCategories = categories.filter { $0.kind == .income }
        for category in incomeCategories {
            let isSalary = category.name.lowercased() == "gaji"
            let amount = isSalary ? 5_730_000.0 : 0.0
            modelContext.insert(IncomeSourcePlan(category: category, monthlyAmount: amount, isIncludedInBudgetPlan: isSalary))
        }
    }
}
