import Foundation

struct BudgetSnapshot {
    let baseLimit: Double
    let rollover: Double
    let adjustment: Double
    let effectiveLimit: Double
    let spent: Double

    var remaining: Double { effectiveLimit - spent }
    var progress: Double {
        guard effectiveLimit > 0 else { return spent > 0 ? 1 : 0 }
        return min(max(spent / effectiveLimit, 0), 1.2)
    }
    var displayLimit: Double { max(effectiveLimit, 0) }
    var budgetDebt: Double { max(-effectiveLimit, 0) }
}

enum BudgetCalculator {
    static func snapshot(
        for budget: Budget,
        transactions: [MoneyTransaction],
        adjustments: [BudgetAdjustment],
        date: Date = Date(),
        calendar: Calendar = MoneyCalendar.calendar
    ) -> BudgetSnapshot {
        let periodStart = startOfPeriod(for: budget, date: date, calendar: calendar)
        let base = baseLimit(for: budget, periodStart: periodStart, calendar: calendar)
        let rollover = budget.rolloverEnabled
            ? rolloverAmount(for: budget, before: periodStart, transactions: transactions, adjustments: adjustments, calendar: calendar)
            : 0
        let adjustment = adjustmentAmount(for: budget, periodStart: periodStart, adjustments: adjustments, calendar: calendar)
        let effective = base + rollover + adjustment
        let spent = spent(for: budget, transactions: transactions, date: date, calendar: calendar)
        return BudgetSnapshot(baseLimit: base, rollover: rollover, adjustment: adjustment, effectiveLimit: effective, spent: spent)
    }

    static func spent(for budget: Budget, transactions: [MoneyTransaction], date: Date = Date(), calendar: Calendar = MoneyCalendar.calendar) -> Double {
        let start = startOfPeriod(for: budget, date: date, calendar: calendar)
        let end = endOfPeriod(for: budget, date: date, calendar: calendar)
        return spent(for: budget, transactions: transactions, start: start, end: end)
    }

    static func currentPeriodTitle(for budget: Budget, date: Date = Date(), calendar: Calendar = MoneyCalendar.calendar) -> String {
        let start = startOfPeriod(for: budget, date: date, calendar: calendar)
        let endExclusive = endOfPeriod(for: budget, date: date, calendar: calendar)
        let endInclusive = calendar.date(byAdding: .day, value: -1, to: endExclusive) ?? endExclusive
        return "\(MoneyCalendar.shortDate(start)) - \(MoneyCalendar.shortDate(endInclusive))"
    }


    static func monthlyPlannedAllocation(for budget: Budget, monthContaining date: Date = Date(), calendar: Calendar = MoneyCalendar.calendar) -> Double {
        switch budget.mode {
        case .monthly, .weeklyFromMonthly:
            return budget.limit
        case .weeklyFixed:
            return budget.limit * Double(weeklyPeriodCountIntersectingMonth(monthContaining: date, calendar: calendar))
        }
    }

    static func weeklyPeriodCountIntersectingMonth(monthContaining date: Date = Date(), calendar: Calendar = MoneyCalendar.calendar) -> Int {
        weeklyMappingPreview(monthContaining: date, monthlyLimit: 1, calendar: calendar).count
    }

    static func weeklyMappingPreview(monthContaining date: Date = Date(), monthlyLimit: Double, calendar: Calendar = MoneyCalendar.calendar) -> [(String, Double)] {
        let monthStart = MoneyCalendar.startOfMonth(for: date, calendar: calendar)
        let monthEnd = MoneyCalendar.endOfMonth(for: date, calendar: calendar)
        var current = MoneyCalendar.startOfWeek(for: monthStart, calendar: calendar)
        var result: [(String, Double)] = []

        while current < monthEnd {
            let weekStart = current
            let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart
            let rangeStart = maxDate(weekStart, monthStart)
            let rangeEnd = minDate(weekEnd, monthEnd)
            let amount = mappedLimitBetween(monthlyLimit: monthlyLimit, start: rangeStart, end: rangeEnd, calendar: calendar)
            if amount > 0 {
                let monthLastDay = calendar.date(byAdding: .day, value: -1, to: monthEnd) ?? monthEnd
                let weekLastDay = calendar.date(byAdding: .day, value: -1, to: weekEnd) ?? weekEnd
                let labelStart = maxDate(weekStart, monthStart)
                let labelEnd = minDate(weekLastDay, monthLastDay)
                result.append(("\(MoneyCalendar.shortDate(labelStart)) - \(MoneyCalendar.shortDate(labelEnd))", amount))
            }
            current = weekEnd
        }
        return result
    }

    private static func rolloverAmount(
        for budget: Budget,
        before currentStart: Date,
        transactions: [MoneyTransaction],
        adjustments: [BudgetAdjustment],
        calendar: Calendar
    ) -> Double {
        var cursor = startOfPeriod(for: budget, date: budget.createdAt, calendar: calendar)
        var carry = 0.0

        while cursor < currentStart {
            let end = endOfPeriod(for: budget, date: cursor, calendar: calendar)
            let base = baseLimit(for: budget, periodStart: cursor, calendar: calendar)
            let adjustment = adjustmentAmount(for: budget, periodStart: cursor, adjustments: adjustments, calendar: calendar)
            let used = spent(for: budget, transactions: transactions, start: cursor, end: end)
            carry = carry + base + adjustment - used
            cursor = end
        }

        return carry
    }

    private static func spent(for budget: Budget, transactions: [MoneyTransaction], start: Date, end: Date) -> Double {
        guard let budgetCategory = budget.category else { return 0 }
        return transactions
            .filter { tx in
                tx.kind == .expense &&
                tx.category?.persistentModelID == budgetCategory.persistentModelID &&
                tx.date >= start && tx.date < end
            }
            .reduce(0) { $0 + $1.amount }
    }

    private static func adjustmentAmount(for budget: Budget, periodStart: Date, adjustments: [BudgetAdjustment], calendar: Calendar) -> Double {
        adjustments.reduce(0) { total, adjustment in
            guard MoneyCalendar.isSameDay(adjustment.weekStart, periodStart, calendar: calendar) else { return total }
            if adjustment.toBudget?.persistentModelID == budget.persistentModelID { return total + adjustment.amount }
            if adjustment.fromBudget?.persistentModelID == budget.persistentModelID { return total - adjustment.amount }
            return total
        }
    }

    private static func startOfPeriod(for budget: Budget, date: Date, calendar: Calendar) -> Date {
        switch budget.mode {
        case .monthly:
            return MoneyCalendar.startOfMonth(for: date, calendar: calendar)
        case .weeklyFromMonthly, .weeklyFixed:
            return MoneyCalendar.startOfWeek(for: date, calendar: calendar)
        }
    }

    private static func endOfPeriod(for budget: Budget, date: Date, calendar: Calendar) -> Date {
        switch budget.mode {
        case .monthly:
            return MoneyCalendar.endOfMonth(for: date, calendar: calendar)
        case .weeklyFromMonthly, .weeklyFixed:
            return MoneyCalendar.endOfWeek(for: date, calendar: calendar)
        }
    }

    private static func baseLimit(for budget: Budget, periodStart: Date, calendar: Calendar) -> Double {
        switch budget.mode {
        case .monthly:
            return budget.limit
        case .weeklyFixed:
            return budget.limit
        case .weeklyFromMonthly:
            let weekEnd = calendar.date(byAdding: .day, value: 7, to: periodStart) ?? periodStart
            return weeklyMappedLimit(monthlyLimit: budget.limit, weekStart: periodStart, weekEnd: weekEnd, calendar: calendar)
        }
    }

    private static func weeklyMappedLimit(monthlyLimit: Double, weekStart: Date, weekEnd: Date, calendar: Calendar) -> Double {
        mappedLimitBetween(monthlyLimit: monthlyLimit, start: weekStart, end: weekEnd, calendar: calendar)
    }

    private static func mappedLimitBetween(monthlyLimit: Double, start: Date, end: Date, calendar: Calendar) -> Double {
        var day = start
        var total = 0.0
        while day < end {
            guard let range = calendar.range(of: .day, in: .month, for: day) else { break }
            total += monthlyLimit / Double(range.count)
            day = calendar.date(byAdding: .day, value: 1, to: day) ?? end
        }
        return total
    }

    private static func minDate(_ a: Date, _ b: Date) -> Date { a < b ? a : b }
    private static func maxDate(_ a: Date, _ b: Date) -> Date { a > b ? a : b }
}
