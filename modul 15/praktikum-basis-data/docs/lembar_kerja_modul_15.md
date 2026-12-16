# Lembar Kerja Praktikum Modul 15 — Proyek Perancangan Basis Data

Mata kuliah: Praktik Basis Data (RPL24108) · Pertemuan 15

## A. Identitas Proyek Kelompok

| Komponen | Keterangan |
|----------|------------|
| Nama kelompok | TempleOS |
| Anggota kelompok (NIM & Nama) | [NIM] – Adly Naurus Zaman Assidiq<br>[NIM] – Dimas Pramodya Bagaskara<br>[NIM] – Muhammad Ridwan Hazim |
| Objek & proses bisnis organisasi | OLUTRA, jejaring limbah digital: pengguna (rumah tangga, UMKM, industri) menyetorkan limbah bernilai guna, admin memverifikasi setoran, data setoran dipakai untuk pencarian dan pelaporan |
| DBMS sumber | MySQL/MariaDB (`olutra_jejaring_limbah_digital`) |
| DBMS tujuan migrasi | Elasticsearch (jenis *search engine*), index `setoran` |
| Tautan repositori Git | [isi link repo] |

## B. Pemetaan Proses Bisnis ke Struktur Database

| No. | Proses Bisnis Utama | Tabel di MySQL (Jika Tetap) | Struktur / Koleksi di DBMS Tujuan |
|-----|---------------------|-----------------------------|-----------------------------------|
| 1 | Registrasi pengguna beserta alamatnya | `pengguna` (PK `id_pengguna`, FK `id_alamat`), `alamat` (PK `id_alamat`) | Disematkan ke dokumen setoran: objek `pengguna {id, nama, tipe}` dan field `kota` |
| 2 | Pengelolaan katalog limbah oleh admin | `kategori_limbah` (PK `id_kategori`), `jenis_limbah` (PK `id_jenis`, FK `id_kategori`) | Disematkan sebagai field `kategori` dan `jenis_limbah` (text + keyword) |
| 3 | Setoran limbah dan verifikasi oleh admin | `setoran` (PK `id_setoran`, FK `id_pengguna`, FK `id_jenis`) | Index `setoran`, satu dokumen per setoran dengan `_id` = `id_setoran`; disinkronkan inkremental lewat `es_client.py` |

## C. Bukti Unjuk Kerja CRUD pada DBMS Tujuan

Skrip lengkap: `target-db/02_crud_setoran.http` (Kibana Dev Tools) atau
`target-db/02_crud_setoran.py`. Screenshot ada di folder `evidence/`.

| Operasi | Perintah yang Dijalankan | Hasil / Kondisi Data Setelah Eksekusi |
|---------|--------------------------|---------------------------------------|
| SELECT | `GET setoran/_search` dengan `bool.filter` `term kategori.keyword = "Plastik"`, `sort tanggal_setoran desc`; plus agregasi `terms` per kategori dengan `sum subtotal_setor` | Tampil [n] setoran kategori Plastik, terurut dari yang terbaru; agregasi menampilkan jumlah setoran dan total nilai per kategori ([isi dari screenshot]) |
| INSERT | `PUT setoran/_create/uji-crud-001` dengan dokumen setoran baru (status `menunggu`, jumlah 5, subtotal 15000) | `result: created`, `_version: 1`; `GET setoran/_doc/uji-crud-001` menampilkan dokumen tersebut |
| UPDATE | `POST setoran/_update/uji-crud-001` dengan `doc: {status_setoran: "selesai", jumlah: 6, subtotal_setor: 18000}` | `result: updated`, `_version: 2`; status berubah jadi `selesai`, jumlah 6, subtotal 18000 |
| DELETE | `DELETE setoran/_doc/uji-crud-001` lalu verifikasi `GET setoran/_doc/uji-crud-001` dan `_search` dengan `ids` | `result: deleted`; GET mengembalikan `found: false`, pencarian `ids` menghasilkan 0 hits; jumlah dokumen index kembali seperti semula |

---

## Pre-Test

**1. Mengapa perancangan struktur basis data harus berangkat dari pemahaman proses bisnis organisasi?**

Karena database ada untuk menyimpan data yang dihasilkan dan dibutuhkan oleh
kegiatan organisasi. Kalau rancangannya tidak mengikuti proses bisnis, bisa ada
data penting yang tidak punya tempat, relasi yang salah, atau tabel yang tidak
pernah dipakai. Di OLUTRA misalnya, karena satu pengguna bisa menyetor berkali-kali
dan setiap setoran berisi satu jenis limbah, muncul relasi one-to-many
`pengguna → setoran` dan `jenis_limbah → setoran`.

**2. Bagaimana cara memastikan struktur data pada DBMS tujuan tetap selaras dengan kebutuhan data organisasi?**

Dengan memetakan setiap tabel dan kolom MySQL ke struktur di DBMS tujuan
(tabel pemetaan di bagian B), menentukan tipe data yang setara lewat mapping
eksplisit, lalu membandingkan hasilnya: jumlah dokumen di Elasticsearch harus
sama dengan jumlah baris hasil JOIN di MySQL, dan query kebutuhan bisnis
(filter kategori, status, agregasi per kategori) harus memberi hasil yang sama.

**3. Operasi dasar apa saja yang wajib dibuktikan saat unjuk kerja pada DBMS tujuan migrasi?**

SELECT (membaca/menyaring data), INSERT (menambah data), UPDATE (mengubah data),
dan DELETE (menghapus data), masing-masing disertai verifikasi hasilnya.

## Post-Test

**1. Jelaskan keterkaitan antara proses bisnis organisasi yang Anda pilih dengan struktur database yang dibuat!**

Proses inti OLUTRA adalah pengguna menyetorkan limbah bernilai guna, lalu admin
memverifikasinya. Pengguna dan alamatnya disimpan di `pengguna` dan `alamat`,
katalog limbah yang dikelola admin disimpan di `kategori_limbah` dan
`jenis_limbah`, dan setiap transaksi setoran dicatat di `setoran` yang
menghubungkan pengguna dengan jenis limbah lewat foreign key. Kolom
`status_setoran` mewakili tahap verifikasi, sedangkan `jumlah`, `harga_setor`,
dan `subtotal_setor` mewakili hasil penimbangan dan nilainya. Di Elasticsearch,
semua informasi itu digabung ke satu dokumen per setoran karena kebutuhan
bisnisnya adalah mencari dan memfilter setoran dengan cepat.

**2. Apa perbedaan cara menjalankan SELECT, INSERT, UPDATE, dan DELETE antara MySQL dan DBMS tujuan kelompok Anda?**

| Operasi | MySQL/MariaDB | Elasticsearch |
|---------|---------------|---------------|
| SELECT | `SELECT ... FROM ... JOIN ... WHERE` | `GET index/_search` dengan query DSL (JSON), tanpa JOIN karena data sudah digabung |
| INSERT | `INSERT INTO setoran VALUES (...)` | `PUT index/_create/<id>` atau `POST index/_doc` dengan dokumen JSON |
| UPDATE | `UPDATE setoran SET ... WHERE id_setoran = ...` | `POST index/_update/<id>` dengan `{"doc": {...}}`; tiap perubahan menaikkan `_version` |
| DELETE | `DELETE FROM setoran WHERE id_setoran = ...` | `DELETE index/_doc/<id>` |

Perbedaan lainnya: MySQL berbasis tabel dan memeriksa skema serta foreign key,
sedangkan Elasticsearch berbasis dokumen JSON lewat REST API, tidak punya
foreign key, dan perubahan baru terlihat di pencarian setelah *refresh*
(karena itu dipakai `refresh=wait_for`).

**3. Kendala apa yang muncul saat mengimplementasikan rancangan ke DBMS tujuan dan bagaimana kelompok menyelesaikannya?**

- Elasticsearch tidak mendukung JOIN. Solusinya, data dari lima tabel
  digabung dulu di query MySQL, lalu disimpan sebagai satu dokumen
  (denormalisasi).
- Script sinkronisasi awal selalu mengambil seluruh data dan mengirim ulang
  semuanya setiap kali dijalankan. Solusinya, sinkronisasi dibuat inkremental:
  mengambil `max(id_setoran)` dari Elasticsearch, lalu hanya mengambil baris
  dengan id lebih besar, memakai `op_type: create` agar data lama tidak tertimpa.
- Tipe data dari mapping otomatis kurang terkontrol (teks tidak bisa langsung
  difilter persis). Solusinya, dibuat mapping eksplisit: field teks punya
  sub-field `.keyword` untuk filter dan agregasi, sedangkan angka dan tanggal
  diberi tipe yang sesuai.
- Perubahan data lama di MySQL (misal status setoran) belum ikut tersinkron
  karena sinkronisasi hanya berdasarkan id baru. Rencana perbaikannya, menambah
  kolom `updated_at` di tabel `setoran`.
