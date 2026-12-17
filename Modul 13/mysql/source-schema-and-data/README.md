# Sumber Data MySQL/MariaDB

- **Database:** `olutra_jejaring_limbah_digital` (MariaDB 10.4, InnoDB)
- **`olutra_schema.sql`**: struktur seluruh tabel (CREATE TABLE, trigger, indeks, foreign key) tanpa data.
- **Data lengkap** (struktur + data uji) ada di
  [`modul 15/praktikum-basis-data/mysql/olutra_jejaring_limbah_digital.sql`](../../../modul%2015/praktikum-basis-data/mysql/olutra_jejaring_limbah_digital.sql).
  File tersebut tidak disalin ke sini supaya repository tidak menyimpan file ±8 MB dua kali.

## Tabel yang dipakai untuk migrasi

| Tabel | Peran dalam migrasi |
|---|---|
| `setoran` | Data utama. Satu baris menjadi satu dokumen di index `setoran`. |
| `pengguna` | Diambil `id_pengguna`, `nama`, `tipe_pengguna` → objek `pengguna` |
| `alamat` | Diambil `kota` |
| `jenis_limbah` | Diambil `nama_jenis` → `jenis_limbah` |
| `kategori_limbah` | Diambil `nama_kategori` → `kategori` |

Tabel lain (`pembelian`, `transaksi`, `log_transaksi`, `admin`, `rumah_tangga`, `umkm`, `industri`) tetap hanya di MySQL.

## Menjalankan ulang database

```bash
mysql -u root -p < olutra_schema.sql          # struktur saja
# atau, struktur + data lengkap:
mysql -u root -p < "../../../modul 15/praktikum-basis-data/mysql/olutra_jejaring_limbah_digital.sql"
```
