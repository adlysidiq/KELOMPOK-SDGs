-- =====================================================================
-- Modul Praktikum 14 - Script Pembuatan Indeks
-- Database: olutra_jejaring_limbah_digital
-- =====================================================================

USE olutra_jejaring_limbah_digital;

-- 1. Indeks komposit pada setoran untuk JOIN (id_jenis),
--    filter (status_setoran), dan pengurutan (tanggal_setoran).
CREATE INDEX idx_setoran_jenis_status_tgl
    ON setoran (id_jenis, status_setoran, tanggal_setoran);

-- 2. Indeks pada nama kategori untuk filter WHERE k.nama_kategori.
--    (Tabel kategori kecil, jadi dampaknya juga kecil.)
CREATE INDEX idx_kategori_nama
    ON kategori_limbah (nama_kategori);

-- Catatan: indeks id_setoran (id_setoran, id_pengguna, jumlah) mubazir
-- karena kolom depannya sama dengan PRIMARY KEY. Indeks ini tidak dihapus
-- pada praktikum ini; jika ingin dibersihkan:
-- DROP INDEX id_setoran ON setoran;

-- Verifikasi
SHOW INDEX FROM setoran;
SHOW INDEX FROM kategori_limbah;
