import SwiftUI
import SwiftData

struct DebtListView: View {
    @Query(sort: \DebtRecord.createdAt, order: .reverse) private var debts: [DebtRecord]
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
                Section("Utang") {
                    ForEach(debts.filter { $0.direction == .iOwe }) { debt in
                        NavigationLink { DebtDetailView(debt: debt) } label: { DebtRow(debt: debt) }
                    }
                }
                Section("Piutang") {
                    ForEach(debts.filter { $0.direction == .theyOweMe }) { debt in
                        NavigationLink { DebtDetailView(debt: debt) } label: { DebtRow(debt: debt) }
                    }
                }
            }
            .navigationTitle("Utang & Piutang")
            .toolbar { Button { showAdd = true } label: { Image(systemName: "plus") } }
            .sheet(isPresented: $showAdd) { AddDebtView() }
        }
    }
}

struct DebtRow: View {
    let debt: DebtRecord

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(debt.personName).font(.headline)
                Text(debt.status.title).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(MoneyFormat.idr(debt.remainingAmount))
                .font(.subheadline.monospacedDigit().weight(.semibold))
        }
    }
}
