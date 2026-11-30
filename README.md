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

## Cara Penggunaan Aplikasi

### 1. Mengatur Profil Toko & Kategori Awal

1. Buka menu **Sidebar** melalui ikon garis tiga di pojok kiri atas, atau ketuk **foto profil** pada kartu selamat datang di tab **Kasir**.
2. Pilih **Edit Profil** untuk mengisi nama kasir, nama toko, alamat toko, dan foto profil.
3. Buka **Pengaturan** dari sidebar, lalu tekan **Tambah** pada bagian **Kategori Produk** untuk membuat kategori (opsional: tambahkan foto kategori).

### 2. Menambah & Mengelola Stok Produk (Tab Stok)

1. Buka tab **Stok** pada navigasi bawah.
2. Tekan tombol **Tambah Produk** di kanan bawah:
   - Pilih **Produk Baru** untuk mendaftarkan barang baru (foto, nama, harga, stok awal, stok minimum, dan kategori).
   - Pilih **Produk Sudah Ada** untuk menambah jumlah stok barang yang sudah terdaftar.
3. Gunakan tombol **+10** pada setiap kartu produk untuk menambah stok secara cepat, atau ketuk kartu produk untuk mengubah detail maupun menghapus produk.
4. Tekan tombol **Kurangi Stok** apabila ada stok keluar di luar penjualan (misalnya barang **Rusak**, **Kadaluarsa**, **Hilang**, atau **Lainnya**).
5. Produk dengan jumlah stok kurang dari atau sama dengan stok minimum akan otomatis ditandai **Menipis** atau **Habis**.

### 3. Melayani Transaksi Penjualan (Tab Kasir)

1. Buka tab **Kasir** pada navigasi bawah.
2. Pilih kategori di bagian atas atau gunakan kolom pencarian dan tombol filter untuk menemukan produk.
3. Ketuk kartu produk atau tombol **+** untuk memasukkan item ke keranjang:
   - Gunakan tombol **-** / **+** untuk mengubah jumlah per 1 item.
   - Ketuk **angka jumlah** di tengah stepper untuk mengetik jumlah pesanan secara manual.
4. Ketuk bilah keranjang berwarna gelap di bagian bawah layar untuk membuka halaman pembayaran.
5. Masukkan nominal uang bayar (atau pilih tombol cepat **Uang pas**, **Rp50.000**, atau **Rp100.000**), periksa kembalian, lalu tekan **Bayar**.
6. Stok produk otomatis berkurang dan transaksi tersimpan ke riwayat harian.

### 4. Memantau Laporan & Mencatat Pengeluaran (Tab Laporan)

1. Buka tab **Laporan** pada navigasi bawah untuk melihat jumlah item terjual dan total transaksi hari ini.
2. Pada kartu **Total omset**, pilih rentang waktu (**1 Jam**, **1 Hari**, **1 Minggu**, **1 Bulan**, atau **1 Tahun**) untuk memantau grafik penjualan.
3. Gunakan **Filter Kategori** untuk melihat daftar **Item Terlaris** dan **Stok Menipis** per kategori.
4. Pada bagian **Catatan Pengeluaran**, tekan **+ Catat** untuk mencatat biaya bahan, operasional, gaji, atau lainnya agar selisih **Omset - pengeluaran** langsung terhitung.
5. Gulir ke bawah untuk melihat **Riwayat Transaksi** terbaru lengkap dengan kode struk dan nominal kembalian.

### 5. Mengatur Tema & Reset Data

1. Buka **Sidebar -> Pengaturan**.
2. Pilih mode tampilan **Terang** atau **Gelap**.
3. Jika ingin mengosongkan seluruh data produk, kategori, transaksi, pengeluaran, dan profil, tekan **Hapus Semua Data** lalu konfirmasi.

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

3. (Opsional) Jika mengubah ikon aplikasi pada `assets/icon/app_icon.jpg`, perbarui ikon launcher Android dengan:

   ```bash
   dart run flutter_launcher_icons
   ```

4. Jalankan aplikasi:

   ```bash
   flutter run
   ```

5. Pilih perangkat Android atau emulator yang tersedia.

## Download
link download (DEMO) via mediafire:
https://www.mediafire.com/file/dbfz3z02icbtxlt/kastok_demo.apk/file

## Teknologi yang Digunakan

- **Flutter** untuk antarmuka aplikasi.
- **Dart** sebagai bahasa pemrograman.
- **SQLite (`sqflite`)** untuk penyimpanan data lokal.
- **Shared Preferences** untuk menyimpan pengaturan aplikasi.
- **Image Picker** untuk memilih foto produk dan kategori.
- **Flutter Launcher Icons** untuk menghasilkan ikon aplikasi Android.

## Penyimpanan Data

Seluruh data disimpan pada perangkat pengguna. Menghapus data aplikasi atau menghapus instalasi aplikasi dapat menghilangkan data yang tersimpan. Gunakan fitur penghapusan seluruh data pada menu Pengaturan hanya jika seluruh data lama memang sudah tidak diperlukan.

## Lisensi

Proyek ini dikembangkan sebagai aplikasi bisnis lokal. Penggunaan dan distribusi dapat disesuaikan dengan kebutuhan pemilik proyek.
