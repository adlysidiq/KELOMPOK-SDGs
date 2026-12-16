# Analisis Performa Query dan Trade-Off DBMS

**Proyek:** OLUTRA – Sistem Platform Ekonomi Sirkular, Jejaring Digital Bahan Baku Sekunder dari Limbah Bernilai Guna
**DBMS utama:** MySQL/MariaDB · **DBMS tambahan:** Elasticsearch
**Bagian proyek yang diuji:** Listing setoran limbah

---

## 1. Kebutuhan Query

Admin atau pengguna OLUTRA perlu menampilkan daftar setoran limbah berdasarkan kategori tertentu (misalnya Plastik) yang sudah berstatus `disetujui`. Daftar diurutkan dari tanggal setoran terbaru dan dilengkapi nama penyetor, kota, serta jenis limbah. Query menggabungkan lima tabel (`setoran`, `pengguna`, `alamat`, `jenis_limbah`, `kategori_limbah`) lalu memfilter dengan `WHERE` pada nama kategori dan status setoran.

Query awal: [`mysql/query/query-before.sql`](../mysql/query/query-before.sql)
Query hasil optimisasi: [`mysql/query/query-after.sql`](../mysql/query/query-after.sql)
Script indeks: [`mysql/index/index-optimization.sql`](../mysql/index/index-optimization.sql)

## 2. Permasalahan yang Ditemukan (hasil EXPLAIN sebelum optimisasi)

- `setoran` tidak punya indeks di `status_setoran` dan `tanggal_setoran`, sehingga filter status dan `ORDER BY` memicu *Using temporary; Using filesort*.
- `kategori_limbah.nama_kategori` tidak diindeks (akses `ALL`). Tabelnya kecil, jadi dampaknya juga kecil.
- `SELECT *` ikut mengambil kolom sensitif dari `pengguna` (password, email, no_telepon) dan juga `foto_bukti`, padahal tidak dibutuhkan.
- Indeks `id_setoran (id_setoran, id_pengguna, jumlah)` mubazir karena kolom depannya sama dengan PRIMARY KEY.

## 3. Strategi Optimisasi

1. Membuat indeks komposit `setoran(id_jenis, status_setoran, tanggal_setoran)`.
2. Membuat indeks `kategori_limbah(nama_kategori)`.
3. Mengganti `SELECT *` dengan kolom yang benar-benar dibutuhkan.
4. Memindahkan kondisi `status_setoran` ke klausa JOIN dan menyusun JOIN dari kategori → jenis → setoran.

## 4. Perbandingan Sebelum dan Sesudah

| Indikator | Sebelum | Sesudah |
|---|---|---|
| Access type | alamat: ALL · pengguna: eq_ref · setoran: ref · jenis_limbah: eq_ref · kategori_limbah: ALL | kategori_limbah: ref · jenis_limbah: ref · setoran: ref · pengguna: eq_ref · alamat: eq_ref |
| Indeks digunakan | PRIMARY, idx_setoran_pengguna, uq_pengguna_alamat | idx_setoran_jenis_status_tgl + indeks kategori + PRIMARY |
| Estimasi rows | Sesuai jumlah data setoran (±100 ribu baris) | *(lihat screenshot EXPLAIN sesudah)* |
| Extra | Using temporary; Using filesort · Using where · Using join buffer (flat, BNL join) | Using where; Using index; Using temporary; Using filesort · Using index condition |
| Waktu aktual (3 kali uji) | 0,9858 s · 0,8667 s · 0,9093 s → **rata-rata 0,9206 s** | 0,3349 s · 0,2713 s · 0,3544 s → **rata-rata 0,3202 s** |

Bukti: folder [`evidence/explain-before/`](../evidence/explain-before) dan [`evidence/explain-after/`](../evidence/explain-after).

### Kesimpulan

Sebelum optimisasi, waktu eksekusi query terlihat lebih lama. Setelah optimisasi, rata-rata waktu dari tiga kali uji turun dari 0,9206 detik menjadi 0,3202 detik, atau sekitar 2,9 kali lebih cepat. Akses ke `kategori_limbah` berubah dari `ALL` (full scan) menjadi `ref`, dan `alamat` dari `ALL` menjadi `eq_ref`. Join buffer (BNL join) juga tidak muncul lagi.

Hasil ini tetap dipengaruhi ukuran data, statistik tabel, cache, perangkat, dan kondisi sistem saat pengujian, sehingga angka waktu bukan ukuran mutlak.

## 5. Pengujian Transaksi

Script: [`mysql/transaction/transaction-test.sql`](../mysql/transaction/transaction-test.sql) · Bukti: [`evidence/transaction/`](../evidence/transaction)

| Skenario | Operasi | Kondisi Akhir |
|---|---|---|
| Transaksi berhasil | UPDATE + COMMIT | Status setoran 700002 berubah menjadi `disetujui` dan tetap tersimpan setelah COMMIT. |
| Transaksi dibatalkan | UPDATE + ROLLBACK | Selama transaksi, `jumlah` berubah menjadi 99.00. Setelah ROLLBACK, data kembali ke nilai awal. `subtotal_setor` adalah generated column, jadi nilai manualnya diabaikan (Warning 1906) dan dihitung ulang otomatis. |
| Beberapa operasi | 2× UPDATE + COMMIT | Setoran 700006 menjadi `disetujui` dan `stok_limbah` jenis 15 bertambah 41,40 dalam satu transaksi yang sama. |

## 6. Analisis DBMS Tambahan (Elasticsearch)

| Aspek | Hasil Analisis |
|---|---|
| Workload yang ditangani | Pencarian teks (fuzzy dan autocomplete), filter, dan rekap data setoran limbah. Setiap setoran disimpan sebagai satu dokumen JSON di index `setoran`. |
| Keunggulan DBMS | Pencarian teks relevan dan tetap jalan meski ada salah ketik, tanpa perlu JOIN karena data sudah digabung. Filter dan agregasi cepat pada data besar, dan sistem mudah diskalakan. |
| Keterbatasan DBMS | Tidak mendukung transaksi ACID, JOIN, foreign key, maupun trigger. Data jadi duplikat sehingga harus di-index ulang kalau data induk berubah. Data baru bisa dicari setelah jeda sekitar 1 detik, dan butuh sumber daya lebih besar. |
| Data yang tetap di MySQL | Semua data tetap ada di MySQL sebagai sumber utama, terutama transaksi, pembelian, akun pengguna, admin, alamat, dan data sensitif (password, email, no. telepon). Semua operasi tulis juga tetap di MySQL. |
| Alasan pembagian data | MySQL menangani data yang butuh konsistensi dan relasi (ACID, foreign key, COMMIT/ROLLBACK). Elasticsearch hanya dipakai sebagai lapisan pencarian, karena di bagian itu MySQL lemah. |
