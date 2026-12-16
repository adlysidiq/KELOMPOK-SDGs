# Praktikum Basis Data – Modul 14
## Optimisasi Query, Transaksi, dan Evaluasi Jenis Basis Data

**Mata Kuliah:** Praktik Basis Data (RPL24108) · Pertemuan 14
**Kelompok:** TempleOS

| Nama | NIM |
|---|---|
| Adly Nourus Zaman Assidiq | 264311002 |
| Dimas Pramodya Bagaskara | 264311012 |
| Muhammad Ridwan Nazim | 264311021 |

**Proyek:** OLUTRA – Sistem Platform Ekonomi Sirkular, Jejaring Digital Bahan Baku Sekunder dari Limbah Bernilai Guna
**DBMS utama:** MySQL/MariaDB (`olutra_jejaring_limbah_digital`, InnoDB)
**DBMS tambahan:** Elasticsearch
**Bagian proyek yang diuji:** Listing setoran limbah per kategori

## Struktur Repository

```
praktikum-basis-data/
├── mysql/
│   ├── query/
│   │   ├── query-before.sql        # query awal + EXPLAIN
│   │   └── query-after.sql         # query hasil optimisasi + EXPLAIN
│   ├── index/
│   │   └── index-optimization.sql  # script pembuatan indeks
│   └── transaction/
│       └── transaction-test.sql    # skenario COMMIT dan ROLLBACK
├── evidence/
│   ├── explain-before/             # screenshot EXPLAIN & indeks sebelum
│   ├── explain-after/              # screenshot indeks & Extra sesudah
│   └── transaction/                # screenshot pengujian transaksi
├── analysis/
│   └── performance-and-tradeoff.md # tabel perbandingan & trade-off DBMS
└── README.md
```

## Cara Menjalankan

1. Pastikan database `olutra_jejaring_limbah_digital` sudah ada beserta data uji (±100 ribu baris setoran).
2. Jalankan `mysql/query/query-before.sql` lalu catat hasil EXPLAIN.
3. Jalankan `mysql/index/index-optimization.sql`.
4. Jalankan `mysql/query/query-after.sql` lalu bandingkan hasil EXPLAIN.
5. Jalankan `mysql/transaction/transaction-test.sql` per skenario.

## Ringkasan Hasil

- **Optimisasi query:** rata-rata waktu eksekusi turun dari **0,9206 detik** menjadi **0,3202 detik** (sekitar 2,9× lebih cepat) setelah menambah indeks komposit `idx_setoran_jenis_status_tgl`, indeks nama kategori, mengganti `SELECT *`, dan menyusun ulang JOIN.
- **Transaksi:** COMMIT menyimpan perubahan secara permanen; ROLLBACK mengembalikan data ke kondisi awal; beberapa UPDATE dalam satu transaksi tersimpan bersamaan.
- **Trade-off DBMS:** MySQL tetap menjadi sumber data utama (ACID, relasi, data sensitif); Elasticsearch dipakai sebagai lapisan pencarian teks, filter, dan agregasi.

Detail lengkap ada di [`analysis/performance-and-tradeoff.md`](analysis/performance-and-tradeoff.md).
