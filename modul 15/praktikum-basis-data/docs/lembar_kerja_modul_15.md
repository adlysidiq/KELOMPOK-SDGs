# Lembar Kerja Praktikum Modul 15: Proyek Perancangan Basis Data

**Mata Kuliah:** Praktik Basis Data (RPL24108) · **Pertemuan:** 15

---

## Pre-Test

**1. Mengapa perancangan struktur basis data harus berangkat dari pemahaman proses bisnis organisasi?**

Karena basis data merupakan representasi fisik dari aturan, alur serta proses bisnis nyata organisasi tersebut. Tanpa didasari pemahaman tentang proses bisnis organisasi tersebut, struktur dan skema yang dibuat bisa berisiko tidak dapat memenuhi kebutuhan organisasi dan sistem tidak berjalan semestinya.

**2. Bagaimana cara memastikan struktur data pada DBMS tujuan tetap selaras dengan kebutuhan data organisasi?**

Melakukan pemetaan model bisnis ke dalam skema Diagram ERD, menerapkan normalisasi pada tabel, serta menerapkan batasan integritas atauu constrain.

**3. Operasi dasar apa saja yang wajib dibuktikan saat unjuk kerja pada DBMS tujuan migrasi?**

Operasi READ karena DBMS tujuan digunakan untuk mengatasi permasalahan kecepatan pencarian, penfilteran dan perangkuman yang semakin berat dan lama di MySQL ketika data semakin bertambah.

---

## A. Identitas Proyek Kelompok

| Komponen | Keterangan |
|----------|------------|
| Nama kelompok | TempleOs |
| Anggota kelompok | Adly Nourus Zaman Assidiq (264311002)<br>Dimas Pramodya Bagaskara (264311012)<br>Muhammad Ridwan Nazim (264311021) |
| Objek & proses bisnis organisasi | OLUTRA (Jejaring Limbah Digital), platform yang menghubungkan rumah tangga, UMKM, dan industri untuk menyalurkan limbah yang masih bernilai guna (plastik, kertas, logam, kaca) agar bisa didaur ulang atau dipakai kembali sebagai bahan baku. |
| DBMS sumber | MySQL |
| DBMS tujuan migrasi | Elasticsearch |
| Tautan repositori Git | <https://github.com/adlysidiq/KELOMPOK-SDGs.git> |

---

## B. Pemetaan Proses Bisnis ke Struktur Database

| No. | Proses Bisnis Utama | Tabel di MySQL (Jika Tetap) | Struktur / Koleksi di DBMS Tujuan |
|-----|---------------------|-----------------------------|-----------------------------------|
| 1 | Registrasi pengguna beserta profil sesuai tipenya | `pengguna` (PK `id_pengguna`, FK `id_alamat`), `alamat` (PK `id_alamat`), subtipe `rumah_tangga`, `umkm`, `industri` (PK & FK `id_pengguna` + `tipe_pengguna` → `pengguna`) | Disematkan ke dokumen setoran sebagai objek `pengguna {id, nama, tipe}` dan field `kota`. Data profil subtipe (NIB, NPWP, RT/RW, dll.) tetap di MySQL |
| 2 | Rumah tangga & UMKM menyetorkan limbah | `setoran` (PK `id_setoran`, FK `id_pengguna`, `id_jenis`, `id_admin`) | Index `setoran`, satu dokumen per setoran, `_id` = `id_setoran`, disinkronkan inkremental dengan `es_client.py` |
| 3 | Admin memverifikasi setoran (menunggu → disetujui / ditolak) | `setoran` (kolom `status_setoran`, `id_admin`) | Field `status_setoran` diperbarui lewat `_update` |
| 4 | Pembelian limbah oleh pengguna (industri, UMKM, rumah tangga) dan diproses admin | `pembelian` (PK `id_pembelian`, FK `id_pengguna`, `id_jenis`, `id_admin`; status menunggu/diproses/selesai/ditolak) | Tetap di MySQL |
| 5 | Pencatatan transaksi keuangan dan riwayat status transaksi | `transaksi` (PK `id_transaksi`, FK `id_setoran` / `id_pembelian`, `jenis_transaksi`), `log_transaksi` (PK `id_log`, FK `id_transaksi`) | Tetap di MySQL |
| 6 | Pencarian, filter, dan rekap setoran per kategori/jenis/status | Query JOIN `setoran`, `pengguna`, `alamat`, `jenis_limbah`, `kategori_limbah` | Query `_search` dengan filter `kategori` / `status_setoran` dan agregasi `terms` + `sum` per kategori di index `setoran` |

---

## C. Bukti Unjuk Kerja CRUD pada DBMS Tujuan

| Operasi | Perintah yang Dijalankan | Kondisi Data Setelah Eksekusi |
|---------|--------------------------|-------------------------------|
| SELECT | `GET /setoran/_search` | Select all, menampilkan semua data |
| INSERT | `POST /setoran/_doc/100000000` | Data masuk ke index setoran |
| UPDATE | `POST /setoran/_doc/709836` | Terbarui |
| DELETE | `DELETE /setoran/_doc/Kw8MfqIB_NLWK5nsOir3` | Data terhapus |

Rincian perintah dan respons tiap operasi:

### 1. SELECT

**Perintah:** REST API `GET /setoran/_search`

![Screenshot SELECT](../evidence/01_select.png)

**Respons:**

```jsonc
{
  "took": 14,
  "timed_out": false,
  "_shards": {
    "total": 1,
    "successful": 1,
    "skipped": 0,
    "failed": 0
  },
  "hits": {
    "total": {
      "value": 11,
      "relation": "eq"
    },
    "max_score": 1,
    "hits": [
      {
        "_index": "setoran",
        "_id": "1000001",
        "_score": 1,
        "_source": {
          "id_setoran": 1000001,
          "tanggal_setoran": "2026-12-01",
          "status_setoran": "diverifikasi",
          "jumlah": 25,
          "harga_setor": 2000,
          "subtotal_setor": 50000,
          "pengguna": {
            "id": 100011,
            "nama": "Budi Santoso",
            "tipe": "rumah_tangga"
          },
          "kota": "Madiun",
          "jenis_limbah": "Kardus",
          "kategori": "Kertas dan Kardus"
        }
      },
      {
        "_index": "setoran",
        "_id": "1000002",
        "_score": 1,
        "_source": {
          "id_setoran": 1000002,
          "tanggal_setoran": "2026-11-30",
          "status_setoran": "diverifikasi",
          "jumlah": 5.5,
          "harga_setor": 9000,
          "subtotal_setor": 49500,
          "pengguna": {
            "id": 100012,
            "nama": "Dewi Anggraini",
            "tipe": "umkm"
          },
          "kota": "Ngawi",
          "jenis_limbah": "Kaleng Aluminium",
          "kategori": "Logam"
        }
      }
      // ... hasil lainnya tidak ditampilkan
    ]
  }
}
```

**Kondisi data:** select all, menampilkan semua data.

### 2. INSERT

**Perintah:** REST API `POST /setoran/_doc/100000000`

**Body:**

```json
{
  "id_setoran": 1000000,
  "tanggal_setoran": "2026-12-01",
  "status_setoran": "diverifikasi",
  "jumlah": 2,
  "harga_setor": 2000,
  "subtotal_setor": 4000,
  "pengguna": {
    "id": 100020,
    "nama": "Budi Nasution",
    "tipe": "rumah_tangga"
  },
  "kota": "Madiun Selatan",
  "jenis_limbah": "Kardus",
  "kategori": "Kertas dan Kardus"
}
```

![Screenshot INSERT](../evidence/02_insert.png)

**Respons:**

```json
{
  "_index": "setoran",
  "_id": "100000000",
  "_version": 1,
  "result": "created",
  "_shards": {
    "total": 2,
    "successful": 1,
    "failed": 0
  },
  "_seq_no": 16,
  "_primary_term": 5
}
```

**Kondisi data:** data masuk ke index setoran.

### 3. UPDATE

**Perintah:** REST API `POST /setoran/_doc/709836`

**Body:**

```json
{
  "doc": {
    "status_setoran": "disetujui",
    "jumlah": 6,
    "subtotal_setor": 25200
  }
}
```

![Screenshot UPDATE](../evidence/03_update.png)

**Respons:**

```json
{
  "_index": "setoran",
  "_id": "709836",
  "_version": 4,
  "result": "updated",
  "_shards": {
    "total": 2,
    "successful": 1,
    "failed": 0
  },
  "_seq_no": 302009,
  "_primary_term": 7
}
```

**Kondisi data:** terbarui.

### 4. DELETE

**Perintah:** REST API `DELETE /setoran/_doc/Kw8MfqIB_NLWK5nsOir3`

![Screenshot DELETE](../evidence/04_delete.png)

**Respons:**

```json
{
  "_index": "setoran",
  "_id": "100000000",
  "_version": 5,
  "result": "deleted",
  "_shards": {
    "total": 2,
    "successful": 1,
    "failed": 0
  },
  "_seq_no": 20,
  "_primary_term": 5
}
```

**Kondisi data:** data terhapus.

---

## Post-Test

**1. Jelaskan keterkaitan antara proses bisnis organisasi yang Anda pilih dengan struktur database yang dibuat!**

Proses inti OLUTRA adalah pengguna menyetorkan limbah bernilai guna, lalu admin memverifikasinya. Pengguna dan alamatnya disimpan di `pengguna` dan `alamat`, katalog limbah yang dikelola admin disimpan di `kategori_limbah` dan `jenis_limbah`, dan setiap transaksi setoran dicatat di `setoran` yang menghubungkan pengguna dengan jenis limbah lewat foreign key. Kolom `status_setoran` mewakili tahap verifikasi, sedangkan `jumlah`, `harga_setor`, dan `subtotal_setor` mewakili hasil penimbangan dan nilainya. Di Elasticsearch, semua informasi itu digabung ke satu dokumen per setoran karena kebutuhan bisnisnya adalah mencari dan memfilter setoran dengan cepat.

**2. Apa perbedaan cara menjalankan SELECT, INSERT, UPDATE, dan DELETE antara MySQL dan DBMS tujuan kelompok Anda?**

| Operasi | MySQL/MariaDB | Elasticsearch |
|---------|---------------|---------------|
| SELECT | `SELECT ... FROM ... JOIN ... WHERE` | `GET index/_search` dengan query DSL (JSON), tanpa JOIN karena data sudah digabung |
| INSERT | `INSERT INTO setoran VALUES (...)` | `PUT index/_create/<id>` atau `POST index/_doc` dengan dokumen JSON |
| UPDATE | `UPDATE setoran SET ... WHERE id_setoran = ...` | `POST index/_update/<id>` dengan `{"doc": {...}}`; tiap perubahan menaikkan `_version` |
| DELETE | `DELETE FROM setoran WHERE id_setoran = ...` | `DELETE index/_doc/<id>` |

**3. Kendala apa yang muncul saat mengimplementasikan rancangan ke DBMS tujuan dan bagaimana kelompok menyelesaikannya?**

**Kendala:**
Tidak ada JOIN, foreign key, trigger, constraint, dan transaksi ACID antar dokumen. Data menjadi duplikat karena denormalisasi, sehingga perubahan data induk (misalnya nama pengguna) harus di-index ulang. Data juga bersifat near real-time (ada jeda sekitar satu detik sebelum dokumen bisa dicari) dan membutuhkan sumber daya lebih besar. lah tidak adanya kemampuan dalam mengelola data relasi yang besar.

**Penyelesaian kelompok:**
Data dari beberapa tabel relasional di MySQL kami denormalisasi terlebih dahulu menjadi satu dokumen JSON utuh di index `setoran` (dengan menyematkan objek `pengguna` dan info limbah langsung di dalamnya) supaya bisa dicari tanpa perlu JOIN. Untuk identitas unik pengganti primary key, kami menyamakan `_id` dokumen dengan `id_setoran`, lalu memakai skrip Python (`es_client.py`) dengan format NDJSON untuk sinkronisasi datanya.
