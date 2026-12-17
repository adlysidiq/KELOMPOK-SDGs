-- =====================================================================
-- Modul 11 - 02 TABEL
-- Versi sederhana dari tabel proyek OLUTRA, khusus untuk praktik JSON.
-- Kolom detail_tambahan (JSON) menyimpan atribut limbah yang berbeda
-- tiap setoran (kondisi, kemasan, merk, jam_penjemputan, dll.).
-- =====================================================================

USE olutra_katalog_limbah;

CREATE TABLE pengguna (
    id_pengguna   INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nama          VARCHAR(100) NOT NULL,
    tipe_pengguna ENUM('rumah_tangga','umkm','industri') NOT NULL,
    PRIMARY KEY (id_pengguna)
) ENGINE=InnoDB;

CREATE TABLE jenis_sampah (
    id_jenis    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nama_jenis  VARCHAR(100) NOT NULL,
    harga       DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (harga >= 0),
    stok_sampah DECIMAL(12,2) NOT NULL DEFAULT 0.00 CHECK (stok_sampah >= 0),
    PRIMARY KEY (id_jenis)
) ENGINE=InnoDB;

CREATE TABLE setoran (
    id_setoran      INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_pengguna     INT UNSIGNED NOT NULL,
    id_jenis        INT UNSIGNED NOT NULL,
    jumlah          DECIMAL(12,2) NOT NULL CHECK (jumlah > 0),
    tanggal_setoran DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_setoran  ENUM('menunggu','disetujui','ditolak') NOT NULL DEFAULT 'menunggu',
    foto_bukti      VARCHAR(255) DEFAULT NULL,
    harga_setor     DECIMAL(12,2) NOT NULL CHECK (harga_setor >= 0),
    -- Di MariaDB, JSON adalah alias LONGTEXT + CHECK (JSON_VALID(...)),
    -- jadi teks yang bukan JSON valid otomatis ditolak.
    detail_tambahan JSON DEFAULT NULL,
    PRIMARY KEY (id_setoran),
    CONSTRAINT fk_setoran_pengguna FOREIGN KEY (id_pengguna)
        REFERENCES pengguna (id_pengguna) ON UPDATE CASCADE,
    CONSTRAINT fk_setoran_jenis FOREIGN KEY (id_jenis)
        REFERENCES jenis_sampah (id_jenis) ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Verifikasi struktur
DESCRIBE setoran;
