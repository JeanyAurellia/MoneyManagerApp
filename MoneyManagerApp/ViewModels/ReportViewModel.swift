import Foundation
import Observation

struct DailySpending: Identifiable {
    let id = UUID()
    let date: Date
    let total: Double
}

@Observable
final class ReportViewModel {
    func monthlyIncome(transactions: [MoneyTransaction], date: Date = Date()) -> Double {
        transactionsInCurrentMonth(transactions, date: date)
            .filter { $0.kind == .income }
            .reduce(0) { $0 + $1.amount }
    }

    func monthlyExpense(transactions: [MoneyTransaction], date: Date = Date()) -> Double {
        transactionsInCurrentMonth(transactions, date: date)
            .filter { $0.kind == .expense }
            .reduce(0) { $0 + $1.amount }
    }

    func dailySpending(transactions: [MoneyTransaction], date: Date = Date()) -> [DailySpending] {
        let expenses = transactionsInCurrentMonth(transactions, date: date).filter { $0.kind == .expense }
        let grouped = Dictionary(grouping: expenses) { tx in
            MoneyCalendar.calendar.startOfDay(for: tx.date)
        }
        return grouped
            .map { DailySpending(date: $0.key, total: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.date < $1.date }
    }

    private func transactionsInCurrentMonth(_ transactions: [MoneyTransaction], date: Date) -> [MoneyTransaction] {
        let start = MoneyCalendar.startOfMonth(for: date)
        let end = MoneyCalendar.endOfMonth(for: date)
        return transactions.filter { $0.date >= start && $0.date < end }
    }
}
