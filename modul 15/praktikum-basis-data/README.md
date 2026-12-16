# OLUTRA — Jejaring Limbah Digital
Proyek Praktik Basis Data (RPL24108) · Kelompok TempleOS

## Ringkasan proses bisnis
OLUTRA menghubungkan rumah tangga, UMKM, dan industri yang memiliki limbah
bernilai guna. Pengguna menyetorkan limbah sesuai jenisnya, admin menimbang dan
memverifikasi setoran, lalu data setoran dipakai untuk pencarian, filter, dan
laporan per kategori. Rincian rancangan ada di `design/rancangan_basis_data.md`.

## DBMS
| Peran | DBMS | Isi |
|-------|------|-----|
| Sumber (utama) | MySQL/MariaDB | Database `olutra_jejaring_limbah_digital` (5 tabel relasional) |
| Tujuan migrasi | Elasticsearch | Index `setoran` (dokumen hasil denormalisasi) |

## Struktur repositori
```
praktikum-basis-data/
├── README.md
├── design/      rancangan_basis_data.md (proses bisnis, ERD, struktur dokumen)
├── mysql/       skrip DDL & data uji MySQL/MariaDB
├── target-db/   mapping, sinkronisasi, dan skrip CRUD Elasticsearch
├── evidence/    screenshot bukti CRUD
└── docs/        lembar_kerja_modul_15.md
```

## Cara menjalankan
Prasyarat: MySQL/MariaDB dan Elasticsearch (port 9200) aktif, Python 3 dengan
`pip install mysql-connector-python elasticsearch`.

```bash
# 1. Buat database MySQL beserta data uji
mysql -u root -p < mysql/olutra_jejaring_limbah_digital.sql

# 2. Buat index Elasticsearch dengan mapping eksplisit (menghapus index lama)
python target-db/01_mapping_setoran.py

# 3. Sinkronkan data MySQL -> Elasticsearch (bisa diulang; hanya data baru yang dikirim)
python target-db/es_client.py

# 4. Unjuk kerja CRUD
python target-db/02_crud_setoran.py
```
Alternatif langkah 2 dan 4 lewat Kibana Dev Tools: buka file `.http` dengan
nama yang sama, lalu jalankan perintahnya satu per satu.

## Alur demonstrasi (± 5 menit)
1. Jelaskan proses bisnis dan ERD (`design/`).
2. Tunjukkan database MySQL di phpMyAdmin.
3. Jalankan `es_client.py`, tunjukkan ringkasan sinkronisasi.
4. Jalankan `02_crud_setoran.py`: SELECT → INSERT → UPDATE → DELETE, sambil
   menjelaskan `_version` yang naik dan `found: false` setelah DELETE.
5. Jalankan `es_client.py` sekali lagi untuk menunjukkan "Tidak ada data baru".
