-- =====================================================================
-- Modul 13 - EXTRACTION
-- Mengambil data setoran beserta data pendukungnya dari MySQL/MariaDB.
-- JOIN dilakukan di tahap ini karena Elasticsearch tidak mendukung JOIN
-- (denormalisasi).
-- Kolom yang sengaja TIDAK diambil: id_admin, id_jenis (FK mentah),
-- foto_bukti, password, email, no_telepon.
-- =====================================================================

USE olutra_jejaring_limbah_digital;

-- Jumlah data sumber (dibandingkan dengan GET /setoran/_count setelah migrasi)
SELECT COUNT(*) AS jumlah_data_sumber FROM setoran;

-- Query ekstraksi
SELECT
    s.id_setoran,
    s.tanggal_setoran,
    s.status_setoran,
    s.jumlah,
    s.harga_setor,
    s.subtotal_setor,
    p.id_pengguna,
    p.nama,
    p.tipe_pengguna,
    a.kota,
    j.nama_jenis,
    k.nama_kategori
FROM setoran s
JOIN pengguna p        ON p.id_pengguna = s.id_pengguna
JOIN alamat a          ON a.id_alamat   = p.id_alamat
JOIN jenis_limbah j    ON j.id_jenis    = s.id_jenis
JOIN kategori_limbah k ON k.id_kategori = j.id_kategori
ORDER BY s.id_setoran;
