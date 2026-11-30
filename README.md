# Kastok

**Kastok** adalah aplikasi kasir sederhana berbasis Flutter yang membantu usaha kecil dan menengah mencatat penjualan, mengelola produk dan stok, serta melihat ringkasan laporan bisnis.

Data disimpan secara lokal menggunakan SQLite, sehingga pencatatan tetap dapat dilakukan langsung dari perangkat tanpa perlu server atau akun khusus.

## Tujuan Aplikasi

Kastok dibuat untuk memudahkan pelaku usaha dalam melakukan pencatatan operasional harian. Aplikasi ini membantu pengguna:

- Melayani pelanggan dengan proses kasir yang cepat dan mudah.
- Mengontrol ketersediaan barang agar stok tidak habis tanpa terpantau.
- Mengetahui produk yang paling laku dan perkembangan omset.
- Mencatat pengeluaran operasional dalam satu aplikasi.
- Mengelola data usaha secara terstruktur dari satu tempat.

## Fitur Utama

### Kasir

- Menampilkan daftar produk berdasarkan kategori.
- Mencari dan memfilter produk.
- Menambahkan atau mengurangi jumlah produk dalam keranjang.
- Mengatur jumlah pembelian secara manual.
- Menghitung total pembayaran dan kembalian.
- Membuat kode transaksi harian secara otomatis.

### Pengelolaan Produk dan Stok

- Menambah, mengubah, dan menghapus produk.
- Menambah foto untuk produk dan kategori.
- Membuat kategori sesuai kebutuhan usaha.
- Menambahkan atau mengurangi stok dengan nominal tertentu.
- Melakukan pencatatan alasan pengurangan stok.
- Menandai produk yang stoknya menipis atau sudah habis.

### Laporan dan Analisis

- Melihat jumlah item dan transaksi hari ini.
- Melihat omset berdasarkan rentang waktu.
- Menampilkan produk terlaris.
- Melihat daftar stok yang menipis.
- Melihat riwayat transaksi beserta waktu pencatatan.
- Mencatat pengeluaran untuk mengetahui laba bersih kas sederhana.

### Pengaturan

- Mengaktifkan tema terang atau gelap.
- Mengelola kategori produk.
- Mengubah informasi profil dan toko.
- Menghapus seluruh data aplikasi melalui konfirmasi.

## Untuk Siapa Aplikasi Ini?

Kastok ditujukan untuk:

- Pemilik warung, toko kelontong, atau minimarket.
- Penjual makanan, minuman, snack, dan produk ritel lainnya.
- UMKM yang membutuhkan pencatatan kasir dan stok sederhana.
- Pengelola usaha kecil yang belum menggunakan sistem kasir berbayar.
- Pengguna yang menginginkan aplikasi sederhana dan dapat digunakan secara lokal.

## Cara Menjalankan Aplikasi

### Persyaratan

Pastikan perangkat telah memiliki:

- Flutter SDK versi sesuai `environment` pada `pubspec.yaml`.
- Android Studio atau editor yang mendukung Flutter, seperti VS Code atau VSCodium.
- Perangkat Android atau emulator untuk pengujian aplikasi.

### Langkah Instalasi

1. Buka terminal pada folder proyek.
2. Ambil dependensi yang dibutuhkan:

   ```bash
   flutter pub get
   ```

3. Jalankan aplikasi:

   ```bash
   flutter run
   ```

4. Pilih perangkat Android atau emulator yang tersedia.

## Teknologi yang Digunakan

- **Flutter** untuk antarmuka aplikasi.
- **Dart** sebagai bahasa pemrograman.
- **SQLite (sqflite)** untuk penyimpanan data lokal.
- **Shared Preferences** untuk menyimpan pengaturan aplikasi.
- **Image Picker** untuk memilih foto produk dan kategori.

## Penyimpanan Data

Seluruh data disimpan pada perangkat pengguna. Menghapus data aplikasi atau menghapus instalasi aplikasi dapat menghilangkan data yang tersimpan. Gunakan fitur penghapusan seluruh data pada menu Pengaturan hanya jika seluruh data lama memang sudah tidak diperlukan.

## Lisensi

Proyek ini dikembangkan sebagai aplikasi bisnis lokal. Penggunaan dan distribusi dapat disesuaikan dengan kebutuhan pemilik proyek.
