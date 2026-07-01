import SwiftUI
import SwiftData

struct TransactionListView: View {
    @Query(sort: \MoneyTransaction.date, order: .reverse) private var transactions: [MoneyTransaction]
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(transactions) { transaction in
                    TransactionRow(transaction: transaction)
                }
            }
            .navigationTitle("Transaksi")
            .toolbar {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
            .sheet(isPresented: $showAdd) { AddTransactionView() }
        }
    }
}
