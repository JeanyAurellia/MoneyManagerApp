import SwiftUI

struct TransactionRow: View {
    let transaction: MoneyTransaction

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.title3)
                .foregroundStyle(iconColor)
                .frame(width: 36, height: 36)
                .background(iconColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.title)
                    .font(.headline)
                Text(transaction.category?.name ?? transaction.kind.title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(prefix + MoneyFormat.idr(transaction.amount))
                .font(.subheadline.monospacedDigit().weight(.semibold))
        }
    }

    private var iconName: String {
        switch transaction.kind {
        case .expense: return "arrow.up.circle"
        case .income: return "arrow.down.circle"
        case .walletTransfer: return "arrow.left.arrow.right"
        case .debtPayment: return "checkmark.circle"
        }
    }

    private var iconColor: Color {
        switch transaction.kind {
        case .income: return .green
        case .expense: return .orange
        case .walletTransfer: return .blue
        case .debtPayment: return .purple
        }
    }

    private var prefix: String {
        switch transaction.kind {
        case .income: return "+"
        case .expense, .walletTransfer, .debtPayment: return ""
        }
    }
}
