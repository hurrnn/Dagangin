# Dagangin

Dagangin adalah aplikasi kasir offline untuk membantu penjual mengelola
transaksi dan menu jualan. Data disimpan secara lokal di perangkat menggunakan
SQLite; alur utama kasir tidak memerlukan koneksi internet.

## Fitur

- Kasir dengan keranjang, pilihan pembayaran tunai atau QRIS, dan perhitungan
  kembalian.
- Rekap omzet harian, metode pembayaran, varian terlaris, dan riwayat transaksi.
- Kelola menu: tambah, ubah, aktifkan, atau nonaktifkan produk.
- Pencatatan stok hari ini dan persiapan stok besok, dengan koreksi per varian.
- Penyimpanan transaksi dan menu secara lokal.

## Screenshot referensi

Gambar berikut adalah mockup desain, bukan tangkapan layar aplikasi yang sedang
berjalan.

### Kasir

![Mockup halaman kasir](design/aplikasi_dagang/stitch_risol_pos_mobile_app/1._kasir/screen.png)

### Pembayaran berhasil dan uang kurang

![Mockup pembayaran cukup](design/aplikasi_dagang/stitch_risol_pos_mobile_app/2a._pembayaran_cukup/screen.png)

![Mockup pembayaran uang kurang](design/aplikasi_dagang/stitch_risol_pos_mobile_app/2b._pembayaran_uang_kurang/screen.png)

### Rekap harian dan kelola menu

![Mockup rekap harian](design/aplikasi_dagang/stitch_risol_pos_mobile_app/3._rekap_harian/screen.png)

![Mockup kelola menu](design/aplikasi_dagang/stitch_risol_pos_mobile_app/4._kelola_menu/screen.png)

## Menyiapkan signing Android

Jalankan perintah berikut dari folder utama proyek. `keytool` akan meminta
password secara interaktif; ketik sendiri saat diminta. Jangan menambahkan
password ke perintah atau membagikan file keystore.

```powershell
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Buat `android/key.properties` secara lokal dengan isi berikut, lalu ganti nilai
contoh dengan alias dan password yang Anda masukkan di `keytool`:

```properties
storePassword=<password-keystore>
keyPassword=<password-key>
keyAlias=upload
storeFile=app/upload-keystore.jks
```

Jangan commit `android/key.properties` atau file keystore. Keduanya sudah
diabaikan oleh Git.

## Build dan instalasi

Setelah keystore dan `android/key.properties` siap, jalankan dari folder utama:

```powershell
flutter pub get
flutter build apk --release
```

APK berada di `build/app/outputs/flutter-apk/app-release.apk`. Untuk memasang
ke perangkat Android yang terhubung melalui ADB:

```powershell
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
