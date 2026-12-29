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

### Rekap

- Pilihan periode: Harian, Mingguan (Senin-Minggu), dan Bulanan.
- Tombol sebelumnya/berikutnya berpindah satu hari, minggu, atau bulan; periode
  mendatang tidak dapat dipilih.
- Menampilkan total omzet, pcs terjual, jumlah transaksi, omzet Tunai dan QRIS,
  varian terlaris, serta riwayat transaksi pada periode terpilih.
- Periode Mingguan dan Bulanan juga menampilkan omzet tiap hari dengan daftar
  dan bar sederhana.
- Transaksi yang dibatalkan tidak masuk hitungan rekap.
- Mengubah periode hanya membaca data dan tidak mengubah atau menghapus
  transaksi lama.
- Riwayat transaksi dapat dibuka untuk melihat detail lengkap.
- Transaksi dapat dibatalkan setelah konfirmasi; item dan record transaksi
  dihapus bersama dalam satu transaksi database.

### Kelola Menu

- Menampilkan daftar varian beserta harga dan status aktif.
- Mendukung tambah dan edit varian.
- Mendukung mengaktifkan atau menonaktifkan varian.
- Produk nonaktif tidak muncul pada kasir tetapi tetap tersimpan.

### Stok Harian

- Halaman **Stok Hari Ini** dibuka dari tombol pada header Kasir.
- Jumlah risol dibuat dicatat dan dapat dikoreksi untuk setiap varian dan
  tanggal lokal.
- Entri stok tiap tanggal tersimpan sebagai riwayat; hari baru tidak memakai
  jumlah produksi dari hari sebelumnya.
- Sisa varian yang stoknya dicatat adalah jumlah dibuat dikurangi jumlah
  terjual pada tanggal yang sama. Transaksi yang dibatalkan tidak dihitung.
- Ringkasan total dibuat, terjual, dan sisa hanya menjumlahkan varian yang
  stoknya sudah dicatat. Varian yang belum dicatat tetap dapat dijual seperti
  biasa dan tidak mengurangi total stok tercatat.
- Kartu varian di Kasir menampilkan sisa atau **Habis** bila sisanya nol.
  Pesanan yang melebihi sisa menampilkan peringatan, tetapi tetap dapat dijual.
- Perubahan stok tidak mengubah atau menghapus transaksi maupun riwayat lama.

### Cadangan Data

- Ekspor menu, transaksi, item transaksi, stok harian, dan nama usaha ke satu
  file JSON terversi yang memiliki checksum dan dapat dibagikan.
- Impor menerima hanya format/versi yang didukung dan memvalidasi checksum,
  struktur, nilai, serta relasi sebelum menulis data.
- Impor ditolak jika database lokal sudah memiliki transaksi.
- Seluruh data cadangan, termasuk nama usaha, diterapkan dalam satu transaksi
  Drift; kegagalan validasi atau penyimpanan tidak boleh meninggalkan data
  parsial.
- Produk yang hanya ada di database tujuan dinonaktifkan, bukan dihapus.
- Nama usaha lama dari SharedPreferences dimigrasikan ke Drift tanpa menghapus
  nilai preferensi yang ada.

## Rilis Android

- Versi aplikasi: `1.1.0+3`.
- Flavor `transisi`: application ID `com.example.aplikasi_dagang`, label
  **Dagangin Lama**, dan APK release ditandatangani kunci debug agar dapat
  memperbarui instalasi v1.0.0.
- Flavor `resmi`: application ID `com.hurrnn.dagangin`, label **Dagangin**, dan
  APK release ditandatangani kunci rilis dari `android/key.properties`.
- Migrasi Drift harus mempertahankan data dari schema versi 1 pada tag
  `v1.0.0`.

## Format

- Gunakan `intl` untuk format Rupiah Indonesia, misalnya `Rp 3.500`.
- Gunakan format tanggal dan waktu Indonesia, misalnya `Senin, 28 Des 2026`
  dan `14:32`.
- Semua teks antarmuka menggunakan bahasa Indonesia yang ringkas dan jelas.
