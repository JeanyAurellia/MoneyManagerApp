import SwiftUI
import SwiftData

struct IncomeSourceSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \IncomeSourcePlan.createdAt) private var plans: [IncomeSourcePlan]

    @State private var viewModel = IncomeSourceSettingsViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(viewModel.drafts.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 10) {
                            Toggle(viewModel.drafts[index].name, isOn: Binding(
                                get: { viewModel.drafts[index].isIncluded },
                                set: { viewModel.drafts[index].isIncluded = $0 }
                            ))
                            TextField("Nominal bulanan", text: Binding(
                                get: { viewModel.drafts[index].amountText },
                                set: { viewModel.drafts[index].amountText = $0 }
                            ))
                            .keyboardType(.numberPad)
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Income untuk rencana budget")
                } footer: {
                    Text("Aktifkan income yang boleh dipakai sebagai batas budget. Contoh: Gaji aktif Rp5.730.000. Gift boleh diaktifkan kalau kamu memang mau uang gift ikut jadi sumber budget. Piutang tidak masuk di sini.")
                }

                Section("Preview") {
                    HStack {
                        Text("Total sumber dana aktif")
                        Spacer()
                        Text(MoneyFormat.idr(viewModel.totalIncludedIncome()))
                            .monospacedDigit()
                            .fontWeight(.semibold)
                    }
                }
            }
            .navigationTitle("Sumber Dana")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        viewModel.save()
                        dismiss()
                    }
                }
            }
            .onAppear { viewModel.load(plans: plans) }
        }
    }
}
