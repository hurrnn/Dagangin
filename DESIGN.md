# Desain UI Aplikasi Dagang

## Sumber Desain

Dokumen ini dirangkum dari:

- `design/aplikasi_dagang/stitch_risol_pos_mobile_app/kasir_risol_design_system.md`
- `design/aplikasi_dagang/stitch_risol_pos_mobile_app/1._kasir/code.html`
- `design/aplikasi_dagang/stitch_risol_pos_mobile_app/2a._pembayaran_cukup/code.html`
- `design/aplikasi_dagang/stitch_risol_pos_mobile_app/2b._pembayaran_uang_kurang/code.html`
- `design/aplikasi_dagang/stitch_risol_pos_mobile_app/3._rekap_harian/code.html`
- `design/aplikasi_dagang/stitch_risol_pos_mobile_app/4._kelola_menu/code.html`

Gambar `screen.png` pada setiap folder digunakan sebagai referensi visual.

## Prinsip Visual

- Gaya: high-contrast utilitarian minimalism.
- Target: Android mobile dengan viewport 390px dan penggunaan satu tangan.
- Prioritas: keterbacaan cepat, target sentuh besar, dan umpan balik langsung.
- Hindari dekorasi berlebihan, blur, dan glassmorphism.
- Gunakan kartu putih di atas kanvas abu-abu pucat dengan border tipis.
- Kontrol interaktif minimal berukuran 48px; aksi utama berada dekat bagian
  bawah layar.

## Palet Warna

| Token | Nilai | Penggunaan |
| --- | --- | --- |
| `accent` | `#EA580C` | Aksi besar, border aktif, indikator aktif |
| `primary` | `#C2410C` | CTA utama dan navigasi aktif |
| `on-primary` | `#FFFFFF` | Teks pada primary |
| `surface` | `#F8F9FA` | Kanvas aplikasi |
| `surface-card` | `#FFFFFF` | Kartu dan panel |
| `surface-container` | `#F1F5F9` | Area netral/sekunder |
| `surface-container-high` | `#E2E8F0` | Disabled atau latar tinggi |
| `on-surface` | `#0F172A` | Teks utama |
| `on-surface-variant` | `#475569` | Teks sekunder |
| `outline` | `#94A3B8` | Outline |
| `outline-variant` | `#E2E8F0` | Border struktural |
| `success` | `#047857` | Pembayaran cukup dan kembalian |
| `success-container` | `#ECFDF5` | Latar status berhasil |
| `error` | `#DC2626` | Uang kurang dan destructive |
| `error-container` | `#FEF2F2` | Latar status error |

## Tipografi

- Font: Plus Jakarta Sans.
- Teks antarmuka 100% bahasa Indonesia.
- Gunakan `tabular-nums` untuk harga, total, jumlah, dan waktu.
- Peran utama:
  - Display mobile: 30px/36px, berat 800.
  - Headline: 20–24px, berat 700.
  - Title: 15–18px, berat 700.
  - Body: 13–15px, berat 500.
  - Label: 12–15px, berat 600–700.
- Format mata uang: `Rp 3.500`, `Rp 11.000`, dan seterusnya.

## Spacing, Shape, dan Motion

- Gunakan grid 4px/8px.
- Spacing utama: 4, 8, 12, 16, 20, dan 24px.
- Margin halaman: 16px.
- Corner radius: 8px, 12px, 14px, 16px, dan 24px.
- Border normal: 1px; kartu terpilih menggunakan border 2px berwarna accent.
- Elevasi lebih banyak menggunakan tonal contrast dan border daripada shadow.
- Motion singkat: state change 100ms, surface enter 200ms, surface exit 150ms.

## Navigasi

Navigasi bawah tetap memiliki tiga tab:

1. **Kasir** — ikon `point_of_sale`.
2. **Rekap** — ikon `receipt_long`.
3. **Menu** — ikon `restaurant_menu`.

Tab aktif menggunakan warna primary dan ikon terisi.

## Halaman Kasir

- Header sticky berisi judul **Kasir Risol**, tanggal, dan badge **Buka**.
- Produk dikelompokkan dalam bagian **Rp 3.500** dan **Rp 4.000**.
- Setiap varian berupa kartu dua kolom dengan nama, harga, badge jumlah, dan
  tombol minus.
- Kartu aktif memiliki border accent dan badge jumlah.
- Bottom checkout tetap menampilkan jumlah item dan total.
- Tombol **Bayar** dinonaktifkan saat keranjang kosong.
- Panel **Pembayaran** muncul sebagai bottom sheet dengan latar kasir
  terdim.

## Panel Pembayaran

- Header menampilkan ringkasan item dan tombol tutup.
- Total tagihan ditampilkan besar pada kartu ringkas.
- Segmented control memilih **Tunai** atau **QRIS**.
- Tunai menampilkan grid 3 x 3: `500`, `1.000`, `2.000`, `5.000`,
  `10.000`, `20.000`, `50.000`, `100.000`, dan `Uang Pas`.
- Nominal cepat bersifat akumulasi; `Uang Pas` bersifat set dan `x` mereset
  uang diterima ke 0.
- Input **Uang Diterima** menerima angka manual.
- Jika uang cukup, kotak kembalian berwarna hijau dan menampilkan
  `Kembalian Rp ...`.
- Jika uang kurang, kotak status berwarna merah dan menampilkan
  `Uang Kurang Rp ...`.
- Tombol **Simpan Transaksi** aktif hanya bila pembayaran valid.
- QRIS menampilkan informasi pembayaran statis dan nominal yang harus sesuai.

## Halaman Rekap Harian

- Header sticky berisi judul **Rekap Harian**, tanggal, dan jumlah transaksi.
- Kartu utama menampilkan **Total Omzet Hari Ini** serta pcs terjual.
- Dua kartu menampilkan omzet dan jumlah transaksi Tunai/QRIS.
- Bagian **Varian Terlaris** menampilkan peringkat varian dan jumlah pcs.
- Bagian **Riwayat Transaksi** menampilkan waktu, metode, dan nominal.
- Menekan transaksi membuka detail lengkap dan opsi batalkan dengan dialog
  konfirmasi.
- Navigasi bawah tetap tersedia.

## Halaman Kelola Menu

- Header sticky berisi judul **Kelola Menu**, jumlah varian, dan tombol
  **Tambah**.
- Setiap kartu menampilkan nama, harga, tombol edit, dan switch aktif/nonaktif.
- Produk nonaktif ditandai teks `Nonaktif`, warna teks lebih redup, dan switch
  mati.
- Navigasi bawah tetap tersedia.

## Komponen dan Status

- Tombol primary menggunakan warna primary dengan teks putih.
- Tombol disabled menggunakan surface-container-high dan teks sekunder.
- Status success menggunakan success/success-container.
- Status error menggunakan error/error-container.
- Switch aktif menggunakan primary; switch nonaktif menggunakan
  surface-container-high.
- Gunakan ikon Material Symbols Outlined sesuai konteks.
