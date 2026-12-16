-- =====================================================================
-- Modul Praktikum 14 - Query Hasil Optimisasi (SESUDAH)
-- Jalankan dulu mysql/index/index-optimization.sql
-- Perubahan:
--   1. SELECT * diganti kolom yang benar-benar dibutuhkan
--      (kolom sensitif pengguna dan foto_bukti tidak ikut diambil).
--   2. Kondisi status_setoran dipindah ke klausa JOIN setoran.
--   3. Urutan JOIN disusun kategori -> jenis -> setoran -> pengguna -> alamat.
-- =====================================================================

USE olutra_jejaring_limbah_digital;

-- Query hasil optimisasi
SELECT
    s.id_setoran,
    s.tanggal_setoran,
    s.jumlah,
    s.harga_setor,
    s.subtotal_setor,
    p.nama AS nama_penyetor,
    a.kota,
    j.nama_jenis,
    k.nama_kategori
FROM kategori_limbah k
JOIN jenis_limbah j ON j.id_kategori = k.id_kategori
JOIN setoran s      ON s.id_jenis    = j.id_jenis
                   AND s.status_setoran = 'disetujui'
JOIN pengguna p     ON p.id_pengguna = s.id_pengguna
JOIN alamat a       ON a.id_alamat   = p.id_alamat
WHERE k.nama_kategori = 'Plastik'
ORDER BY s.tanggal_setoran DESC;

-- Rencana eksekusi query hasil optimisasi
EXPLAIN
SELECT
    s.id_setoran,
    s.tanggal_setoran,
    s.jumlah,
    s.harga_setor,
    s.subtotal_setor,
    p.nama AS nama_penyetor,
    a.kota,
    j.nama_jenis,
    k.nama_kategori
FROM kategori_limbah k
JOIN jenis_limbah j ON j.id_kategori = k.id_kategori
JOIN setoran s      ON s.id_jenis    = j.id_jenis
                   AND s.status_setoran = 'disetujui'
JOIN pengguna p     ON p.id_pengguna = s.id_pengguna
JOIN alamat a       ON a.id_alamat   = p.id_alamat
WHERE k.nama_kategori = 'Plastik'
ORDER BY s.tanggal_setoran DESC;

-- Daftar indeks tabel setoran sesudah optimisasi
SHOW INDEX FROM setoran;
