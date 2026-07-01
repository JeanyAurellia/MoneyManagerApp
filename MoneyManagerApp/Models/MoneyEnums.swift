import Foundation

enum TransactionKind: String, Codable, CaseIterable, Identifiable {
    case expense
    case income
    case walletTransfer
    case debtPayment

    var id: String { rawValue }

    var title: String {
        switch self {
        case .expense: return "Pengeluaran"
        case .income: return "Pemasukan"
        case .walletTransfer: return "Transfer Wallet"
        case .debtPayment: return "Bayar Utang/Piutang"
        }
    }
}

enum PaymentSource: String, Codable, CaseIterable, Identifiable {
    case wallet
    case paidByOther

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wallet: return "Wallet sendiri"
        case .paidByOther: return "Dibayari orang"
        }
    }
}

enum CategoryKind: String, Codable, CaseIterable, Identifiable {
    case expense
    case income
    case debt

    var id: String { rawValue }

    var title: String {
        switch self {
        case .expense: return "Pengeluaran"
        case .income: return "Pemasukan"
        case .debt: return "Utang/Piutang"
        }
    }
}

enum BudgetMode: String, Codable, CaseIterable, Identifiable {
    case monthly
    case weeklyFromMonthly
    case weeklyFixed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .monthly: return "Bulanan"
        case .weeklyFromMonthly: return "Mingguan dari budget bulanan"
        case .weeklyFixed: return "Mingguan tetap"
        }
    }

    var helpText: String {
        switch self {
        case .monthly:
            return "Dipakai langsung untuk satu bulan penuh. Cocok untuk kos, internet, gym, Mama, dan nabung."
        case .weeklyFromMonthly:
            return "Kamu input budget sebulan, sistem memetakan otomatis ke minggu kalender Senin-Minggu."
        case .weeklyFixed:
            return "Nominal yang kamu input dianggap jatah setiap minggu. Cocok untuk Tita."
        }
    }

    var isWeekly: Bool { self != .monthly }
}

enum DebtDirection: String, Codable, CaseIterable, Identifiable {
    case iOwe
    case theyOweMe

    var id: String { rawValue }

    var title: String {
        switch self {
        case .iOwe: return "Utang"
        case .theyOweMe: return "Piutang"
        }
    }
}

enum DebtStatus: String, Codable, CaseIterable {
    case active
    case partial
    case paid

    var title: String {
        switch self {
        case .active: return "Aktif"
        case .partial: return "Sebagian"
        case .paid: return "Lunas"
        }
    }
}

enum OverpaymentChoice: String, Codable, CaseIterable, Identifiable {
    case treat
    case createReceivable

    var id: String { rawValue }

    var title: String {
        switch self {
        case .treat: return "Jadikan traktiran"
        case .createReceivable: return "Jadikan piutang"
        }
    }
}
