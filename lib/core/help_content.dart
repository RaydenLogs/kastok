import 'package:flutter/material.dart';

/// Satu topik bantuan: apa yang bisa dikerjakan, langkah-langkahnya, dan tips singkat.
class HelpTopic {
  const HelpTopic({
    required this.icon,
    required this.title,
    required this.summary,
    required this.steps,
    this.tip,
  });

  final IconData icon;
  final String title;
  final String summary; // Satu kalimat: apa yang bisa dilakukan
  final List<String> steps;
  final String? tip;
}

/// Daftar topik bantuan, urut dari yang pertama kali dipakai.
const kHelpTopics = <HelpTopic>[
  HelpTopic(
    icon: Icons.storefront_rounded,
    title: 'Mengatur profil toko',
    summary: 'Isi nama, role, nama toko, alamat, dan foto profil.',
    steps: [
      'Ketuk foto profil di header, atau buka sidebar (ikon garis tiga).',
      'Pilih Edit Profil, isi data, lalu tekan Simpan.',
    ],
    tip: 'Edit Profil juga ada di Pengaturan.',
  ),
  HelpTopic(
    icon: Icons.category_rounded,
    title: 'Mengelola kategori',
    summary: 'Kelompokkan produk, beri foto dan deskripsi, ubah atau hapus.',
    steps: [
      'Buka Pengaturan → Kategori Produk → Tambah Kategori.',
      'Isi nama (wajib), deskripsi dan foto (opsional), lalu Buat Kategori.',
      'Ketuk kategori untuk membuka detail: ubah nama, foto, deskripsi, dan lihat produk di dalamnya.',
    ],
    tip:
        'Kategori hanya bisa dihapus jika kosong. Jika masih ada produk, pindahkan produknya dulu.',
  ),
  HelpTopic(
    icon: Icons.add_box_rounded,
    title: 'Menambah produk baru',
    summary: 'Daftarkan barang dengan foto, harga, stok, dan kategori.',
    steps: [
      'Buka tab Stok, ketuk tombol +, lalu pilih Menambah produk → Produk Baru.',
      'Isi nama, harga, stok, dan stok minimum, lalu pilih kategori.',
      'Belum ada kategori yang cocok? Tekan Tambah Kategori di form yang sama.',
      'Tekan Tambah Produk.',
    ],
    tip: 'Stok minimum menentukan kapan produk ditandai Menipis.',
  ),
  HelpTopic(
    icon: Icons.inventory_2_rounded,
    title: 'Menambah dan mengurangi stok',
    summary: 'Catat barang masuk dan barang keluar di luar penjualan.',
    steps: [
      'Tambah stok: tombol +10 di kartu produk, atau tombol + → Menambah produk → Produk Sudah Ada.',
      'Kurangi stok: tombol + → Kurangi stok, pilih produk, jumlah, dan alasan (Rusak, Kadaluarsa, Hilang, Lainnya).',
      'Ketuk kartu produk untuk mengubah detail atau menghapus produk.',
    ],
    tip: 'Penjualan di Kasir mengurangi stok otomatis, tidak perlu dicatat lagi.',
  ),
  HelpTopic(
    icon: Icons.filter_list_rounded,
    title: 'Mencari dan memfilter produk',
    summary: 'Temukan produk lewat pencarian, kategori, stok, harga, dan urutan.',
    steps: [
      'Ketik nama di kolom Cari produk.',
      'Ketuk ikon filter untuk memilih kategori, ketersediaan stok, dan urutan.',
      'Batas harga: isi MIN dan/atau MAX, atau ketuk template 0-10RB, 10RB-25RB, 25RB+.',
      'Tekan Terapkan, atau Reset untuk mengosongkan semua pilihan.',
    ],
    tip: 'Kosongkan MAX jika tidak ingin membatasi harga tertinggi.',
  ),
  HelpTopic(
    icon: Icons.point_of_sale_rounded,
    title: 'Melayani penjualan',
    summary: 'Keranjang, diskon, PPN, metode bayar, dan kembalian.',
    steps: [
      'Buka tab Kasir, pilih kategori atau cari produk.',
      'Ketuk produk atau tombol + untuk menambah ke keranjang. Ubah jumlah dengan - / +, atau ketuk angkanya untuk mengetik.',
      'Ketuk bilah keranjang di bawah layar.',
      'Isi catatan transaksi, diskon (Rp atau %), dan nyalakan PPN bila perlu.',
      'Pilih metode pembayaran: Tunai, Transfer, QRIS, atau E-wallet. Untuk Tunai, isi uang bayar atau pilih saran nominal; selain tunai dianggap dibayar pas.',
      'Tekan Bayar. Struk tampil di layar dan bisa dibagikan.',
    ],
    tip:
        'Metode non-tunai hanya dicatat, bukan terhubung ke penyedia pembayaran. Keranjang tersimpan otomatis walau aplikasi ditutup.',
  ),
  HelpTopic(
    icon: Icons.pause_circle_rounded,
    title: 'Menahan pesanan',
    summary: 'Simpan keranjang sementara untuk melayani pembeli lain.',
    steps: [
      'Di layar keranjang, tekan Tahan, lalu beri nama pesanan (opsional).',
      'Keranjang dikosongkan dan pesanan tersimpan.',
      'Ketuk Pesanan ditahan di header Kasir, lalu pilih pesanan untuk melanjutkan.',
    ],
    tip: 'Produk yang stoknya sudah habis akan dilewati saat pesanan dilanjutkan.',
  ),
  HelpTopic(
    icon: Icons.assignment_return_rounded,
    title: 'Struk, retur, dan pembatalan',
    summary: 'Lihat struk, kembalikan sebagian barang, atau batalkan transaksi.',
    steps: [
      'Buka Laporan → Riwayat Transaksi, lalu ketuk kartu transaksi.',
      'Lihat struk untuk menampilkan dan membagikan struk sebagai gambar.',
      'Retur barang: pilih barang dan jumlah yang dikembalikan pembeli. Stok bertambah kembali dan nilai retur tampil.',
      'Batalkan transaksi: stok dikembalikan dan transaksi tidak dihitung lagi di laporan.',
    ],
    tip:
        'Nilai retur dihitung proporsional terhadap diskon dan PPN. Pembatalan tidak bisa dibatalkan lagi.',
  ),
  HelpTopic(
    icon: Icons.bar_chart_rounded,
    title: 'Membaca laporan',
    summary: 'Pantau omset, produk terlaris, stok menipis, dan riwayat transaksi.',
    steps: [
      'Buka tab Laporan. Dari atas: statistik, catatan pengeluaran, filter kategori, item terlaris, stok menipis, riwayat transaksi.',
      'Pada kartu Total omset, pilih rentang waktu (1 Jam sampai 1 Tahun) untuk mengubah grafik.',
      'Pilih kategori di Filter Kategori untuk menyaring Item Terlaris dan Stok Menipis.',
      'Kartu transaksi menampilkan total, bayar, dan kembalian. Ketuk untuk rincian item, atau tekan Lihat semua untuk seluruh riwayat (bisa dicari dan difilter tanggal).',
    ],
  ),
  HelpTopic(
    icon: Icons.receipt_long_rounded,
    title: 'Mencatat pengeluaran',
    summary: 'Simpan biaya bahan, operasional, gaji, dan lainnya.',
    steps: [
      'Di tab Laporan, tekan + Catat pada Catatan Pengeluaran (atau lewat sidebar).',
      'Isi keperluan, nominal, kategori, dan catatan (opsional), lalu simpan.',
      'Ketuk kartu catatan untuk melihat detail. Tekan Lihat semua untuk seluruh catatan.',
    ],
    tip: 'Kartu "Omset - pengeluaran" menunjukkan sisa kas hari ini.',
  ),
  HelpTopic(
    icon: Icons.sticky_note_2_rounded,
    title: 'Membuat catatan',
    summary: 'Simpan catatan biasa dan catatan pengeluaran dalam satu tempat.',
    steps: [
      'Buka tab Catatan, lalu ketuk tombol +.',
      'Pilih Catatan baru untuk catatan biasa, atau Catatan pengeluaran untuk mencatat biaya.',
      'Ketuk kartu untuk melihat detail, tanggal dibuat dan terakhir diedit, lalu edit atau hapus.',
      'Cari lewat kolom pencarian dan saring dengan Semua, Catatan biasa, atau Pengeluaran.',
      'Tahan kartu untuk menyematkannya di bagian atas. Tahan lagi untuk melepas.',
      'Ubah tampilan grid menjadi 2, 3, atau 4 kolom lewat tombol Kolom.',
    ],
    tip:
        'Catatan pengeluaran tersinkron dengan Laporan: mengubahnya di satu tempat memperbarui yang lain.',
  ),
  HelpTopic(
    icon: Icons.palette_rounded,
    title: 'Mengubah tema dan warna',
    summary: 'Pilih mode terang atau gelap dan warna utama aplikasi.',
    steps: [
      'Buka Pengaturan → Tema.',
      'Pilih Terang atau Gelap.',
      'Ketuk salah satu warna, atau Pilih warna untuk membuat warna sendiri.',
    ],
    tip: 'Pilihan tersimpan dan tetap berlaku saat aplikasi dibuka lagi.',
  ),
  HelpTopic(
    icon: Icons.security_rounded,
    title: 'Mengunci aplikasi dengan sandi',
    summary: 'Lindungi data toko dengan PIN, pola, atau password.',
    steps: [
      'Buka Pengaturan → Keamanan, lalu nyalakan Sandi aplikasi.',
      'Buat sandi dan ketik ulang untuk konfirmasi.',
      'Aktifkan dan jawab minimal 3 dari 7 Pertanyaan Keamanan.',
      'Ganti cara membuka lewat Mode Sandi (PIN 6 digit, pola minimal 4 titik, atau password minimal 6 karakter).',
      'Lupa sandi? Ketuk Lupa sandi? di layar sandi, jawab 3 pertanyaan, lalu buat sandi baru.',
    ],
    tip:
        'Ingat jawaban pertanyaan keamanan. Hanya itu cara memulihkan sandi.',
  ),
  HelpTopic(
    icon: Icons.store_mall_directory_rounded,
    title: 'Mengatur toko dan tampilan struk',
    summary: 'Atur nama toko, alamat, telepon, logo struk, dan catatan kaki.',
    steps: [
      'Buka Pengaturan → Pengaturan Toko.',
      'Ubah nama toko, alamat, nomor telepon, dan catatan kaki struk.',
      'Pilih logo struk dan aktifkan Tampilkan logo di struk digital bila perlu.',
      'Tekan Simpan Pengaturan.',
    ],
  ),
  HelpTopic(
    icon: Icons.backup_rounded,
    title: 'Backup dan pulihkan data lokal',
    summary: 'Simpan seluruh database dan foto ke berkas ZIP lokal.',
    steps: [
      'Buka Pengaturan → Integrasi.',
      'Tekan Bagikan Backup untuk mengirim berkas ke perangkat lain, atau Simpan Lokal.',
      'Atur jadwal Backup Otomatis Berkala (Harian/Mingguan) dan folder tujuan bila diperlukan.',
      'Untuk memulihkan, tekan Pulihkan lalu pilih berkas backup (.zip).',
    ],
    tip: 'Buat backup rutin sebelum mengganti atau mereset perangkat.',
  ),
  HelpTopic(
    icon: Icons.print_rounded,
    title: 'Cetak struk ke printer Bluetooth',
    summary: 'Hubungkan printer thermal 58 mm untuk mencetak struk transaksi.',
    steps: [
      'Pasangkan printer Bluetooth di pengaturan Bluetooth ponsel.',
      'Buka Pengaturan → Integrasi → Pilih Printer, lalu tekan Tes Cetak.',
      'Setelah transaksi selesai, tekan Cetak pada layar struk.',
    ],
  ),
  HelpTopic(
    icon: Icons.file_download_outlined,
    title: 'Mengekspor laporan ke PDF dan CSV',
    summary: 'Bagikan ringkasan laporan penjualan dan pengeluaran dalam format PDF atau CSV.',
    steps: [
      'Buka tab Laporan.',
      'Tekan Ekspor PDF atau Ekspor CSV di bawah grafik omset.',
      'Pilih tujuan berbagi untuk menyimpan atau mengirim berkas.',
    ],
  ),
  HelpTopic(
    icon: Icons.delete_forever_rounded,
    title: 'Menghapus semua data',
    summary: 'Kosongkan produk, kategori, transaksi, pengeluaran, profil, dan sandi.',
    steps: [
      'Buka Pengaturan → Hapus Data.',
      'Tekan Hapus pada dialog konfirmasi.',
    ],
    tip: 'Tindakan ini tidak bisa dibatalkan. Gunakan hanya jika data lama tidak diperlukan.',
  ),
];

/// Tips penggunaan umum.
const kHelpTips = <String>[
  'Isi stok minimum tiap produk agar peringatan Menipis muncul tepat waktu.',
  'Beri foto pada produk dan kategori supaya lebih cepat dikenali di Kasir.',
  'Catat pengeluaran setiap hari agar angka "Omset - pengeluaran" akurat.',
  'Cek tab Laporan tiap penutupan toko: lihat Item Terlaris dan Stok Menipis untuk rencana belanja.',
  'Sidebar punya Aksi Cepat: tambah produk, tambah/kurangi stok, dan catat pengeluaran tanpa pindah tab.',
  'Data tersimpan hanya di perangkat ini. Menghapus aplikasi atau data aplikasi menghilangkannya.',
  'Ganti sandi secara berkala dan jangan bagikan jawaban pertanyaan keamanan.',
];
