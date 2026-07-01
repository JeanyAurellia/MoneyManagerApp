import Foundation

enum MoneyCalendar {
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "id_ID")
        calendar.firstWeekday = 2 // Senin
        return calendar
    }

    static func startOfWeek(for date: Date, calendar: Calendar = MoneyCalendar.calendar) -> Date {
        let interval = calendar.dateInterval(of: .weekOfYear, for: date)
        return interval?.start ?? calendar.startOfDay(for: date)
    }

    static func endOfWeek(for date: Date, calendar: Calendar = MoneyCalendar.calendar) -> Date {
        let start = startOfWeek(for: date, calendar: calendar)
        return calendar.date(byAdding: .day, value: 7, to: start) ?? date
    }

    static func startOfMonth(for date: Date, calendar: Calendar = MoneyCalendar.calendar) -> Date {
        let interval = calendar.dateInterval(of: .month, for: date)
        return interval?.start ?? calendar.startOfDay(for: date)
    }

    static func endOfMonth(for date: Date, calendar: Calendar = MoneyCalendar.calendar) -> Date {
        let start = startOfMonth(for: date, calendar: calendar)
        return calendar.date(byAdding: .month, value: 1, to: start) ?? date
    }

    static func isSameDay(_ a: Date, _ b: Date, calendar: Calendar = MoneyCalendar.calendar) -> Bool {
        calendar.isDate(a, inSameDayAs: b)
    }

    static func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }
}
