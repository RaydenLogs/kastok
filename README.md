<div align="center">

# 🧾 Kastok

**Aplikasi kasir sederhana berbasis Flutter untuk usaha kecil dan menengah**

![Versi](https://img.shields.io/badge/versi-0.2.0--alpha.2-orange)
![Status](https://img.shields.io/badge/status-prototype-yellow)
![Flutter](https://img.shields.io/badge/Flutter-Dart%203-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)
![Data](https://img.shields.io/badge/data-lokal%20(SQLite)-blue)

</div>

---

## 📑 Daftar Isi

1. [Tentang Aplikasi](#-tentang-aplikasi)
2. [Download_Links](#-download)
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

| Versi | Tautan |
|---|---|
| Direct | [Download Here](https://github.com/RaydenLogs/kastok/releases/download/v0.2.0-alpha.2/Kastok_v0.2.0-alpha.2.apk) |
| Demo (APK) | [Mediafire: kastok_demo.apk](https://www.mediafire.com/file/dbfz3z02icbtxlt/kastok_demo.apk/file) |

---

## 🚧 Status & Batasan Versi Demo

Versi saat ini adalah **prototype/demo (`0.2.0-alpha.2`)**. Developer dan tester perlu tahu hal berikut agar tidak melaporkannya sebagai bug.

| Area | Kondisi saat ini |
|---|---|
| Tombol **Keluar** (sidebar) | Hanya demo UI: menampilkan konfirmasi lalu snackbar "Berhasil keluar (demo UI)". Belum ada sistem login |
| Menu **Pengaturan Toko**, **Bantuan**, **Integrasi** | Belum ada halaman; menampilkan snackbar "Segera hadir" |
| Multi-pengguna / akun | Belum ada. Sandi hanya satu dan berlaku untuk seluruh aplikasi |
| Kunci otomatis | Sandi hanya diminta saat aplikasi **dibuka dari awal**. Belum ada kunci ulang setelah aplikasi lama berada di latar belakang |
| Penyimpanan sandi | Disimpan sebagai hash bergaram di `shared_preferences`, bukan di penyimpanan aman perangkat (secure storage) |
| Pembatasan percobaan | 5 kali salah → input dikunci 30 detik. Penghitung hanya berlaku selama layar sandi terbuka (reset jika aplikasi ditutup) |
| Backup, ekspor, dan sinkronisasi data | Belum ada. Data hanya ada di satu perangkat |
| Layar loading | Latar tetap oranye (`#FF6A1E`) agar menyatu dengan ikon aplikasi; **tidak** mengikuti warna pilihan di menu Tema |
| Warna kustom | Warna yang sangat terang atau sangat gelap bisa membuat sebagian elemen kurang kontras; teks otomatis memilih putih atau gelap, tetapi tidak ada peringatan |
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

Urutan bagian dari atas ke bawah:

| # | Bagian | Keterangan |
|---|---|---|
| 1 | **Statistik** | Jumlah item terjual dan transaksi hari ini (header), serta kartu **Total omset** dengan grafik (1 Jam, 1 Hari, 1 Minggu, 1 Bulan, 1 Tahun) |
| 2 | **Catatan Pengeluaran** | Ringkasan pengeluaran hari ini dan selisih **omset − pengeluaran**, lalu **3 catatan terbaru**. Tombol **Lihat semua** membuka daftar lengkap; ketuk kartu untuk pop up detail |
| 3 | **Filter Kategori** | Memfilter bagian Item Terlaris dan Stok Menipis |
| 4 | **Item Terlaris** | 5 produk terlaris, mengikuti filter kategori |
| 5 | **Stok Menipis** | Mengikuti filter kategori; tombol **Lihat stok** membuka tab Stok |
| 6 | **Riwayat Transaksi** | **3 transaksi terbaru**. Tombol **Lihat semua** membuka daftar lengkap; ketuk kartu untuk pop up detail |

**Isi pop up detail**

| Kartu | Isi |
|---|---|
| Catatan pengeluaran | Judul, kategori, jumlah, waktu lengkap, dan deskripsi (catatan) |
| Transaksi | Kode, waktu lengkap, daftar item (jumlah × harga = subtotal), jumlah item, total, bayar, dan kembalian |

### 🔐 Keamanan (sandi aplikasi)

Menu **Pengaturan → Keamanan** membuka halaman baru:

| Menu | Keterangan |
|---|---|
| **Sandi aplikasi** (switch) | Mengaktifkan/menonaktifkan sandi. Aktif hanya jika sandi sudah dibuat **dan** minimal 3 pertanyaan keamanan sudah diatur. Menonaktifkan meminta sandi saat ini |
| **Ubah Sandi** / Buat Sandi | Meminta sandi saat ini, lalu membuat sandi baru dengan konfirmasi (diketik dua kali) |
| **Mode Sandi** | Pilih **PIN** (6 digit), **Pola** (minimal 4 titik pada kisi 3×3), atau **Password** (minimal 6 karakter). Mengganti mode meminta sandi saat ini lalu membuat sandi baru di mode tersebut |
| **Pertanyaan Keamanan** | 7 pertanyaan pribadi; **wajib mengaktifkan minimal 3** dan menjawabnya. Dipakai sebagai cadangan jika lupa sandi. Jawaban tidak membedakan huruf besar/kecil |

**Urutan tampilan saat sandi aktif:** Layar loading → **Layar sandi** → Halaman utama.

| Aspek layar sandi | Keterangan |
|---|---|
| Tampilan | Latar **warna aksen aplikasi**, tombol **putih**, tulisan pada tombol **berwarna aksen**. Berlaku untuk PIN, pola, dan password |
| Lupa sandi | Tombol **Lupa sandi?** → jawab 3 pertanyaan keamanan (3 pertanyaan aktif pertama) → buat sandi baru |
| Salah berulang | Setelah 5 kali salah, input dikunci 30 detik dengan hitung mundur |
| Hapus Data | Ikut menghapus sandi dan pertanyaan keamanan |

> **Kontras:** jika warna aksen terlalu terang (misalnya Kuning), tulisan pada tombol putih otomatis digelapkan sedikit agar tetap terbaca, sehingga bisa tampak sebagai versi lebih tua dari warna aksen.

### ⚙️ Pengaturan & Profil

| Fitur | Keterangan |
|---|---|
| Profil | Ketuk foto profil: tersedia **Edit Profil** (nama, **role**, nama toko, alamat, foto) |
| Menu Pengaturan | Edit Profil, Pengaturan Toko\*, **Keamanan**, Integrasi\*, **Tema**, Kategori Produk, Bantuan\*, Hapus Data. Versi aplikasi tampil di bagian bawah |
| Tema | Satu menu berisi **mode** Terang/Gelap, **daftar warna**, dan **Pilih warna** (color picker) |
| Warna aplikasi | 11 warna siap pakai + **Pilih warna** (kustom). Berlaku untuk seluruh aplikasi; tersimpan di perangkat dan tetap ada setelah aplikasi ditutup |
| Layar loading | Logo ditahan **2 detik** setelah data selesai dimuat sebelum masuk ke halaman utama |
| Hapus Data | Dialog konfirmasi: **Batal** di kiri, **Hapus** di kanan |

\* Belum ada halaman (lihat [Status & Batasan](#-status--batasan-versi-demo)).

---

## 🧭 Peta Navigasi

```mermaid
flowchart TD
    L[Loading] --> K{Sandi aktif?}
    K -- ya --> LK[Layar Sandi]
    K -- tidak --> A
    LK --> A[Aplikasi]
    A --> B[Tab Kasir]
    A --> C[Tab Stok]
    A --> D[Tab Laporan]
    D --> D1[Daftar lengkap<br/>Pengeluaran / Transaksi]
    D --> D2[Pop up detail kartu]
    A --> S[Sidebar / Drawer]

    S --> S1[Aksi Cepat<br/>Tambah Produk · Tambah/Kurangi Stok · Catat Pengeluaran]
    S --> S2[Pengaturan]
    S --> S3[Keluar - demo]

    B -- ketuk foto profil --> P[Sheet Profil<br/>Edit Profil]
    C -- FAB --> C1[Menambah produk]
    C -- FAB --> C2[Kurangi stok]

    S2 --> E1[Edit Profil]
    S2 --> E6[Keamanan]
    E6 --> E6a[Sandi aktif/nonaktif · Ubah sandi · Mode sandi · Pertanyaan]
    S2 --> E2[Tema<br/>Terang/Gelap · 11 warna · Pilih warna]
    S2 --> E3[Kategori Produk]
    S2 --> E4[Hapus Data]
    S2 -. segera hadir .-> E5[Pengaturan Toko · Integrasi · Bantuan]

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

1. **Statistik:** lihat jumlah item dan transaksi hari ini di header. Pada kartu **Total omset**, pilih rentang waktu untuk mengubah grafik.
2. **Catatan Pengeluaran:** tekan **+ Catat** untuk mencatat biaya. Tiga catatan terbaru tampil sebagai kartu.
   - Ketuk kartu untuk melihat pop up detail (judul, kategori, jumlah, waktu, deskripsi).
   - Tekan **Lihat semua** di bawah kartu untuk membuka daftar lengkap.
3. **Filter Kategori:** pilih kategori untuk menyaring **Item Terlaris** dan **Stok Menipis** di bawahnya.
4. **Riwayat Transaksi:** tiga transaksi terbaru tampil sebagai kartu.
   - Ketuk kartu untuk melihat rincian item, total, bayar, dan kembalian.
   - Tekan **Lihat semua** untuk membuka seluruh riwayat.

### 7️⃣ Tema, warna, dan reset data

1. Buka **Sidebar → Pengaturan → Tema**. Sheet ini memuat dua bagian:
   - **Mode:** pilih **Terang** atau **Gelap**.
   - **Warna:** ketuk salah satu warna.

   | Pilihan warna | Keterangan |
   |---|---|
   | Merah, **Oranye (bawaan)**, Kuning, Hijau, Biru muda, Biru tua, Ungu, Pink, Cokelat, Abu-abu | Warna siap pakai |
   | **Hitam/Putih** | Hitam di tema terang, otomatis putih di tema gelap |
   | **Pilih warna** | Atur sendiri lewat slider Corak, Kejenuhan, dan Kecerahan (ada pratinjau dan kode hex), lalu **Terapkan** |

2. Warna berubah langsung di seluruh aplikasi tanpa menghilangkan isi keranjang atau posisi halaman, dan **tersimpan** di perangkat sehingga tetap sama saat aplikasi dibuka lagi.
3. **Pengaturan → Hapus Data** → konfirmasi dengan **Hapus** (tombol di kanan). Seluruh produk, kategori, transaksi, pengeluaran, dan profil akan dikosongkan dan **tidak bisa dikembalikan**. Tema dan warna aplikasi ikut kembali ke bawaan (Terang, Oranye).

---

## 🛠️ Untuk Developer

### Teknologi

| Teknologi | Fungsi |
|---|---|
| Flutter + Dart 3 | Antarmuka dan bahasa (memakai records dan switch expression, jadi butuh Dart 3) |
| `sqflite` | Database lokal SQLite |
| `shared_preferences` | Pengaturan tema dan warna (`theme_mode`, `accent_id`, `accent_custom`) serta data keamanan (`sec_*`) |
| `image_picker` | Foto produk, kategori, dan profil |
| `flutter_launcher_icons` | Ikon launcher Android |

### Struktur folder

```text
lib/
├── main.dart                      # Entry point; MaterialApp (rebuild hanya saat tema berubah)
├── core/
│   ├── theme/
│   │   ├── app_theme.dart         # AppColors (palet dinamis), AccentPalette, tema terang/gelap
│   │   └── accent_options.dart    # BARU: daftar pilihan warna aplikasi
│   ├── app_info.dart              # BARU: konstanta versi tampilan (kAppVersion)
│   └── utils/
│       ├── formatters.dart        # Format rupiah, jam/tanggal, ikon kategori
│       └── sha256.dart            # BARU: SHA-256 + hashSecret untuk sandi
├── data/
│   └── database_helper.dart       # SQLite: koneksi tunggal, query, transaksi atomik, migrasi
├── models/
│   ├── product.dart               # Product, ProductFilter, ProductSort, StockStatus, StockMode
│   ├── shop_profile.dart          # ShopProfile
│   ├── transaction.dart           # Trx, TrxItem, ChartSeries, OmsetRange, BestSeller
│   └── expense.dart               # Expense
├── state/
│   ├── app_state.dart             # State terpusat (ChangeNotifier singleton) + logika laporan
│   └── security_state.dart        # BARU: sandi, mode, pertanyaan keamanan
└── ui/
    ├── navigation/                # app_navigator.dart (helper sheet/dialog/snackbar), main_navigation.dart
    ├── screens/
    │   ├── cashier_screen.dart
    │   ├── inventory_screen.dart  # Termasuk speed dial FAB
    │   ├── report_screen.dart            # Urutan: statistik, pengeluaran, filter, terlaris, stok menipis, transaksi
    │   ├── expense_list_screen.dart      # BARU: daftar lengkap pengeluaran
    │   ├── transaction_list_screen.dart  # BARU: daftar lengkap transaksi
    │   ├── category_detail_screen.dart   # BARU
    │   ├── security_screen.dart          # BARU: halaman Keamanan
    │   ├── security_questions_screen.dart # BARU: 7 pertanyaan, minimal 3 aktif
    │   ├── lock_screen.dart              # BARU: layar sandi setelah loading
    │   ├── credential_prompt_screen.dart # BARU: verifikasi / buat sandi
    │   ├── recovery_screen.dart          # BARU: lupa sandi
    │   └── loading_screen.dart        # Logo + indikator; ditahan 2 detik setelah data siap
    └── widgets/                   # Sheet, dialog, kartu, dan komponen bersama
        ├── menu_row.dart                 # BARU: baris menu seragam (profil & pengaturan)
        ├── category_sheet.dart           # BARU: daftar kategori + CategoryAvatar
        ├── category_form_dialog.dart     # BARU: pop up kategori baru
        ├── credential_entry.dart         # BARU: PIN pad, pola, password + SecurityPage/WhiteButton
        ├── accent_sheet.dart             # BARU: kisi warna + dialog Pilih warna (dipakai di sheet Tema)
        ├── report_tiles.dart             # BARU: kartu pengeluaran/transaksi + pop up detail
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
| Warna aplikasi | `AppColors` adalah getter yang membaca `AccentPalette` aktif, jadi **tidak boleh dipakai di konteks `const`**. Palet diturunkan dari satu warna aksen (HSL) lewat `AppColors.apply(accent, isDark:)` |
| Ganti warna | `AppState.setAccent()` → `apply` → `notifyListeners()` → `_repaintApp()` (menandai seluruh element dirty agar widget yang membaca warna statis ikut dibangun ulang, tanpa kehilangan state) |
| Kontras teks | Teks/ikon di atas warna aksen memakai `AppColors.onAccent` (putih atau gelap sesuai luminans); chip terpilih memakai `onAccentChip`. Hindari `Colors.white` untuk elemen di atas aksen |
| Tema gelap | Aksen yang terlalu gelap otomatis dicerahkan (hitam → putih) agar terbaca |
| Keamanan | `SecurityState` (singleton `ChangeNotifier`) menyimpan mode, hash sandi, dan hash jawaban. Kunci `sec_enabled`, `sec_mode`, `sec_salt`, `sec_hash`, `sec_answer_salt`, `sec_answers` |
| Hash sandi | `hashSecret()` di `core/utils/sha256.dart`: SHA-256 murni Dart (tanpa paket tambahan), bergaram, 1000 putaran; perbandingan waktu-tetap |
| Format sandi | PIN = digit; pola = indeks titik dipisah `-` (contoh `0-1-2-5`); password = teks |
| Alur kunci | `MyApp` memuat `AppState` dan `SecurityState` bersamaan; setelah jeda splash, jika `SecurityState.enabled` maka `LockScreen` ditampilkan sebelum `MainNavigation` |
| Layar sandi | `CredentialEntry` (PIN/pola/password) dipakai ulang oleh `LockScreen`, `CredentialPromptScreen` (verifikasi/buat), dan pemulihan |
| Splash | `MyApp.splashDuration` (bawaan 2 detik) dihitung **setelah** `AppState.initialize()` selesai |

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

Format `versi+build` di `pubspec.yaml`. Versi rilis berikutnya: **`0.2.0-alpha.2`**, contoh `version: 0.2.0-alpha.2+1`. Samakan juga `kAppVersion` di `lib/core/app_info.dart`.

| Bagian | Aturan |
|---|---|
| `0.2.0-alpha.2` | `0.2.0` = paket fitur kedua (keamanan sandi). Akhiran `-alpha.N` menandai tahap uji awal; naikkan `N` untuk tiap rilis alpha berikutnya. Setelah stabil: `0.2.0`, lalu `1.0.0` saat siap dipakai toko nyata. Akhiran pra-rilis hanya cocok untuk Android; iOS hanya menerima angka murni `x.y.z` |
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
| T-03 | Pengaturan | Buka Pengaturan | Urutan: Edit Profil, Pengaturan Toko, Keamanan, Integrasi, Tema, Kategori Produk, Bantuan, lalu Hapus Data (tidak ada menu Warna terpisah) |
| T-04 | Pengaturan | Ketuk Integrasi / Pengaturan Toko / Bantuan | Snackbar "Segera hadir" |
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
| T-28 | Warna | Pengaturan → Tema → ketuk tiap warna di bagian Warna | Header, tombol, chip, FAB, ikon, dan latar halaman berubah seragam; warna terpilih diberi cincin dan centang |
| T-29 | Warna | Ganti warna saat keranjang Kasir berisi item | Keranjang, pencarian, dan posisi gulir tidak hilang |
| T-30 | Warna | Pilih **Kuning** | Teks di header, tombol, dan chip terpilih berwarna gelap dan terbaca |
| T-31 | Warna | Pilih **Hitam/Putih**, lalu ganti ke tema Gelap | Aksen menjadi putih/terang dan tetap terbaca |
| T-32 | Warna | **Pilih warna** → geser slider → Terapkan | Pratinjau dan hex sesuai; warna kustom berlaku dan menu menampilkan "Kustom" |
| T-33 | Warna | Pilih warna, tutup paksa aplikasi, buka lagi | Warna tetap sama |
| T-34 | Warna | Hapus Data | Warna dan tema kembali ke Oranye dan Terang |
| T-35 | Loading | Buka aplikasi dari awal | Logo tampil jelas dan layar loading bertahan sekitar 2 detik setelah data siap, lalu masuk ke halaman utama |
| T-36 | Laporan | Buka tab Laporan | Urutan: statistik (header + omset), Catatan Pengeluaran, Filter Kategori, Item Terlaris, Stok Menipis, Riwayat Transaksi |
| T-37 | Laporan | Catat 5 pengeluaran | Hanya 3 terbaru tampil sebagai kartu; ada tombol **Lihat semua** |
| T-38 | Laporan | Tekan Lihat semua pada pengeluaran | Halaman daftar menampilkan semua catatan, terbaru di atas |
| T-39 | Laporan | Ketuk kartu pengeluaran | Pop up berisi judul, kategori, jumlah, waktu, deskripsi (atau "-" jika kosong) |
| T-40 | Laporan | Lakukan 4 transaksi lalu lihat Riwayat Transaksi | Hanya 3 terbaru tampil; **Lihat semua** membuka daftar lengkap |
| T-41 | Laporan | Ketuk kartu transaksi | Pop up berisi kode, waktu, rincian item, total, bayar, kembali; angka sesuai transaksi |
| T-42 | Laporan | Belum ada pengeluaran/transaksi | Tampil pesan kosong, tanpa tombol Lihat semua |
| T-43 | Tema | Pengaturan → Tema | Satu sheet berisi Mode Terang/Gelap, daftar warna, dan Pilih warna |
| T-44 | Tema | Pilih warna → tutup sheet → tutup paksa aplikasi → buka lagi | Mode dan warna tetap seperti terakhir dipilih |
| T-45 | Keamanan | Pengaturan → Keamanan | Halaman berisi switch Sandi aplikasi, Buat/Ubah Sandi, Mode Sandi, Pertanyaan Keamanan |
| T-46 | Keamanan | Nyalakan switch tanpa pertanyaan terjawab | Diminta membuat sandi dulu, lalu halaman Pertanyaan; batal di sana → switch tetap mati |
| T-47 | Keamanan | Aktifkan hanya 2 pertanyaan lalu Simpan | Ditolak: "Aktifkan minimal 3 pertanyaan" |
| T-48 | Keamanan | Aktifkan pertanyaan tanpa mengisi jawaban | Muncul "Jawaban wajib diisi" pada pertanyaan itu |
| T-49 | Keamanan | Buat PIN dengan konfirmasi berbeda | Muncul "Tidak sama, ulangi dari awal" dan kembali ke langkah 1 |
| T-50 | Keamanan | Buat pola kurang dari 4 titik | Muncul "Pola minimal 4 titik" |
| T-51 | Keamanan | Buat password kurang dari 6 karakter | Muncul "Password minimal 6 karakter" |
| T-52 | Sandi | Aktifkan sandi, tutup paksa, buka lagi | Urutan: loading → layar sandi → halaman utama |
| T-53 | Sandi | Layar sandi di mode PIN, pola, dan password | Latar warna aksen, tombol putih, tulisan tombol berwarna aksen di ketiga mode |
| T-54 | Sandi | Masukkan sandi salah | Pesan "… salah", input dikosongkan, perangkat bergetar |
| T-55 | Sandi | Salah 5 kali berturut-turut | Input terkunci 30 detik dengan hitung mundur, lalu bisa dicoba lagi |
| T-56 | Sandi | Lupa sandi → jawab 3 pertanyaan dengan benar → sandi baru | Sandi baru berlaku dan aplikasi terbuka |
| T-57 | Sandi | Lupa sandi → jawaban salah | Muncul "Jawaban tidak cocok"; tidak bisa membuat sandi baru |
| T-58 | Keamanan | Ganti mode PIN → Pola | Diminta sandi lama, lalu membuat pola baru; layar sandi memakai pola |
| T-59 | Keamanan | Matikan switch | Meminta sandi saat ini; setelahnya aplikasi terbuka tanpa layar sandi |
| T-60 | Keamanan | Ubah warna aksen lalu buka layar sandi | Latar dan warna tulisan tombol mengikuti warna aksen baru (cek juga Kuning dan Hitam/Putih di tema gelap) |
| T-61 | Keamanan | Hapus Data saat sandi aktif | Sandi dan pertanyaan terhapus; aplikasi dibuka berikutnya tanpa layar sandi |
| T-62 | Versi | Buka Pengaturan, gulir ke bawah | Tertulis "Kastok v0.2.0-alpha.2" |

### Kasus tepi yang perlu dicoba

| Kasus | Yang diamati |
|---|---|
| Layar kecil dan font besar | Teks tidak terpotong; tombol template harga tidak overflow |
| Keyboard terbuka di form | Form tetap bisa digulir; tombol tidak tertutup |
| Foto dihapus dari galeri setelah dipasang | Aplikasi tidak crash; ikon pengganti tampil |
| Angka sangat besar di MIN/MAX/harga | Dibatasi 9 digit; tidak crash |
| Rename kategori lalu cepat menekan +10 | Tidak ada kategori nama lama muncul setelah restart |
| Pindah halaman saat FAB terbuka | Tidak ada error `Hero` di log |
| Warna kustom ekstrem (hampir putih / hampir hitam) | Teks dan ikon di atas aksen tetap terbaca di tema terang dan gelap |
| Ganti warna saat sheet/dialog terbuka | Sheet dan dialog ikut berubah warna tanpa menutup |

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
