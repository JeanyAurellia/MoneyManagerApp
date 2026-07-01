import SwiftUI
import SwiftData

struct PayDebtView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Wallet.name) private var wallets: [Wallet]

    let debt: DebtRecord
    @State private var viewModel = PayDebtViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Pembayaran") {
                    TextField("Nominal", text: $viewModel.amount)
                        .keyboardType(.numberPad)
                    TextField("Deskripsi, contoh: makanan pacar", text: $viewModel.descriptionText)
                    Picker("Wallet", selection: $viewModel.walletID) {
                        Text("Pilih wallet").tag("")
                        ForEach(wallets) { wallet in Text(wallet.name).tag(wallet.uid) }
                    }
                    Text("Kalau ini membayar makanan/barang milik orang yang kamu utangi, budget pribadimu tidak berkurang. Ini hanya pelunasan utang.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                let overpayment = viewModel.overpayment(for: debt)
                if overpayment > 0 {
                    Section("Pembayaran Melebihi Sisa Utang") {
                        Text("Kelebihan: \(MoneyFormat.idr(overpayment))")
                        Picker("Perlakukan sebagai", selection: $viewModel.overpaymentChoice) {
                            ForEach(OverpaymentChoice.allCases) { choice in Text(choice.title).tag(choice) }
                        }
                    }
                }
            }
            .navigationTitle("Bayar")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        viewModel.save(modelContext: modelContext, wallets: wallets, debt: debt)
                        dismiss()
                    }
                    .disabled(viewModel.numericAmount <= 0 || viewModel.selectedWallet(from: wallets) == nil)
                }
            }
            .onAppear { viewModel.setDefaults(wallets: wallets, debt: debt) }
        }
    }
}
