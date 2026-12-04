<div align="center">

# 🧾 Kastok

**Aplikasi kasir sederhana berbasis Flutter untuk usaha kecil dan menengah**

![Versi](https://img.shields.io/badge/versi-0.1.3%20(demo)-orange)
![Status](https://img.shields.io/badge/status-prototype-yellow)
![Flutter](https://img.shields.io/badge/Flutter-Dart%203-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)
![Data](https://img.shields.io/badge/data-lokal%20(SQLite)-blue)

</div>

---

## 📑 Daftar Isi

1. [Tentang Aplikasi](#-tentang-aplikasi)
2. [Download Demo](#-download)
3. [Status & Batasan Versi Demo](#-status--batasan-versi-demo)
4. [Ringkasan Fitur](#-ringkasan-fitur)
5. [Peta Navigasi](#-peta-navigasi)
6. [Panduan Penggunaan](#-panduan-penggunaan)
7. [Untuk Developer](#-untuk-developer)
8. [Untuk Tester](#-untuk-tester)
9. [Menjalankan Aplikasi](#-menjalankan-aplikasi)
10. [Penyimpanan Data & Lisensi](#-penyimpanan-data--lisensi)

---

## 📖 Tentang Aplikasi

**Kastok** membantu usaha kecil dan menengah mencatat penjualan, mengelola produk dan stok, serta melihat ringkasan laporan bisnis. Semua data disimpan **lokal di perangkat** (SQLite), jadi aplikasi bisa dipakai tanpa server maupun akun.

| | |
|---|---|
| **Sasaran pengguna** | Pemilik warung, toko kelontong, minimarket, penjual makanan/minuman/snack, dan UMKM yang butuh kasir + stok sederhana |
| **Masalah yang diselesaikan** | Pencatatan kasir dan stok manual yang rawan salah; stok habis tanpa terpantau; omset dan pengeluaran tidak terekam |
| **Mode kerja** | Offline penuh, satu perangkat, satu toko |

---

## 📥 Download

| **Version** | **Link** |
|---|---|
| ![Version](https://img.shields.io/github/v/release/RaydenLogs/kastok?include_prereleases&label=Kastok) | [Download APK](https://github.com/RaydenLogs/kastok/releases/latest) |

---

## 🚧 Status & Batasan Versi Demo

Versi saat ini adalah **prototype/demo (`0.1.3`)**. Developer dan tester perlu tahu hal berikut agar tidak melaporkannya sebagai bug.

| Area | Kondisi saat ini |
|---|---|
| Tombol **Keluar** (sidebar) | Hanya demo UI: menampilkan konfirmasi lalu snackbar "Berhasil keluar (demo UI)". Belum ada sistem login |
| Menu **Pengaturan Toko**, **Ganti PIN**, **Bantuan**, **Integrasi** | Belum ada halaman; menampilkan snackbar "Segera hadir" |
| Akun / PIN / multi-pengguna | Belum ada |
| Backup, ekspor, dan sinkronisasi data | Belum ada. Data hanya ada di satu perangkat |
| Platform | Diuji untuk Android |
| Foto produk/kategori/profil | Disimpan sebagai path file dari pemilih gambar. Jika file asli dipindah atau dihapus sistem, aplikasi menampilkan ikon pengganti |

---

## ✨ Ringkasan Fitur

### 🛒 Kasir

| Fitur | Keterangan |
|---|---|
| Katalog produk | Tampil per kategori (kategori dengan foto), dengan pencarian |
| Filter produk | Kategori, ketersediaan stok, **batas harga (min/max)**, dan urutan |
| Keranjang | Tombol `-` / `+` per item, atau ketuk angka jumlah untuk mengetik manual |
| Pembayaran | Hitung total dan kembalian; tombol cepat **Uang pas**, **Rp50.000**, **Rp100.000** |
| Kode transaksi | Dibuat otomatis dan berurutan per hari |
| Stok | Otomatis berkurang setelah pembayaran berhasil |

### 📦 Stok & Produk

| Fitur | Keterangan |
|---|---|
| Ringkasan | Total produk, jumlah menipis/habis, dan jumlah produk per kategori |
| Daftar stok | Diurutkan dari stok tersedikit secara bawaan, dengan pencarian dan filter |
| **FAB tunggal** | Satu tombol `+`. Saat diketuk berubah jadi `×` dan memunculkan dua aksi: **Menambah produk** dan **Kurangi stok** |
| Tambah produk | Dua jalur: **Produk Baru** (foto, nama, harga, stok, stok minimum, kategori) atau **Produk Sudah Ada** (tambah jumlah stok) |
| Tambah kategori dari form | Tombol **Tambah Kategori** membuka pop up form kategori; kategori baru langsung terpilih |
| Restock cepat | Tombol **+10** di kartu produk |
| Ubah/hapus produk | Ketuk kartu produk |
| Kurangi stok | Dengan alasan: Rusak, Kadaluarsa, Hilang, atau Lainnya |
| Penanda stok | **Menipis** (stok ≤ minimum) dan **Habis** (stok 0) |

### 🗂️ Kategori

| Fitur | Keterangan |
|---|---|
| Buat kategori | Pop up berisi nama, deskripsi, foto, dan tombol **Buat Kategori** |
| Daftar kategori | Pengaturan → Kategori Produk, lengkap dengan jumlah produk per kategori |
| **Halaman detail** | Ubah nama, foto, dan deskripsi; lihat produk dalam kategori beserta jumlahnya |
| Ganti nama | Semua produk di kategori itu ikut berpindah ke nama baru |
| Hapus kategori | **Diblokir** selama kategori masih punya produk ("Pindahkan produknya dulu") |

### 📊 Laporan

| Fitur | Keterangan |
|---|---|
| Ringkasan hari ini | Jumlah item terjual dan jumlah transaksi |
| Grafik omset | Rentang 1 Jam, 1 Hari, 1 Minggu, 1 Bulan, 1 Tahun |
| Item terlaris | Dapat difilter per kategori |
| Stok menipis | Dapat difilter per kategori |
| Catatan pengeluaran | Bahan, Operasional, Gaji, dan lainnya; menghitung selisih **omset − pengeluaran** |
| Riwayat transaksi | Kode struk, waktu, dan kembalian |

### ⚙️ Pengaturan & Profil

| Fitur | Keterangan |
|---|---|
| Profil | Ketuk foto profil: tersedia **Edit Profil** (nama, **role**, nama toko, alamat, foto) |
| Menu Pengaturan | Edit Profil, Pengaturan Toko\*, Ganti PIN\*, Integrasi\*, Tema, Kategori Produk, Bantuan\*, Hapus Data |
| Tema | Terang atau Gelap |
| Hapus Data | Dialog konfirmasi: **Batal** di kiri, **Hapus** di kanan |

\* Belum ada halaman (lihat [Status & Batasan](#-status--batasan-versi-demo)).

---

## 🧭 Peta Navigasi

```mermaid
flowchart TD
    A[Aplikasi] --> B[Tab Kasir]
    A --> C[Tab Stok]
    A --> D[Tab Laporan]
    A --> S[Sidebar / Drawer]

    S --> S1[Aksi Cepat<br/>Tambah Produk · Tambah/Kurangi Stok · Catat Pengeluaran]
    S --> S2[Pengaturan]
    S --> S3[Keluar - demo]

    B -- ketuk foto profil --> P[Sheet Profil<br/>Edit Profil]
    C -- FAB --> C1[Menambah produk]
    C -- FAB --> C2[Kurangi stok]

    S2 --> E1[Edit Profil]
    S2 --> E2[Tema]
    S2 --> E3[Kategori Produk]
    S2 --> E4[Hapus Data]
    S2 -. segera hadir .-> E5[Pengaturan Toko · Ganti PIN · Integrasi · Bantuan]

    E3 --> K[Halaman Detail Kategori]
```

**Aturan penempatan menu**

| Menu | Lokasi |
|---|---|
| Edit Profil | Sheet profil **dan** Pengaturan |
| Keluar | **Hanya** sidebar |
| Bantuan | Pengaturan (paling bawah, di atas Hapus Data) |

---

## 📘 Panduan Penggunaan

### 1️⃣ Mengatur profil toko

1. Buka **Sidebar** (ikon garis tiga kiri atas) atau ketuk **foto profil** di header.
2. Pilih **Edit Profil**, lalu isi **nama**, **role**, **nama toko**, **alamat**, dan foto. Tekan **Simpan**.

### 2️⃣ Membuat dan mengelola kategori

1. Buka **Sidebar → Pengaturan → Kategori Produk**.
2. Tekan **Tambah Kategori**, isi nama (wajib), deskripsi dan foto (opsional), lalu tekan **Buat Kategori**.
3. Ketuk kategori untuk membuka **halaman detail**: ubah nama/foto/deskripsi lalu **Simpan Perubahan**, atau lihat produk yang terdaftar.
4. Kategori hanya bisa dihapus saat **kosong**. Jika masih ada produk, pindahkan produknya dulu (ubah kategori lewat form produk).

### 3️⃣ Menambah dan mengelola stok (tab Stok)

1. Buka tab **Stok**.
2. Ketuk tombol **`+`** di kanan bawah. Tombolnya berubah jadi `×` dan dua aksi muncul:
   - **Menambah produk** → pilih **Produk Baru** (daftarkan barang baru) atau **Produk Sudah Ada** (tambah jumlah stok).
   - **Kurangi stok** → untuk stok keluar di luar penjualan (Rusak, Kadaluarsa, Hilang, Lainnya).
3. Ketuk area gelap di luar menu atau tombol `×` untuk menutup menu tanpa memilih.
4. Pada form **Produk Baru**, tombol **Tambah Kategori** membuka pop up kategori; pilih salah satu kategori di bawahnya.
5. Gunakan **+10** di kartu produk untuk restock cepat, atau ketuk kartu untuk ubah/hapus produk.

### 4️⃣ Memfilter produk

1. Ketuk ikon filter di samping kolom pencarian (tab Kasir atau Stok).
2. Atur **Kategori**, **Ketersediaan stok**, dan **Urutkan**.
3. Pada **Batas harga**, isi **MIN** dan/atau **MAX** (angka, dalam rupiah), atau ketuk template **0-10RB**, **10RB-25RB**, **25RB+**.
   - Kolom MAX dikosongkan = tanpa batas atas.
   - MIN yang lebih besar dari MAX menampilkan peringatan dan tombol **Terapkan** nonaktif.
4. Tekan **Terapkan**, atau **Reset** untuk mengembalikan semua pilihan.

### 5️⃣ Melayani penjualan (tab Kasir)

1. Pilih kategori, atau gunakan pencarian dan filter.
2. Ketuk produk atau tombol **+** untuk memasukkannya ke keranjang. Ubah jumlah dengan `-` / `+`, atau ketuk angkanya untuk mengetik manual.
3. Ketuk bilah keranjang di bawah layar, masukkan uang bayar (atau **Uang pas**, **Rp50.000**, **Rp100.000**), periksa kembalian, lalu tekan **Bayar**.
4. Stok berkurang otomatis dan transaksi masuk ke riwayat.

### 6️⃣ Laporan dan pengeluaran (tab Laporan)

1. Lihat jumlah item dan transaksi hari ini.
2. Pada kartu **Total omset**, pilih rentang waktu untuk mengubah grafik.
3. Gunakan **Filter Kategori** untuk **Item Terlaris** dan **Stok Menipis**.
4. Tekan **+ Catat** pada **Catatan Pengeluaran** untuk mencatat biaya.
5. Gulir ke bawah untuk **Riwayat Transaksi**.

### 7️⃣ Tema dan reset data

1. **Sidebar → Pengaturan → Tema** → pilih **Terang** atau **Gelap**.
2. **Pengaturan → Hapus Data** → konfirmasi dengan **Hapus** (tombol di kanan). Seluruh produk, kategori, transaksi, pengeluaran, dan profil akan dikosongkan dan **tidak bisa dikembalikan**.

---

## 🛠️ Untuk Developer

### Teknologi

| Teknologi | Fungsi |
|---|---|
| Flutter + Dart 3 | Antarmuka dan bahasa (memakai records dan switch expression, jadi butuh Dart 3) |
| `sqflite` | Database lokal SQLite |
| `shared_preferences` | Pengaturan tema |
| `image_picker` | Foto produk, kategori, dan profil |
| `flutter_launcher_icons` | Ikon launcher Android |

### Struktur folder

```text
lib/
├── main.dart                      # Entry point; MaterialApp (rebuild hanya saat tema berubah)
├── core/
│   ├── theme/app_theme.dart       # Palet warna (AppColors) & tema terang/gelap
│   └── utils/formatters.dart      # Format rupiah, jam/tanggal, ikon kategori
├── data/
│   └── database_helper.dart       # SQLite: koneksi tunggal, query, transaksi atomik, migrasi
├── models/
│   ├── product.dart               # Product, ProductFilter, ProductSort, StockStatus, StockMode
│   ├── shop_profile.dart          # ShopProfile
│   ├── transaction.dart           # Trx, TrxItem, ChartSeries, OmsetRange, BestSeller
│   └── expense.dart               # Expense
├── state/
│   └── app_state.dart             # State terpusat (ChangeNotifier singleton) + logika laporan
└── ui/
    ├── navigation/                # app_navigator.dart (helper sheet/dialog/snackbar), main_navigation.dart
    ├── screens/
    │   ├── cashier_screen.dart
    │   ├── inventory_screen.dart  # Termasuk speed dial FAB
    │   ├── report_screen.dart
    │   ├── category_detail_screen.dart   # BARU
    │   └── loading_screen.dart
    └── widgets/                   # Sheet, dialog, kartu, dan komponen bersama
        ├── menu_row.dart                 # BARU: baris menu seragam (profil & pengaturan)
        ├── category_sheet.dart           # BARU: daftar kategori + CategoryAvatar
        ├── category_form_dialog.dart     # BARU: pop up kategori baru
        ├── settings_sheet.dart · profile_sheet.dart · filter_sheet.dart
        ├── product_form_sheet.dart · stock_adjust_sheet.dart · checkout_sheet.dart
        └── app_sidebar.dart · app_header.dart · image_pick_box.dart · dll.
```

### Arsitektur singkat

| Konsep | Penjelasan |
|---|---|
| State | `AppState.instance` (singleton `ChangeNotifier`); widget memakai `ListenableBuilder` |
| Penulisan DB | Lewat **antrean tulis** (`_enqueueWrite`) agar berurutan dan tidak saling balapan |
| Pola update | Ubah memori dulu, notifikasi UI, lalu tulis ke DB lewat antrean |
| Rename kategori | Memori diubah lebih dulu, DB menyusul via antrean; jika gagal, perubahan dibatalkan |
| Hapus kategori | `deleteCategory()` mengembalikan `false` jika kategori masih punya produk |
| Navigasi | Sheet dan dialog dibuka lewat helper global di `app_navigator.dart` (memakai `shellScaffoldKey`) |
| Filter harga | `ProductFilter.maxPrice` bernilai `null` = tanpa batas atas |

### Skema database (SQLite, versi 4)

| Tabel | Kolom utama |
|---|---|
| `categories` | `name` (PK), `image_path`, `description` |
| `products` | `id`, `name`, `price`, `stock`, `min_stock`, `category`, `image_path` |
| `transactions` | `id`, `time`, `paid`, `daily_order` |
| `transaction_items` | `transaction_id` (FK, cascade), `product_id`, `name`, `qty`, `price` |
| `expenses` | `id`, `title`, `category`, `amount`, `time`, `note` |
| `profile` | `id` (selalu 1), `name`, `shop`, `role`, `address`, `photo_path` |

> **Migrasi:** `onUpgrade` menambahkan kolom `description` (v4), `image_path`, dan `daily_order` bila belum ada, jadi data lama tetap aman.
>
> **Catatan relasi:** `products.category` menyimpan **nama** kategori (bukan ID), sehingga rename kategori harus ikut memperbarui tabel produk.

### Konvensi versi

Format `versi+build` di `pubspec.yaml`, contoh `0.1.0+1`.

| Bagian | Aturan |
|---|---|
| `0.1.0` | Naik angka tengah untuk paket fitur baru, angka akhir untuk perbaikan bug. `1.0.0` setelah siap dipakai toko nyata |
| `+1` | Build number (`versionCode`); wajib naik di setiap build baru dan tidak boleh turun |

---

## 🧪 Untuk Tester

### Cara melapor

Sertakan: **versi** aplikasi, **perangkat + versi Android**, **langkah reproduksi**, **hasil yang diharapkan** vs **hasil aktual**, dan tangkapan layar. Cek dulu [Status & Batasan](#-status--batasan-versi-demo) agar tidak melaporkan fitur yang memang belum ada.

### Skenario uji utama

| ID | Area | Skenario | Hasil yang diharapkan |
|---|---|---|---|
| T-01 | Profil | Ketuk foto profil | Sheet profil hanya berisi **Edit Profil** (tanpa Keluar) |
| T-02 | Profil | Edit Profil → ubah **Role** → Simpan | Role baru tampil di sidebar dan sheet profil |
| T-03 | Pengaturan | Buka Pengaturan | Urutan: Edit Profil, Pengaturan Toko, Ganti PIN, Integrasi, Tema, Kategori Produk, Bantuan, lalu Hapus Data |
| T-04 | Pengaturan | Ketuk Integrasi / Pengaturan Toko / Ganti PIN / Bantuan | Snackbar "Segera hadir" |
| T-05 | Keluar | Cari tombol Keluar | Hanya ada di sidebar |
| T-06 | Hapus Data | Ketuk Hapus Data | Dialog: **Batal** kiri, **Hapus** kanan, dalam satu baris |
| T-07 | Kategori | Buat kategori dari pop up (nama saja) | Kategori muncul di daftar |
| T-08 | Kategori | Buat kategori dengan nama yang sudah ada (beda huruf besar/kecil) | Muncul pesan "Kategori sudah ada" |
| T-09 | Kategori | Buat kategori dengan nama kosong | Muncul pesan nama wajib diisi |
| T-10 | Kategori | Buka detail → ganti nama, deskripsi, foto → Simpan | Perubahan tersimpan dan tetap ada setelah aplikasi dibuka ulang |
| T-11 | Kategori | Ganti nama kategori yang punya produk | Semua produknya ikut ke nama baru; filter kategori tetap benar |
| T-12 | Kategori | Ganti nama, lalu **tambah stok** produk di kategori itu, lalu tutup dan buka lagi aplikasi | Produk tetap di nama baru; tidak muncul kategori nama lama |
| T-13 | Kategori | Hapus kategori yang masih punya produk | Diblokir: "…Pindahkan produknya dulu" |
| T-14 | Kategori | Hapus kategori kosong | Dialog konfirmasi, lalu kategori hilang dan tidak muncul lagi setelah restart |
| T-15 | Form produk | Buka Produk Baru | Ada tombol **Tambah Kategori** dengan daftar kategori di bawahnya |
| T-16 | Form produk | Tambah kategori dari form | Pop up muncul; kategori baru langsung terpilih |
| T-17 | Stok | Ketuk FAB | Ikon jadi `×`; muncul 2 tombol bulat berlabel "Menambah produk" dan "Kurangi stok" |
| T-18 | Stok | FAB terbuka → ketuk area gelap / tombol back | Menu menutup (back tidak langsung keluar halaman) |
| T-19 | Stok | FAB terbuka → pindah tab | Saat kembali ke Stok, FAB dalam keadaan tertutup |
| T-20 | Filter | Isi MIN dan MAX | Daftar produk hanya yang harganya dalam rentang |
| T-21 | Filter | Ketuk template 0-10RB / 10RB-25RB / 25RB+ | Kolom MIN/MAX terisi, template terpilih |
| T-22 | Filter | MIN lebih besar dari MAX | Peringatan merah; **Terapkan** nonaktif |
| T-23 | Filter | Kosongkan MAX | Tanpa batas atas |
| T-24 | Filter | Tekan Reset | Semua kolom dan pilihan kembali ke awal |
| T-25 | Kasir | Tambah produk ke keranjang → bayar | Total dan kembalian benar; stok berkurang; transaksi masuk riwayat |
| T-26 | Tema | Ganti ke Gelap | Seluruh layar (termasuk sheet, dialog, detail kategori) terbaca jelas |
| T-27 | Data | Ubah beberapa data → tutup paksa aplikasi → buka lagi | Data tetap ada |

### Kasus tepi yang perlu dicoba

| Kasus | Yang diamati |
|---|---|
| Layar kecil dan font besar | Teks tidak terpotong; tombol template harga tidak overflow |
| Keyboard terbuka di form | Form tetap bisa digulir; tombol tidak tertutup |
| Foto dihapus dari galeri setelah dipasang | Aplikasi tidak crash; ikon pengganti tampil |
| Angka sangat besar di MIN/MAX/harga | Dibatasi 9 digit; tidak crash |
| Rename kategori lalu cepat menekan +10 | Tidak ada kategori nama lama muncul setelah restart |
| Pindah halaman saat FAB terbuka | Tidak ada error `Hero` di log |

---

## 🚀 Menjalankan Aplikasi

### Persyaratan

- Flutter SDK sesuai `environment` di `pubspec.yaml` (butuh **Dart 3**; `PopScope` memerlukan Flutter 3.22 atau lebih baru)
- Android Studio, VS Code, atau editor lain yang mendukung Flutter
- Perangkat Android atau emulator

### Langkah

```bash
# 1. Ambil dependensi
flutter pub get

# 2. (Opsional) Jika mengganti assets/icon/app_icon.jpg
dart run flutter_launcher_icons

# 3. Rapikan format kode
dart format .

# 4. Jalankan
flutter run
```

Pilih perangkat Android atau emulator saat diminta.

### Membuat APK

```bash
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Naikkan build number (`+N`) di `pubspec.yaml` sebelum setiap build baru.

---

## 💾 Penyimpanan Data & Lisensi

Seluruh data disimpan di perangkat pengguna. Menghapus data aplikasi atau meng-uninstall aplikasi akan menghilangkan data. Gunakan **Hapus Data** hanya jika data lama memang sudah tidak diperlukan.

Proyek ini dikembangkan sebagai aplikasi bisnis lokal. Penggunaan dan distribusi dapat disesuaikan dengan kebutuhan pemilik proyek.
