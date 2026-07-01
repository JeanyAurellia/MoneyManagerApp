import SwiftUI
import SwiftData

struct DebtDetailView: View {
    let debt: DebtRecord
    @State private var showPay = false

    var body: some View {
        List {
            Section("Ringkasan") {
                LabeledContent("Nama", value: debt.personName)
                LabeledContent("Jenis", value: debt.direction.title)
                LabeledContent("Nominal awal", value: MoneyFormat.idr(debt.originalAmount))
                LabeledContent("Sisa", value: MoneyFormat.idr(debt.remainingAmount))
                LabeledContent("Status", value: debt.status.title)
                if let dueDate = debt.dueDate {
                    LabeledContent("Jatuh tempo", value: MoneyCalendar.shortDate(dueDate))
                }
            }

            Section {
                Button("Bayar / Catat Pembayaran") { showPay = true }
                    .disabled(debt.status == .paid)
            }
        }
        .navigationTitle(debt.personName)
        .sheet(isPresented: $showPay) { PayDebtView(debt: debt) }
    }
}
