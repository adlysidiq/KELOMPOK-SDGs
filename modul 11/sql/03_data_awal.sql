-- =====================================================================
-- Modul 11 - 03 DATA AWAL (bukan pengujian JSON)
-- Semua data bersifat fiktif.
-- =====================================================================

USE olutra_katalog_limbah;

INSERT INTO pengguna (id_pengguna, nama, tipe_pengguna) VALUES
(1, 'Pengguna Contoh 1', 'rumah_tangga'),
(4, 'Pengguna Contoh 4', 'umkm'),
(5, 'Pengguna Contoh 5', 'rumah_tangga');

INSERT INTO jenis_sampah (id_jenis, nama_jenis, harga, stok_sampah) VALUES
(1, 'Plastik PET', 3000, 100),
(2, 'Kardus',      2000, 250),
(3, 'Kaleng',      5000, 80);

-- Setoran tanpa data JSON (detail_tambahan bernilai NULL)
INSERT INTO setoran
    (id_setoran, id_pengguna, id_jenis, jumlah, tanggal_setoran, harga_setor)
VALUES
    (101, 1, 1, 3.00, '2026-10-04 09:00:00', 6000),
    (102, 4, 2, 3.00, '2026-10-04 09:00:00', 5000),
    (103, 5, 3, 4.00, '2026-10-04 09:00:00', 6000);

SELECT * FROM setoran;
