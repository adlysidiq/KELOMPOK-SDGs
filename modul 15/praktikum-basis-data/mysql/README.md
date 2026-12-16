# Skrip MySQL/MariaDB

Taruh di folder ini hasil ekspor database `olutra_jejaring_limbah_digital`:

1. Buka phpMyAdmin → pilih database `olutra_jejaring_limbah_digital`.
2. Tab **Export** → metode *Custom*.
3. Centang semua tabel, format **SQL**.
4. Di bagian *Object creation options*, centang
   **Add DROP TABLE / VIEW / PROCEDURE / FUNCTION / EVENT / TRIGGER statement**
   supaya skrip bisa dijalankan ulang dengan bersih.
5. Simpan sebagai `olutra_jejaring_limbah_digital.sql` di folder ini.

Kalau ingin dipisah (lebih rapi untuk dinilai):

| File | Isi |
|------|-----|
| `01_ddl.sql` | `CREATE DATABASE`, `CREATE TABLE`, PRIMARY KEY, FOREIGN KEY (ekspor *Structure* saja) |
| `02_data_uji.sql` | `INSERT` data uji (ekspor *Data* saja) |

Cara menjalankan ulang:

```bash
mysql -u root -p < mysql/olutra_jejaring_limbah_digital.sql
```
