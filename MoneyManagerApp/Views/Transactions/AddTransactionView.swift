import SwiftUI
import SwiftData

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Wallet.name) private var wallets: [Wallet]
    @Query(sort: \MoneyCategory.name) private var categories: [MoneyCategory]

    @State private var viewModel = AddTransactionViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Picker("Jenis", selection: $viewModel.kind) {
                    Text("Pengeluaran").tag(TransactionKind.expense)
                    Text("Pemasukan").tag(TransactionKind.income)
                }

                Section("Detail") {
                    TextField("Nama transaksi", text: $viewModel.title)
                    TextField("Nominal", text: $viewModel.amount)
                        .keyboardType(.numberPad)
                    DatePicker("Tanggal", selection: $viewModel.date, displayedComponents: .date)
                    Picker("Kategori", selection: $viewModel.selectedCategoryID) {
                        Text("Pilih kategori").tag("")
                        ForEach(viewModel.filteredCategories(from: categories)) { category in
                            Text(category.name).tag(category.uid)
                        }
                    }
                }

                if viewModel.kind == .expense {
                    Section("Dibayar Pakai") {
                        Picker("Sumber", selection: $viewModel.paymentSource) {
                            ForEach(PaymentSource.allCases) { source in
                                Text(source.title).tag(source)
                            }
                        }

                        if viewModel.paymentSource == .wallet {
                            walletPicker
                        } else {
                            TextField("Nama orang yang bayarin", text: $viewModel.payerName)
                            Text("Budget tetap berkurang, wallet tidak berkurang, dan sistem otomatis membuat utang.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Section("Masuk Ke") { walletPicker }
                }

                Section("Catatan") {
                    TextField("Opsional", text: $viewModel.note)
                }
            }
            .navigationTitle("Tambah Transaksi")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        viewModel.save(modelContext: modelContext, wallets: wallets, categories: categories)
                        dismiss()
                    }
                    .disabled(!viewModel.canSave(wallets: wallets, categories: categories))
                }
            }
            .onAppear { viewModel.setDefaults(wallets: wallets, categories: categories) }
            .onChange(of: viewModel.kind) { _, _ in
                viewModel.resetCategoryIfNeeded(categories: categories)
            }
        }
    }

    private var walletPicker: some View {
        Picker("Wallet", selection: $viewModel.selectedWalletID) {
            Text("Pilih wallet").tag("")
            ForEach(wallets) { wallet in
                Text(wallet.name).tag(wallet.uid)
            }
        }
    }
}
