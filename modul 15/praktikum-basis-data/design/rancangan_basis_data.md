# Rancangan Basis Data OLUTRA Berbasis Proses Bisnis

> Kolom yang tertulis di sini diambil dari query sinkronisasi (`es_client.py`).
> Lengkapi dengan kolom lain yang ada di database asli kalian
> (cek lewat phpMyAdmin → tab *Structure* tiap tabel).

## 1. Proses bisnis utama

```mermaid
flowchart LR
    A[Pengguna mendaftar<br/>rumah tangga / UMKM / industri] --> B[Alamat pengguna dicatat]
    B --> C[Pengguna menyetor limbah<br/>pilih jenis limbah]
    C --> D[Admin menimbang & memverifikasi<br/>status setoran berubah]
    D --> E[Data setoran disinkronkan<br/>ke Elasticsearch]
    E --> F[Pencarian, filter & laporan<br/>per kategori / jenis / status]
```

| No | Proses bisnis | Data yang dihasilkan |
|----|---------------|----------------------|
| 1 | Registrasi pengguna beserta alamatnya | `pengguna`, `alamat` |
| 2 | Pengelolaan katalog limbah oleh admin | `kategori_limbah`, `jenis_limbah` |
| 3 | Setoran limbah dan verifikasinya | `setoran` |
| 4 | Pencarian & pelaporan setoran | index `setoran` di Elasticsearch |

## 2. ERD MySQL/MariaDB (`olutra_jejaring_limbah_digital`)

```mermaid
erDiagram
    ALAMAT ||--o{ PENGGUNA : "ditempati"
    PENGGUNA ||--o{ SETORAN : "melakukan"
    KATEGORI_LIMBAH ||--o{ JENIS_LIMBAH : "mengelompokkan"
    JENIS_LIMBAH ||--o{ SETORAN : "disetorkan"

    ALAMAT {
        int id_alamat PK
        varchar kota
    }
    PENGGUNA {
        int id_pengguna PK
        varchar nama
        enum tipe_pengguna
        int id_alamat FK
    }
    KATEGORI_LIMBAH {
        int id_kategori PK
        varchar nama_kategori
    }
    JENIS_LIMBAH {
        int id_jenis PK
        varchar nama_jenis
        int id_kategori FK
    }
    SETORAN {
        int id_setoran PK
        date tanggal_setoran
        varchar status_setoran
        decimal jumlah
        decimal harga_setor
        decimal subtotal_setor
        int id_pengguna FK
        int id_jenis FK
    }
```

## 3. Struktur di DBMS tujuan (Elasticsearch)

Lima tabel relasional digabung (denormalisasi) menjadi satu dokumen per
setoran di index `setoran`. Alasannya, Elasticsearch tidak mendukung JOIN,
dan kebutuhan utamanya adalah pencarian serta filter cepat.

```json
{
  "id_setoran": 12,
  "tanggal_setoran": "2026-12-01",
  "status_setoran": "selesai",
  "jumlah": 4.5,
  "harga_setor": 3000,
  "subtotal_setor": 13500,
  "pengguna": { "id": 3, "nama": "...", "tipe": "rumah_tangga" },
  "kota": "Madiun",
  "jenis_limbah": "Botol PET",
  "kategori": "Plastik"
}
```

| Tabel MySQL | Menjadi di Elasticsearch |
|-------------|--------------------------|
| `setoran` | Satu dokumen, `_id` = `id_setoran` |
| `pengguna` | Objek bersarang `pengguna {id, nama, tipe}` |
| `alamat` | Field `kota` |
| `jenis_limbah` | Field `jenis_limbah` |
| `kategori_limbah` | Field `kategori` |

Konsekuensinya: kalau nama kategori/jenis diubah di MySQL, dokumen lama di
Elasticsearch tidak otomatis ikut berubah. MySQL tetap menjadi sumber data
utama, sedangkan Elasticsearch dipakai untuk membaca dan mencari.
