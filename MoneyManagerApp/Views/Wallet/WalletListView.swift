import SwiftUI
import SwiftData

struct WalletListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Wallet.name) private var wallets: [Wallet]
    @State private var activeSheet: WalletSheet?

    private enum WalletSheet: Identifiable {
        case add
        case edit(Wallet)

        var id: String {
            switch self {
            case .add:
                return "add"
            case .edit(let wallet):
                return wallet.uid
            }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(wallets) { wallet in
                    Button {
                        activeSheet = .edit(wallet)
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
            .toolbar { Button { activeSheet = .add } label: { Image(systemName: "plus") } }
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .add:
                    AddWalletView()
                case .edit(let wallet):
                    AddWalletView(wallet: wallet)
                }
            }
        }
    }

    private func delete(_ wallet: Wallet) {
        guard wallets.count > 1 else { return }
        modelContext.delete(wallet)
    }
}
