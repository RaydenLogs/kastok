<div align="center">

# Kastok

**Aplikasi kasir dan manajemen stok barang berbasis Flutter untuk usaha kecil dan menengah**

![Versi](https://img.shields.io/badge/versi-0.5.0--alpha.1-orange)
![Build](https://img.shields.io/badge/build-6-lightgrey)
![Status](https://img.shields.io/badge/status-prototype-yellow)
![Flutter](https://img.shields.io/badge/Flutter-Dart%203-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)
![Data](https://img.shields.io/badge/data-lokal%20(SQLite)-blue)

</div>

---

## Daftar Isi

1. [Tentang Aplikasi](#tentang-aplikasi)
2. [Status dan Batasan Versi Demo](#status-dan-batasan-versi-demo)
3. [Daftar Fitur yang Sudah Ada](#daftar-fitur-yang-sudah-ada)
4. [Peta Navigasi dan Alur Aplikasi](#peta-navigasi-dan-alur-aplikasi)
5. [Panduan untuk Developer](#panduan-untuk-developer)
6. [Panduan untuk Tester](#panduan-untuk-tester)
7. [Menjalankan dan Menguji Aplikasi](#menjalankan-dan-menguji-aplikasi)

---

## Tentang Aplikasi

**Kastok** membantu pemilik usaha kecil dan menengah mencatat penjualan, mengelola produk dan stok, mencatat pengeluaran dan catatan toko, serta memantau ringkasan laporan bisnis. Seluruh data disimpan secara **lokal di perangkat** menggunakan SQLite dan SharedPreferences, sehingga aplikasi bekerja penuh tanpa koneksi internet dan tanpa akun.

| Aspek | Keterangan |
|---|---|
| **Sasaran pengguna** | Pemilik warung, toko kelontong, minimarket, penjual makanan/minuman, dan UMKM |
| **Masalah yang diselesaikan** | Pencatatan kasir manual yang rawan salah hitung, stok habis tanpa terpantau, serta omset dan pengeluaran yang tidak terekam |
| **Mode kerja** | Offline penuh (tanpa izin internet), satu perangkat, satu toko |

---

## Status dan Batasan Versi Demo

Versi saat ini adalah **`0.5.0-alpha.1+6`**. Tim developer dan tester perlu memahami batasan berikut agar tidak melaporkannya sebagai bug:

| Area | Kondisi Saat Ini |
|---|---|
| **Tombol Keluar (Sidebar)** | Masih bersifat demo UI: menampilkan dialog konfirmasi lalu snackbar `"Berhasil keluar (demo UI)"`. Sistem akun/login lokal dijadwalkan pada tahap `0.8.0-beta.1`. |
| **Multi-pengguna / Hak Akses** | Belum ada. Sandi aplikasi hanya satu dan berlaku untuk seluruh aplikasi. |
| **Kunci Otomatis (Auto-lock)** | Sandi hanya diminta saat aplikasi dibuka dari awal. Kunci ulang otomatis setelah aplikasi lama di latar belakang dijadwalkan pada `0.8.0-beta.1`. |
| **Penyimpanan Sandi** | Disimpan sebagai hash SHA-256 bergaram di `shared_preferences` (migrasi ke `flutter_secure_storage` dijadwalkan pada `0.8.0-beta.1`). |
| **Pembatasan Percobaan Sandi** | 5 kali salah mengunci input selama 30 detik. Penghitung berlaku selama layar sandi terbuka. |
| **Sinkronisasi Cloud** | Belum ada. Seluruh fitur online (login Google, cloud database, multi-cabang) baru dikerjakan pada Fase 2 (setelah `1.0.0`). |
| **Layar Loading** | Latar tetap oranye (`#FF6A1E`) agar menyatu dengan ikon aplikasi, tidak mengikuti warna aksen tema. |
| **Transaksi** | Diskon berlaku per transaksi (belum per item). Pembayaran non-tunai (Transfer, QRIS, E-wallet) hanya dicatat jenisnya dan belum terhubung ke payment gateway. |
| **Platform** | Target utama dan pengujian difokuskan pada Android. |

---

## Daftar Fitur yang Sudah Ada

### 1. Kasir
- **Katalog produk per kategori**: Pencarian cepat, filter kategori, ketersediaan stok, batas harga (MIN/MAX + template cepat), dan pengurutan.
- **Keranjang belanja**: Tombol `-` / `+` per item atau ketuk angka untuk mengetik jumlah manual.
- **Simpan otomatis keranjang**: Isi keranjang yang belum dibayar otomatis pulih saat aplikasi dibuka kembali.
- **Tahan pesanan (Hold Order)**: Simpan keranjang sementara dan lanjutkan kapan saja melalui tombol **Pesanan ditahan (N)** di header Kasir.
- **Diskon dan PPN**: Diskon per transaksi (nominal Rp atau persen %), PPN opsional dengan persen yang diingat otomatis.
- **Metode pembayaran**: Tunai, Transfer, QRIS, dan E-wallet. Untuk tunai tersedia hitung kembalian dan tombol saran nominal dinamis.
- **Catatan transaksi**: Catatan bebas per transaksi (misalnya nama pembeli atau nomor meja).
- **Struk digital dan cetak**: Tampil langsung setelah pembayaran, dapat dibagikan sebagai gambar (PNG) atau dicetak ke printer thermal Bluetooth 58 mm.

### 2. Stok dan Produk
- **Ringkasan stok**: Total produk, jumlah produk menipis/habis, dan jumlah produk per kategori.
- **Daftar stok**: Urut dari stok tersedikit secara bawaan, dilengkapi pencarian dan filter.
- **Speed dial FAB**: Tombol `+` memunculkan dua aksi: **Menambah produk** (Produk Baru atau Produk Sudah Ada) dan **Kurangi stok** (alasan: Rusak, Kadaluarsa, Hilang, atau Lainnya).
- **Restock cepat**: Tombol `+10` langsung pada kartu produk.
- **Penanda status stok**: **Menipis** (stok <= minimum) dan **Habis** (stok 0).

### 3. Kategori
- **Kelola kategori**: Buat, ubah nama, deskripsi, dan foto kategori dari **Pengaturan -> Kategori Produk** atau langsung dari form tambah produk.
- **Halaman detail kategori**: Ubah nama, foto, dan deskripsi serta lihat daftar produk di dalamnya.
- **Keamanan hapus**: Kategori tidak dapat dihapus selama masih memiliki produk.

### 4. Catatan dan Pengeluaran
- **Tab Catatan**: Menggabungkan **Catatan biasa** dan **Catatan pengeluaran** dalam grid 2, 3, atau 4 kolom.
- **Pencarian, filter jenis, dan pin**: Cari judul/isi/nominal, saring jenis catatan, serta sematkan catatan penting di posisi paling atas (tanpa mengubah waktu terakhir diedit).
- **Sinkronisasi dengan Laporan**: Data pengeluaran di tab Catatan dan tab Laporan membaca sumber data yang sama secara langsung.

### 5. Laporan dan Ekspor
- **Statistik dan grafik omset**: Jumlah item terjual, transaksi hari ini, serta diagram batang omset (1 Jam, 1 Hari, 1 Minggu, 1 Bulan, 1 Tahun).
- **Ekspor laporan (PDF dan CSV)**: Ekspor ringkasan omset, transaksi, dan pengeluaran ke berkas PDF atau CSV offline lewat tombol **Ekspor PDF** dan **Ekspor CSV**.
- **Ringkasan pengeluaran, item terlaris, dan stok menipis**: Dapat difilter per kategori.
- **Riwayat transaksi dan retur/void**: Daftar lengkap transaksi dengan pencarian dan filter tanggal, detail transaksi, **Retur barang sebagian** (hitung pengembalian dana proporsional terhadap diskon dan PPN), dan **Batalkan transaksi (void)** dengan pengembalian stok otomatis.

### 6. Backup Lokal dan Printer Thermal (Baru di 0.5.0-alpha.1)
- **Backup dan pulihkan ZIP lokal**: Mengemas seluruh database SQLite dan seluruh berkas foto (produk, kategori, profil, logo struk) ke satu berkas `.zip` berversi yang dapat dibagikan atau dipindahkan ke perangkat lain.
- **Backup otomatis berkala**: Jadwal opsional (Nonaktif / Harian / Mingguan) ke folder perangkat yang dipilih.
- **Cetak struk Bluetooth 58 mm**: Dukungan printer thermal Bluetooth 58 mm (ESC/POS 32 kolom) melalui menu **Pengaturan -> Integrasi**, termasuk **Tes Cetak** dan tombol **Cetak** di layar struk.

### 7. Pengaturan Toko, Keamanan, Tema, Bantuan, dan Tentang
- **Pengaturan Toko**: Atur nama toko, alamat, nomor telepon, logo struk (dengan opsi tampilkan di struk), catatan kaki struk, dan simbol mata uang.
- **Keamanan aplikasi**: Kunci aplikasi dengan PIN (6 digit), Pola (minimal 4 titik), atau Password (minimal 6 karakter), dilengkapi 7 pertanyaan keamanan (minimal 3 aktif) untuk pemulihan lupa sandi.
- **Tema dan warna aksen**: Mode Terang/Gelap, 11 warna bawaan, serta pemilih warna kustom.
- **Bantuan dan Tentang**: Panduan penggunaan offline di dalam aplikasi, informasi versi, lisensi open source, serta penampil **Log Error Lokal** yang dapat dibagikan ke tim pengembang.

---

## Peta Navigasi dan Alur Aplikasi

```mermaid
flowchart TD
    L["Loading Screen (2 detik)"] --> K{"Sandi aplikasi aktif?"}
    K -- Ya --> LK["Lock Screen (PIN / Pola / Password)"]
    K -- Tidak --> M["Main Navigation"]
    LK --> M

    M --> T1["Tab Kasir"]
    M --> T2["Tab Stok"]
    M --> T3["Tab Catatan"]
    M --> T4["Tab Laporan"]
    M --> SB["Sidebar / Drawer"]

    T1 --> CK["Checkout Sheet"]
    CK --> RC["Receipt Screen (Bagikan PNG / Cetak Bluetooth 58 mm)"]

    T4 --> EX["Ekspor PDF / CSV"]
    T4 --> TL["Daftar Lengkap Transaksi -> Detail / Retur / Void"]
    T4 --> EL["Daftar Lengkap Pengeluaran -> Detail"]

    SB --> AC["Aksi Cepat (Tambah Produk / Stok / Pengeluaran)"]
    SB --> ST["Pengaturan"]

    ST --> ST1["Edit Profil"]
    ST --> ST2["Pengaturan Toko (Nama, Alamat, Telp, Logo & Footer Struk)"]
    ST --> ST3["Keamanan (Sandi & Pertanyaan Pemulihan)"]
    ST --> ST4["Integrasi Lokal (Printer Bluetooth 58 mm & Backup/Restore)"]
    ST --> ST5["Tema & Warna"]
    ST --> ST6["Kategori Produk -> Detail Kategori"]
    ST --> ST7["Bantuan"]
    ST --> ST8["Tentang & Log Error Lokal"]
    ST --> ST9["Hapus Data"]
```

---

## Panduan untuk Developer

### Teknologi yang Digunakan

| Paket / Teknologi | Fungsi |
|---|---|
| `flutter` (Dart 3) | Framework antarmuka dan bahasa utama |
| `sqflite` & `path` | Penyimpanan database lokal SQLite |
| `shared_preferences` | Preferensi tema, warna aksen, draf keranjang, printer tersimpan, jadwal backup, dan hash keamanan |
| `path_provider` | Lokasi direktori dokumen dan berkas sementara perangkat |
| `image_picker` | Pemilihan foto produk, kategori, profil, dan logo struk |
| `share_plus` | Berbagi gambar struk, laporan PDF/CSV, berkas backup, dan log error |
| `file_picker` | Memilih berkas backup untuk pemulihan dan folder tujuan backup otomatis |
| `archive` | Mengemas dan mengekstrak arsip backup `.zip` (JSON + gambar) |
| `pdf` | Pembuatan dokumen laporan PDF secara offline |
| `print_bluetooth_thermal` | Koneksi dan pengiriman byte ESC/POS ke printer thermal Bluetooth 58 mm |

### Struktur Folder

```text
lib/
├── main.dart                           # Entry point, error logger global, splash, dan inisialisasi state
├── core/
│   ├── app_info.dart                   # Konstanta versi (kAppVersion, kAppBuild, kBackupFormatVersion)
│   ├── help_content.dart               # Data konten halaman Bantuan
│   ├── services/
│   │   ├── app_logger.dart             # Pencatat error lokal ke berkas teks
│   │   ├── backup_service.dart         # Backup & pulihkan ZIP (database + foto) dan jadwal otomatis
│   │   ├── report_export_service.dart  # Generator ekspor laporan CSV dan PDF offline
│   │   └── thermal_printer_service.dart# Pembentuk perintah ESC/POS 58 mm dan koneksi Bluetooth
│   ├── theme/
│   │   ├── accent_options.dart         # Pilihan warna aksen bawaan
│   │   └── app_theme.dart              # Palet dinamis AppColors dan ThemeData terang/gelap
│   └── utils/
│       ├── date_filter.dart            # Filter tanggal preset/rentang dan pencocokan query
│       ├── formatters.dart             # Format rupiah, angka, tanggal/jam, dan ikon kategori
│       └── sha256.dart                 # Implementasi SHA-256 + hashSecret untuk sandi lokal
├── data/
│   └── database_helper.dart            # Pengelola SQLite (koneksi tunggal, migrasi v1-v8, transaksi atomik)
├── models/
│   ├── expense.dart                    # Model Expense
│   ├── note.dart                       # Model Note dan NoteEntry (gabungan catatan & pengeluaran)
│   ├── product.dart                    # Model Product, ProductFilter, ProductSort, StockMode
│   ├── shop_profile.dart               # Model ShopProfile (profil kasir, toko, dan pengaturan struk)
│   └── transaction.dart                # Model Trx, TrxItem, TrxTotals, PaymentMethod, HeldOrder
├── state/
│   ├── app_state.dart                  # State utama (ChangeNotifier singleton) dan antrean tulis DB
│   └── security_state.dart             # State keamanan aplikasi (PIN/Pola/Password dan pertanyaan)
└── ui/
    ├── navigation/
    │   ├── app_navigator.dart          # Helper global untuk sheet, dialog, snackbar, dan drawer
    │   └── main_navigation.dart        # Kerangka utama (Scaffold + Drawer + NavigationBar)
    ├── screens/                        # Halaman penuh (Cashier, Inventory, Notes, Report, Settings, dll.)
    └── widgets/                        # Komponen UI kecil yang dapat dipakai ulang (card, sheet, button)
test/
└── core_services_test.dart             # Unit test perhitungan transaksi, backup ZIP, CSV/PDF, dan ESC/POS
```

### Arsitektur Singkat untuk Pemula

1. **Alur State (`AppState.instance`)**:
   Seluruh data utama (produk, kategori, transaksi, pengeluaran, catatan, profil) disimpan di `AppState`. Widget membaca data menggunakan `ListenableBuilder(listenable: AppState.instance, ...)`.
2. **Pola Penulisan Data**:
   Ketika pengguna menambah atau mengubah data, `AppState` memperbarui list di memori terlebih dahulu lalu memanggil `notifyListeners()` agar UI terasa instan, sementara penulisan ke SQLite dimasukkan ke antrean `_enqueueWrite` agar tidak terjadi race condition.
3. **Database Lokal (`DatabaseHelper`)**:
   Saat ini menggunakan skema **versi 8**. Setiap perubahan tabel wajib ditangani di `onCreate` dan `onUpgrade` agar pengguna versi sebelumnya tidak kehilangan data saat memperbarui aplikasi.
4. **Tema Dinamis (`AppColors`)**:
   `AppColors` membaca palet aktif berdasarkan warna aksen dan mode terang/gelap. Oleh karena itu, widget yang memakai properti `AppColors` tidak boleh diberi kata kunci `const`.

### Skema Database (SQLite, Versi 8)

| Tabel | Kolom Utama |
|---|---|
| `categories` | `name` (PK), `image_path`, `description` |
| `products` | `id` (PK), `name`, `price`, `stock`, `min_stock`, `category`, `image_path` |
| `transactions` | `id` (PK), `time`, `paid`, `daily_order`, `discount`, `discount_percent`, `tax`, `tax_percent`, `payment_method`, `note`, `status`, `void_reason`, `voided_at` |
| `transaction_items` | `transaction_id` (FK cascade), `product_id`, `name`, `qty`, `price`, `returned_qty` |
| `held_orders` | `id` (PK), `name`, `items` (JSON), `created_at` |
| `expenses` | `id` (PK), `title`, `category`, `amount`, `time`, `note`, `updated_at`, `pinned` |
| `notes` | `id` (PK), `title`, `content`, `created_at`, `updated_at`, `pinned` |
| `profile` | `id` (selalu 1), `name`, `shop`, `role`, `address`, `photo_path`, `phone`, `receipt_footer`, `receipt_logo_path`, `show_receipt_logo`, `currency_symbol` |

### Konvensi dan Riwayat Versi

Format versi mengikuti `MAJOR.MINOR.PATCH-TAHAP.N+BUILD` dan harus selalu konsisten di tiga tempat: `pubspec.yaml`, `lib/core/app_info.dart` (`kAppVersion`), dan `README.md`.

| Versi | Fokus Perubahan |
|---|---|
| `0.2.0-alpha.2+2` | Fondasi kasir, manajemen stok, kategori, laporan dasar, tema, dan keamanan awal |
| `0.3.0-alpha.1+3` | Penambahan tab Catatan, sinkronisasi pengeluaran dengan Laporan, dan DB v5 |
| `0.3.0-alpha.2+4` | Pencarian/filter catatan, sematan (pin), perbaikan bug UI, dan DB v6 |
| `0.4.0-alpha.1+5` | Transaksi lengkap: diskon, PPN, metode bayar, hold order, retur/void, struk PNG, dan DB v7 |
| `0.5.0-alpha.1+6` | Backup & pulihkan ZIP lokal + foto, backup otomatis berkala, ekspor PDF/CSV, Pengaturan Toko, Integrasi printer Bluetooth 58 mm, Tentang & log error lokal, dan DB v8 |

---

## Panduan untuk Tester

### Cara Melaporkan Bug

Sertakan informasi berikut saat melapor ke tim developer:
1. Versi aplikasi (lihat di **Pengaturan** bagian paling bawah atau **Pengaturan -> Tentang**).
2. Merek perangkat dan versi Android.
3. Langkah reproduksi secara berurutan.
4. Hasil yang diharapkan vs hasil yang terjadi.
5. Tangkapan layar atau berkas **Log Error Lokal** (dapat dibagikan dari **Pengaturan -> Tentang**).

### Skenario Uji Utama (`0.5.0-alpha.1`)

Selain skenario dasar Kasir, Stok, Kategori, Catatan, Laporan, Tema, dan Keamanan dari versi sebelumnya, jalankan skenario uji baru berikut:

| ID | Area | Skenario | Hasil yang Diharapkan |
|---|---|---|---|
| T-81 | Pengaturan | Buka **Pengaturan -> Pengaturan Toko** | Halaman Pengaturan Toko terbuka (tidak lagi menampilkan "Segera hadir") |
| T-82 | Pengaturan Toko | Ubah nama toko, alamat, nomor telepon, catatan kaki, dan aktifkan logo struk lalu simpan | Data tersimpan; header/sidebar dan struk digital menampilkan informasi baru |
| T-83 | Struk | Lakukan transaksi lalu buka **Struk** | Logo (jika aktif), nomor telepon, dan catatan kaki struk tampil sesuai Pengaturan Toko |
| T-84 | Integrasi | Buka **Pengaturan -> Integrasi** | Halaman Integrasi Lokal terbuka berisi bagian Printer Bluetooth 58 mm dan Backup Lokal |
| T-85 | Printer | Pasangkan printer 58 mm di Bluetooth HP -> pilih di Integrasi -> tekan **Tes Cetak** | Printer terhubung dan mencetak struk uji dengan rapi (32 karakter per baris) |
| T-86 | Struk | Tekan **Cetak** pada layar struk transaksi | Struk transaksi tercetak lengkap (item, diskon, PPN, total, bayar, kembali, catatan kaki) |
| T-87 | Backup | Tambah produk berfoto & transaksi -> buka Integrasi -> **Bagikan Backup** / **Simpan Lokal** | Berkas `.zip` berhasil dibuat dan waktu backup terakhir tercatat |
| T-88 | Pulihkan | Jalankan **Hapus Data**, lalu buka Integrasi -> **Pulihkan** dan pilih berkas `.zip` | Seluruh produk, foto, kategori, transaksi, catatan, dan profil kembali identik |
| T-89 | Laporan | Buka tab Laporan -> tekan **Ekspor PDF** dan **Ekspor CSV** | Berkas PDF dan CSV terbentuk dengan data akurat dan dapat dibagikan |
| T-90 | Tentang | Buka **Pengaturan -> Tentang** | Menampilkan versi `0.5.0-alpha.1 (build 6)`, lisensi open source, dan panel Log Error Lokal |

---

## Menjalankan dan Menguji Aplikasi

Pastikan Flutter SDK (Dart >= 3.13.5) sudah terpasang, lalu jalankan perintah berikut dari root proyek:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
