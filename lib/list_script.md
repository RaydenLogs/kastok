lib/
├── main.dart                         # Entry point & MaterialApp (rebuild hanya saat tema berubah)
├── core/
│   ├── theme/
│   │   └── app_theme.dart            # Palet warna (AppColors) & tema terang/gelap (AppTheme)
│   └── utils/
│       └── formatters.dart           # Format rupiah, jam/tanggal, dan ikon kategori/pengeluaran
├── data/
│   └── database_helper.dart          # Pengelola SQLite lokal (koneksi tunggal, batch query, transaksi atomik)
├── models/
│   ├── expense.dart                  # Model Expense & kExpenseCategories
│   ├── product.dart                  # Model Product, StockMode, ProductFilter, ProductSort, StockStatus
│   ├── shop_profile.dart             # Model ShopProfile
│   └── transaction.dart              # Model Trx, TrxItem, ChartSeries, OmsetRange, BestSeller
├── state/
│   └── app_state.dart                # State terpusat aplikasi & logika laporan
└── ui/
    ├── navigation/
    │   ├── app_navigator.dart        # Helper global (tabIndex, drawer, snackbar, dialog, bottom sheet)
    │   └── main_navigation.dart      # Kerangka utama (Scaffold + Drawer + NavigationBar)
    ├── screens/
    │   ├── category_detail_screen.dart # Halaman detail kategori (edit nama/foto/deskripsi, daftar produk)
    │   ├── cashier_screen.dart       # Halaman Kasir (katalog, keranjang, checkout)
    │   ├── inventory_screen.dart     # Halaman Stok (ringkasan kategori, daftar stok, restock +10)
    │   └── report_screen.dart        # Halaman Laporan (grafik omset, terlaris, stok menipis, pengeluaran)
    └── widgets/
        ├── app_header.dart           # Header gradien bergelombang & ProfileAvatar
        ├── app_sheet.dart            # Kerangka bottom sheet aman dari keyboard
        ├── category_form_dialog.dart # Pop up form kategori baru
        ├── category_sheet.dart       # Daftar kategori & CategoryAvatar
        ├── menu_row.dart             # Baris menu seragam (profil & pengaturan)
        ├── app_sidebar.dart          # Drawer navigasi & aksi cepat
        ├── checkout_sheet.dart       # Bottom sheet keranjang & pembayaran
        ├── expense_sheet.dart        # Bottom sheet catat pengeluaran
        ├── filter_button.dart        # Tombol filter bulat dengan indikator aktif
        ├── filter_sheet.dart         # Bottom sheet filter & urutkan produk
        ├── image_pick_box.dart       # Pemilih gambar kamera/galeri
        ├── omset_bar_chart.dart      # Diagram batang omset
        ├── pill_chip.dart            # Chip pilihan kategori/filter
        ├── product_card.dart         # Kartu produk di halaman Kasir
        ├── product_form_sheet.dart   # Form tambah/ubah produk
        ├── profile_sheet.dart        # Sheet profil & edit profil
        ├── round_button.dart         # Tombol bulat +/-
        ├── safe_file_image.dart      # Penampil gambar file lokal yang aman dari path kosong/hilang
        ├── search_bar_row.dart       # Bar pencarian + tombol filter bersama
        ├── settings_sheet.dart       # Sheet pengaturan tema, kategori, dan reset data
        ├── stock_adjust_sheet.dart   # Sheet tambah/kurangi stok manual
        └── stock_tile.dart           # Kartu baris produk di halaman Stok
