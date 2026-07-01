# MoneyManagerApp

Starter app SwiftUI + SwiftData + MVVM untuk manajemen uang personal.

## Fitur utama
- Wallet: tambah, edit nama/icon/saldo, hapus wallet.
- Transaksi income dan expense.
- Expense bisa dibayar dari wallet sendiri atau dibayari orang lain.
- Jika expense dibayari orang lain, budget tetap berkurang dan sistem otomatis membuat utang.
- Budget bulanan, mingguan dari budget bulanan, dan mingguan tetap.
- Mingguan memakai kalender asli Senin–Minggu.
- Rollover aktif: sisa dan minus dibawa ke periode berikutnya.
- Pindah budget hanya untuk minggu ini.
- Budget dibandingkan dengan sumber income yang dipilih, bukan lagi angka gaji terpisah.
- Default sumber income: Gaji Rp5.730.000 aktif.
- Income lain seperti Gift, Bonus, Freelance, Bisnis, Investasi bisa diaktifkan sebagai sumber budget.
- Piutang tidak dihitung sebagai sumber budget.

## Catatan run
Karena schema SwiftData berubah, hapus app lama dari iPhone/simulator sebelum menjalankan versi ini.
