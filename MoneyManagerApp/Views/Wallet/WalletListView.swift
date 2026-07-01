import SwiftUI
import SwiftData

struct WalletListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Wallet.name) private var wallets: [Wallet]
    @State private var showAdd = false
    @State private var selectedWallet: Wallet?

    var body: some View {
        NavigationStack {
            List {
                ForEach(wallets) { wallet in
                    Button {
                        selectedWallet = wallet
                    } label: {
                        HStack {
                            Image(systemName: wallet.icon)
                                .frame(width: 36, height: 36)
                                .background(.thinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading) {
                                Text(wallet.name).font(.headline)
                                Text(MoneyFormat.idr(wallet.balance)).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            delete(wallet)
                        } label: {
                            Label("Hapus", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle("Wallet")
            .toolbar { Button { showAdd = true } label: { Image(systemName: "plus") } }
            .sheet(isPresented: $showAdd) { AddWalletView() }
            .sheet(item: $selectedWallet) { wallet in
                AddWalletView(wallet: wallet)
            }
        }
    }

    private func delete(_ wallet: Wallet) {
        guard wallets.count > 1 else { return }
        modelContext.delete(wallet)
    }
}
