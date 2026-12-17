# Praktikum Basis Data – Modul 11
## Perkembangan DBMS dan Lingkup Penerapan Basis Data

**Mata Kuliah:** Praktik Basis Data (RPL24108) · Pertemuan 11
**Kelompok:** TempleOS · Teknologi Rekayasa Perangkat Lunak · Politeknik Negeri Madiun

| Nama | NIM |
|---|---|
| Adly Nourus Zaman Assidiq | 264311002 |
| Dimas Pramodya Bagaskara | 264311012 |
| Muhammad Ridwan Nazim | 264311021 |

**Bidang penerapan:** OLUTRA, marketplace limbah bernilai guna yang mendukung SDG 12. Limbah dikumpulkan dari rumah tangga dan UMKM, lalu disalurkan ke industri (B2B) atau ke pengguna lain (B2C/B2B mikro).

## Struktur Repository

```
modul 11/
├── sql/
│   ├── 01_database.sql          # membuat database olutra_katalog_limbah
│   ├── 02_tabel.sql             # tabel pengguna, jenis_sampah, setoran (+ kolom JSON detail_tambahan)
│   ├── 03_data_awal.sql         # data awal fiktif (pengguna, jenis sampah, setoran tanpa JSON)
│   └── 04_pengujian_json.sql    # INSERT, SELECT, UPDATE, tambah/hapus atribut, filter, fungsi JSON
├── dokumentasi/
│   ├── perbandingan_dbms.pdf    # MySQL vs SQLite vs PostgreSQL + alasan pemilihan
│   ├── analisis_objek.pdf       # konsep objek, pemodelan objek, perbedaan dengan relasional, ORM
│   ├── lingkup_penerapan.pdf    # kebutuhan OLUTRA, model data, fitur DBMS, alasan teknologi
│   ├── worksheet_modul11.pdf    # lembar kerja (praktik + post-test)
│   └── screenshots/             # bukti pengujian JSON di phpMyAdmin
├── diagram/
│   └── pemodelan_objek.png      # class, atribut, method, inheritance
└── README.md
```

## Cara Menjalankan (MariaDB / XAMPP / phpMyAdmin)

Jalankan berurutan di tab SQL phpMyAdmin, atau lewat terminal:

```bash
mysql -u root -p < sql/01_database.sql
mysql -u root -p < sql/02_tabel.sql
mysql -u root -p < sql/03_data_awal.sql
mysql -u root -p < sql/04_pengujian_json.sql
```

Keempat skrip sudah diuji berurutan di MariaDB 10.11 tanpa error.

## Implementasi JSON

Kolom `detail_tambahan` (tipe `JSON`) pada tabel `setoran` menyimpan atribut limbah yang berbeda tiap setoran. Contohnya kaleng punya `merk` dan `tipe_jumlah`, plastik punya `catatan`, dan kardus punya `jam_penjemputan` serta `jenis_kardus`.

| Pengujian | Fungsi | Bukti |
|---|---|---|
| Menyimpan JSON | `INSERT ... '{"kondisi": "bersih", ...}'` | `01-data-setoran-json.png` |
| Membaca atribut | `JSON_EXTRACT(detail_tambahan, '$.metode_setor')` | `02`–`04` |
| Mengubah atribut | `JSON_SET(detail_tambahan, '$.kondisi', 'kotor')` | `05`–`07` |
| Menambah atribut | `JSON_SET(detail_tambahan, '$.merk_botol', 'pepsi')` | `08`–`10` |
| Menghapus atribut | `JSON_REMOVE(detail_tambahan, '$.merk_botol')` | `11` |
| Pencarian berdasarkan atribut | `WHERE JSON_UNQUOTE(JSON_EXTRACT(...)) = 'dijemput'` | `12`–`13` |
| Fungsi pendukung | `JSON_OBJECT`, `JSON_ARRAY`, `JSON_VALID`, `JSON_LENGTH` | `14`–`17` |

**Manfaat JSON untuk data dengan struktur bervariasi:**
- Hemat kolom, karena atribut khusus tidak perlu dibuatkan kolom sendiri, sehingga skema tabel tidak membengkak.
- Tidak ada sel kosong, karena tiap baris hanya menyimpan atribut yang memang dimilikinya.
- Atribut baru cukup ditulis di JSON tanpa perlu `ALTER TABLE`.

## DBMS yang Dipilih: PostgreSQL

| Alasan | Penjelasan |
|---|---|
| Data relasional dan bernilai uang | Foreign key, constraint, dan transaksi ACID menjaga stok dan nilai transaksi tetap akurat |
| Banyak pengguna bersamaan | MVCC membuat pembaca dan penulis tidak saling menunggu |
| Atribut limbah beragam | JSONB menyimpan atribut berbeda tiap jenis tanpa menambah tabel |
| Pengembangan ke depan | PostGIS untuk pencocokan lokasi penjual–pembeli, window function untuk analitik |
| Biaya | Gratis dan *open source* |

Praktik JSON dikerjakan di MariaDB karena database proyek dibuat di sana. PostgreSQL punya padanan yang lebih kuat lewat JSONB (`->>`, `@>`, `jsonb_set`, indeks GIN).

## Catatan

Semua data contoh bersifat fiktif. Repository tidak menyimpan password atau kredensial database asli.
