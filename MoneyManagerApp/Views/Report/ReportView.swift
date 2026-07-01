import SwiftUI
import SwiftData

struct ReportView: View {
    @Query(sort: \MoneyTransaction.date, order: .reverse) private var transactions: [MoneyTransaction]
    @State private var viewModel = ReportViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section("Bulan ini") {
                    LabeledContent("Pemasukan", value: MoneyFormat.idr(viewModel.monthlyIncome(transactions: transactions)))
                    LabeledContent("Pengeluaran", value: MoneyFormat.idr(viewModel.monthlyExpense(transactions: transactions)))
                    LabeledContent("Cash Flow", value: MoneyFormat.idr(viewModel.monthlyIncome(transactions: transactions) - viewModel.monthlyExpense(transactions: transactions)))
                }

                Section("Kalender pengeluaran") {
                    ForEach(viewModel.dailySpending(transactions: transactions)) { item in
                        HStack {
                            Text(MoneyCalendar.shortDate(item.date))
                            Spacer()
                            Text(MoneyFormat.idr(item.total))
                                .monospacedDigit()
                        }
                    }
                }
            }
            .navigationTitle("Report")
        }
    }
}
