import SwiftUI
import SwiftData

struct AddWalletView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AddWalletViewModel

    var wallet: Wallet? = nil

    init(wallet: Wallet? = nil) {
        self.wallet = wallet
        _viewModel = State(initialValue: AddWalletViewModel(wallet: wallet))
    }

    private var isEditing: Bool { wallet != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Wallet") {
                    TextField("Nama wallet", text: $viewModel.name)
                    TextField("Saldo", text: $viewModel.balance)
                        .keyboardType(.numberPad)
                    Picker("Icon", selection: $viewModel.icon) {
                        Text("Wallet").tag("wallet.pass")
                        Text("Cash").tag("banknote")
                        Text("Bank").tag("building.columns")
                        Text("Card").tag("creditcard")
                    }
                }

                if isEditing {
                    Section {
                        Text("Mengubah saldo wallet akan langsung mengubah saldo sekarang. Riwayat transaksi lama tidak ikut berubah.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Wallet" : "Tambah Wallet")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        viewModel.save(modelContext: modelContext, wallet: wallet)
                        dismiss()
                    }
                }
            }
        }
    }
}
