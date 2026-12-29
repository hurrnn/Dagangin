# Aturan Pengembangan Aplikasi Dagang

Dokumen ini wajib dibaca dan diikuti sebelum menambah atau mengubah kode.

## Arsitektur

- Gunakan arsitektur **feature-first**.
- Struktur utama:
  - `lib/core/` untuk utilitas, tema, konstanta, dan layanan bersama.
  - `lib/features/` untuk fitur mandiri.
  - Fitur saat ini: `pos`, `recap`, `menu`, `stock`, dan `backup`.
- Jangan meletakkan logika fitur khusus pada `lib/core/`.
- Pecah fitur menjadi `data/`, `domain/`, `presentation/`, atau folder yang lebih
  spesifik bila diperlukan. Gunakan nama folder yang jelas dan konsisten.

## Batas Ukuran File

- Maksimal **200 baris per file yang ditulis manual**.
- File hasil generate, seperti `*.g.dart`, dikecualikan.
- Jika sebuah file mendekati 200 baris, pecah menjadi `widgets/`,
  `controllers/`, helper, atau file lain yang bertanggung jawab pada satu hal.
- Jangan menggabungkan UI, query database, dan logika bisnis dalam satu file
  hanya untuk menghindari pemecahan.

## State dan UI

- Gunakan `StatefulWidget`, `ValueNotifier`, dan `Stream`.
- Jangan gunakan Riverpod, Bloc, atau GetX.
- Jangan menjalankan query Drift di dalam `build()`.
- Jangan menghitung total, kembalian, atau logika bisnis lain di dalam
  `build()`. Hitung melalui controller/helper/service lalu tampilkan hasilnya.
- Pastikan `build()` hanya menyusun UI dan membaca state yang sudah siap.

## Tech Stack

- Flutter.
- Drift (SQLite) untuk penyimpanan lokal 100% offline.
- `intl` untuk format Rupiah dan tanggal/waktu Indonesia.
- Tidak boleh bergantung pada API, jaringan, atau layanan cloud untuk operasi
  inti aplikasi.

## Database dan Transaksi

- Simpan transaksi dan seluruh item transaksi dalam satu `transaction()`
  Drift.
- Jika penyimpanan transaksi atau salah satu item gagal, seluruh operasi
  harus dibatalkan.
- `TransactionItems.subtotal` wajib menyimpan hasil hitung pada saat transaksi,
  yaitu `quantity * harga saat transaksi`.
- Jangan mengambil harga produk saat ini untuk menghitung ulang subtotal
  transaksi lama.
- Produk tidak boleh di-hard delete. Nonaktifkan produk dengan
  `isActive = false` (soft delete).

## Kualitas

- Gunakan nama yang jelas dan konsisten dengan bahasa domain aplikasi.
- Hindari duplikasi; ekstrak helper/widget yang dipakai ulang.
- Tambahkan pengujian untuk perubahan perilaku yang penting.
- Jangan mengubah `pubspec.yaml` tanpa persetujuan eksplisit.
- Jangan menulis kode aplikasi sebelum dokumentasi dan struktur proyek
  disetujui.
