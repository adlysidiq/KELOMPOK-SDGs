-- =====================================================================
-- Modul Praktikum 14 - Query Awal (SEBELUM optimisasi)
-- Proyek  : OLUTRA - Jejaring Digital Bahan Baku Sekunder dari Limbah
-- Database: olutra_jejaring_limbah_digital (MySQL/MariaDB, InnoDB)
-- Kebutuhan: menampilkan daftar setoran limbah kategori tertentu
--            (contoh: Plastik) yang berstatus 'disetujui', diurutkan
--            dari tanggal setoran terbaru, beserta nama penyetor,
--            kota, dan jenis limbah.
-- =====================================================================

USE olutra_jejaring_limbah_digital;

-- Cek jumlah data uji
SELECT COUNT(*) FROM setoran;

-- Query awal
SELECT *
FROM setoran s
JOIN pengguna p        ON s.id_pengguna = p.id_pengguna
JOIN alamat a          ON p.id_alamat   = a.id_alamat
JOIN jenis_limbah j    ON s.id_jenis    = j.id_jenis
JOIN kategori_limbah k ON j.id_kategori = k.id_kategori
WHERE k.nama_kategori = 'Plastik'
  AND s.status_setoran = 'disetujui'
ORDER BY s.tanggal_setoran DESC;

-- Rencana eksekusi query awal
EXPLAIN
SELECT *
FROM setoran s
JOIN pengguna p        ON s.id_pengguna = p.id_pengguna
JOIN alamat a          ON p.id_alamat   = a.id_alamat
JOIN jenis_limbah j    ON s.id_jenis    = j.id_jenis
JOIN kategori_limbah k ON j.id_kategori = k.id_kategori
WHERE k.nama_kategori = 'Plastik'
  AND s.status_setoran = 'disetujui'
ORDER BY s.tanggal_setoran DESC;

-- Daftar indeks tabel setoran sebelum optimisasi
SHOW INDEX FROM setoran;
