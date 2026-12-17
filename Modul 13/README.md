# Praktikum Basis Data – Modul 13
## Migrasi Sebagian Data MySQL ke DBMS Tambahan (Elasticsearch)

**Mata Kuliah:** Praktik Basis Data (RPL24108) · Pertemuan 13
**Kelompok:** TempleOS

| Nama | NIM |
|---|---|
| Adly Nourus Zaman Assidiq | 264311002 |
| Dimas Pramodya Bagaskara | 264311012 |
| Muhammad Ridwan Nazim | 264311021 |

| Komponen | Keterangan |
|---|---|
| Nama proyek | OLUTRA – Jejaring Digital Limbah Bernilai Guna |
| DBMS sumber | MySQL/MariaDB (`olutra_jejaring_limbah_digital`) |
| DBMS tujuan | Elasticsearch 9.5.6 |
| Kategori DBMS | Search Engine |
| Bagian proyek yang dipilih | Pencarian jenis limbah dan kategori (data setoran) |

Laporan lengkap: [`Modul 13.pdf`](Modul%2013.pdf)

## Struktur Repository

```
Modul 13/
├── mysql/
│   └── source-schema-and-data/
│       ├── olutra_schema.sql          # struktur tabel sumber
│       └── README.md                  # tabel yang dipakai & lokasi data lengkap
├── migration/
│   ├── extraction/
│   │   ├── extract_setoran.sql        # query JOIN 5 tabel
│   │   └── extract_setoran.py         # MySQL -> data/setoran_raw.json
│   ├── transformation/
│   │   └── transform_setoran.py       # baris relasional -> dokumen JSON (NDJSON)
│   └── loading/
│       ├── load_setoran.py            # Bulk API + validasi _count
│       └── load_setoran_curl.md       # alternatif loading dengan curl
├── target-dbms/
│   ├── structure/mapping_setoran.http # pembuatan index & mapping
│   ├── crud/crud_setoran.http         # Create, Read, Update, Delete
│   └── workload-query/workload_setoran.http  # full-text, fuzzy, autocomplete, filter, sort
├── evidence/
│   └── screenshots/                   # bukti hasil pengujian
└── README.md
```

## Alur Migrasi

```
MySQL ──(extraction: JOIN 5 tabel)──> setoran_raw.json
      ──(transformation: denormalisasi, ubah tipe & nama field)──> setoran_bulk.ndjson
      ──(loading: Bulk API)──> Elasticsearch index `setoran`
```

## Cara Menjalankan

Prasyarat: MySQL/MariaDB dan Elasticsearch (`http://localhost:9200`) aktif, Python 3 dengan
`pip install mysql-connector-python elasticsearch`. Jalankan dari folder `Modul 13`.

1. Buat index dan mapping: jalankan `target-dbms/structure/mapping_setoran.http` (Kibana Dev Tools / Postman).
2. Ekstraksi: `python migration/extraction/extract_setoran.py`
3. Transformasi: `python migration/transformation/transform_setoran.py`
4. Loading: `python migration/loading/load_setoran.py`
5. Validasi: bandingkan `SELECT COUNT(*) FROM setoran;` di MySQL dengan `GET setoran/_count`.
6. Pengujian: jalankan `target-dbms/crud/crud_setoran.http` lalu `target-dbms/workload-query/workload_setoran.http`.

## Pemetaan Struktur Data

| Sumber (MySQL) | Tujuan (Elasticsearch) | Transformasi |
|---|---|---|
| Tabel `setoran` | Index `setoran`, 1 baris = 1 dokumen JSON | Baris diubah menjadi dokumen |
| `pengguna` + `alamat`, `jenis_limbah` + `kategori_limbah` | Disematkan di dokumen setoran (objek `pengguna`, field `kota`, `jenis_limbah`, `kategori`) | JOIN saat ekstraksi (denormalisasi) |
| `id_setoran` (PK) | `_id` dokumen + field `id_setoran` | Impor ulang menimpa dokumen yang sama, tidak menggandakan |
| FK `id_pengguna`, `id_jenis` | Data referensi disematkan langsung | Tidak ada JOIN/FK di Elasticsearch |
| INT / DECIMAL / DATE / ENUM | integer / float / date ISO / text + keyword | `nama_jenis` → `jenis_limbah`, `nama_kategori` → `kategori`, `tipe_pengguna` → `pengguna.tipe` |

**Tidak dimigrasikan:** `id_admin`, `id_jenis`, `foto_bukti`, `password`, `email`, `no_telepon`, serta tabel `pembelian`, `transaksi`, `log_transaksi`, `admin`, `rumah_tangga`, `umkm`, `industri`. Constraint FK dan trigger juga tidak ikut karena tidak ada padanannya di Elasticsearch.

## Hasil Pengujian Operasi

| Operasi | Perintah/API | Hasil |
|---|---|---|
| Create | `POST /setoran/_doc/999999` | `"result": "created"` (201 Created) |
| Read | `GET /setoran/_doc/999999` | `"found": true` |
| Update | `POST /setoran/_update/999999` | `"result": "updated"` |
| Delete | `DELETE /setoran/_doc/999999` | `"result": "deleted"` |
| Full-text search | `multi_match` "plastik" | 3 dokumen, diurutkan berdasarkan skor relevansi |
| Toleransi salah ketik | `multi_match` "plastk" + `fuzziness: AUTO` | 3 dokumen tetap ditemukan |
| Autocomplete | `match_phrase_prefix` "bot" | 2 dokumen "Botol PET" |
| Filter jumlah + sorting | `bool.filter` status + `range jumlah >= 10`, sort `subtotal_setor` desc | 4 dokumen, urut 195000 → 50000 |
| Filter kategori | `term kategori.keyword: Plastik` | 3 dokumen |

Bukti: [`evidence/screenshots/`](evidence/screenshots)

## Pembagian Tanggung Jawab MySQL dan Elasticsearch

| MySQL/MariaDB (sumber utama) | Elasticsearch (lapisan pencarian) |
|---|---|
| Semua operasi tulis, autentikasi, dan transaksi (ACID) | Pencarian full-text, fuzzy, dan autocomplete |
| Relasi, foreign key, trigger, constraint | Filter multi-kriteria, sorting, dan agregasi cepat |
| Data sensitif: password, email, no_telepon, foto_bukti | Salinan data setoran yang sudah didenormalisasi |
| Tabel pembelian, transaksi, log_transaksi, admin, turunan pengguna | Disinkronkan dari MySQL, bukan sumber kebenaran |

**Trade-off:** Elasticsearch tidak mendukung JOIN, foreign key, trigger, constraint, maupun transaksi ACID antar dokumen. Data menjadi duplikat karena denormalisasi, sehingga perubahan data induk harus di-index ulang. Data juga bersifat *near real-time* (ada jeda ±1 detik sebelum bisa dicari) dan membutuhkan sumber daya lebih besar.
