# Spesifikasi Aplikasi Dagang

## Ringkasan

`aplikasi_dagang` adalah aplikasi kasir offline untuk jualan risol. Aplikasi
berjalan sepenuhnya lokal dengan Flutter, Drift (SQLite), dan tidak memerlukan
jaringan untuk alur kasir.

## Produk

| Varian | Harga |
| --- | ---: |
| Mayonnaise | Rp 3.500 |
| Mentai | Rp 3.500 |
| Bolognese | Rp 3.500 |
| Coklat | Rp 3.500 |
| Matcha | Rp 4.000 |
| Double Cheese | Rp 4.000 |
| Ayam Suwir Pedas | Rp 4.000 |

Produk aktif ditampilkan pada kasir. Produk dinonaktifkan melalui soft delete
dengan `isActive = false`, bukan dihapus permanen.

## Alur Kasir

1. Pengguna mengetuk varian untuk menambah item ke keranjang.
2. Pengguna dapat mengurangi jumlah item melalui tombol minus pada kartu
   varian.
3. Jumlah item dan total keranjang dihitung dari isi keranjang.
4. Pengguna menekan **Bayar** untuk membuka panel **Pembayaran**.
5. Pengguna memilih metode **Tunai** atau **QRIS**.
6. Untuk Tunai, pengguna memasukkan uang pembeli melalui pilihan cepat atau
   input manual.
   - Nominal cepat bersifat akumulasi.
   - `Uang Pas` mengganti nominal dengan total dan keluar dari mode tersebut
     jika pengguna mengetik atau menekan nominal cepat.
   - Tombol reset mengembalikan uang diterima ke 0.
7. Kembalian muncul otomatis sebagai `uang pembeli - total`.
8. Pengguna menekan **Simpan Transaksi**.
9. Setelah berhasil disimpan, keranjang dikosongkan kembali.

## Aturan Pembayaran

- Tombol simpan dinonaktifkan saat keranjang kosong.
- Pada metode Tunai, tombol simpan dinonaktifkan bila uang pembeli kurang dari
  total.
- Pada metode Tunai dengan uang cukup atau pas, kembalian ditampilkan.
- Pada metode QRIS, nominal tagihan ditampilkan dan transaksi dapat disimpan
  tanpa input uang pembeli.
- Jangan menyimpan transaksi bila validasi pembayaran gagal.

## Penyimpanan

- Transaksi dan item-itemnya disimpan dalam satu `transaction()` Drift.
- Jika bagian mana pun gagal, seluruh penyimpanan dibatalkan.
- `TransactionItems.subtotal` menyimpan `quantity * harga saat transaksi`.
- Harga saat transaksi harus dipertahankan untuk riwayat dan rekap, meskipun
  harga produk kemudian berubah.
- Produk hanya soft delete dengan `isActive = false`.

## Halaman

### Kasir

- Menampilkan varian produk dikelompokkan menurut harga.
- Menampilkan jumlah item dan total pada bar checkout tetap.
- Menampilkan panel Pembayaran sebagai bottom sheet.
- Menampilkan pilihan Tunai/QRIS, uang diterima, kembalian, dan tombol
  simpan.

### Rekap Harian

- Menampilkan omzet hari ini, jumlah pcs terjual, dan jumlah transaksi.
- Memisahkan omzet serta jumlah transaksi Tunai dan QRIS.
- Menampilkan varian terlaris dan riwayat transaksi hari ini.
- Riwayat transaksi dapat dibuka untuk melihat detail lengkap.
- Transaksi dapat dibatalkan setelah konfirmasi; item dan record transaksi
  dihapus bersama dalam satu transaksi database.

### Kelola Menu

- Menampilkan daftar varian beserta harga dan status aktif.
- Mendukung tambah dan edit varian.
- Mendukung mengaktifkan atau menonaktifkan varian.
- Produk nonaktif tidak muncul pada kasir tetapi tetap tersimpan.

## Format

- Gunakan `intl` untuk format Rupiah Indonesia, misalnya `Rp 3.500`.
- Gunakan format tanggal dan waktu Indonesia, misalnya `Senin, 28 Des 2026`
  dan `14:32`.
- Semua teks antarmuka menggunakan bahasa Indonesia yang ringkas dan jelas.
