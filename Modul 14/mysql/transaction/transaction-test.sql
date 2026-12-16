-- =====================================================================
-- Modul Praktikum 14 - Pengujian Transaksi (tabel InnoDB)
-- Database: olutra_jejaring_limbah_digital
-- Data uji: id_setoran 700002 dan 700006, id_jenis 15
-- =====================================================================

USE olutra_jejaring_limbah_digital;

-- ---------------------------------------------------------------------
-- Skenario 1: Transaksi berhasil (UPDATE + COMMIT)
-- Hasil yang diharapkan: perubahan status tersimpan permanen.
-- ---------------------------------------------------------------------
SELECT id_setoran, status_setoran FROM setoran WHERE id_setoran = 700002;

START TRANSACTION;
UPDATE setoran SET status_setoran = 'disetujui' WHERE id_setoran = 700002;
COMMIT;

SELECT id_setoran, status_setoran FROM setoran WHERE id_setoran = 700002;


-- ---------------------------------------------------------------------
-- Skenario 2: Transaksi dibatalkan (UPDATE + ROLLBACK)
-- Hasil yang diharapkan: data kembali ke kondisi awal.
-- Catatan: subtotal_setor adalah generated column, sehingga nilai yang
-- diisi manual diabaikan MariaDB (Warning 1906) dan dihitung ulang
-- otomatis dari jumlah x harga_setor.
-- ---------------------------------------------------------------------
SELECT id_setoran, jumlah, subtotal_setor FROM setoran WHERE id_setoran = 700002;

START TRANSACTION;
UPDATE setoran
SET jumlah = 99.00, subtotal_setor = 1415700.00
WHERE id_setoran = 700002;

-- Cek perubahan sementara (belum di-commit)
SELECT id_setoran, jumlah, subtotal_setor FROM setoran WHERE id_setoran = 700002;

ROLLBACK;

SELECT id_setoran, jumlah, subtotal_setor FROM setoran WHERE id_setoran = 700002;


-- ---------------------------------------------------------------------
-- Skenario 3: Beberapa operasi + COMMIT
-- Menyetujui setoran sekaligus menambah stok jenis limbah terkait.
-- Hasil yang diharapkan: kedua perubahan tersimpan bersamaan.
-- ---------------------------------------------------------------------
SELECT id_setoran, status_setoran FROM setoran WHERE id_setoran = 700006;
SELECT id_jenis, stok_limbah FROM jenis_limbah WHERE id_jenis = 15;

START TRANSACTION;
UPDATE setoran SET status_setoran = 'disetujui' WHERE id_setoran = 700006;
UPDATE jenis_limbah SET stok_limbah = stok_limbah + 41.40 WHERE id_jenis = 15;
COMMIT;

SELECT id_setoran, status_setoran FROM setoran WHERE id_setoran = 700006;
SELECT id_jenis, stok_limbah FROM jenis_limbah WHERE id_jenis = 15;
