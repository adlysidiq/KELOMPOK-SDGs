-- --------------------------------------------------------
-- Host:                         localhost
-- Server version:               8.4.3 - MySQL Community Server - GPL
-- Server OS:                    Win64
-- HeidiSQL Version:             12.8.0.6908
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

-- Dumping structure for table marketplace_olutra.admin
CREATE TABLE IF NOT EXISTS `admin` (
  `id_admin` int unsigned NOT NULL AUTO_INCREMENT,
  `nama` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `email` varchar(150) COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`id_admin`),
  UNIQUE KEY `uq_admin_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.alamat
CREATE TABLE IF NOT EXISTS `alamat` (
  `id_alamat` int unsigned NOT NULL AUTO_INCREMENT,
  `jalan` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `kota` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `label` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  PRIMARY KEY (`id_alamat`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.industri
CREATE TABLE IF NOT EXISTS `industri` (
  `id_pengguna` int unsigned NOT NULL,
  `tipe_pengguna` enum('rumah_tangga','umkm','industri') NOT NULL DEFAULT 'industri',
  `nama_perusahaan` varchar(150) NOT NULL,
  `nib` varchar(30) DEFAULT NULL,
  `npwp_perusahaan` varchar(30) DEFAULT NULL,
  `kontak_logistik_pabrik` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id_pengguna`),
  KEY `fk_industri_pengguna` (`id_pengguna`,`tipe_pengguna`),
  CONSTRAINT `fk_industri_pengguna` FOREIGN KEY (`id_pengguna`, `tipe_pengguna`) REFERENCES `pengguna` (`id_pengguna`, `tipe_pengguna`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.jenis_sampah
CREATE TABLE IF NOT EXISTS `jenis_sampah` (
  `id_jenis` int unsigned NOT NULL AUTO_INCREMENT,
  `id_kategori` int unsigned NOT NULL,
  `nama_jenis` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `harga` decimal(12,2) NOT NULL DEFAULT '0.00',
  `stok_sampah` decimal(12,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id_jenis`),
  KEY `fk_jenis_kategori` (`id_kategori`),
  CONSTRAINT `fk_jenis_kategori` FOREIGN KEY (`id_kategori`) REFERENCES `kategori_sampah` (`id_kategori`) ON UPDATE CASCADE,
  CONSTRAINT `jenis_sampah_chk_1` CHECK ((`harga` >= 0)),
  CONSTRAINT `jenis_sampah_chk_2` CHECK ((`stok_sampah` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.kategori_sampah
CREATE TABLE IF NOT EXISTS `kategori_sampah` (
  `id_kategori` int unsigned NOT NULL AUTO_INCREMENT,
  `nama_kategori` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`id_kategori`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.log_transaksi
CREATE TABLE IF NOT EXISTS `log_transaksi` (
  `id_log` int unsigned NOT NULL AUTO_INCREMENT,
  `id_transaksi` int unsigned NOT NULL,
  `aksi` enum('dibatalkan','diproses','selesai','ditunda') COLLATE utf8mb4_general_ci NOT NULL,
  `waktu` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `keterangan` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  PRIMARY KEY (`id_log`),
  KEY `idx_log_transaksi` (`id_transaksi`),
  CONSTRAINT `fk_log_transaksi` FOREIGN KEY (`id_transaksi`) REFERENCES `transaksi` (`id_transaksi`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=65 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.pembelian
CREATE TABLE IF NOT EXISTS `pembelian` (
  `id_pembelian` int unsigned NOT NULL AUTO_INCREMENT,
  `id_pengguna` int unsigned NOT NULL,
  `id_admin` int unsigned DEFAULT NULL,
  `id_jenis` int unsigned NOT NULL,
  `tanggal_pembelian` date NOT NULL,
  `status` enum('menunggu','diproses','selesai','ditolak') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'menunggu',
  `jumlah_barang` decimal(12,2) NOT NULL,
  `harga_beli` decimal(12,2) NOT NULL,
  `sub_total` decimal(15,2) GENERATED ALWAYS AS ((`jumlah_barang` * `harga_beli`)) STORED,
  `total_harga` decimal(15,2) GENERATED ALWAYS AS ((`jumlah_barang` * `harga_beli`)) STORED,
  PRIMARY KEY (`id_pembelian`),
  KEY `idx_pembelian_pengguna` (`id_pengguna`),
  KEY `idx_pembelian_admin` (`id_admin`),
  KEY `idx_pembelian_jenis` (`id_jenis`),
  CONSTRAINT `fk_pembelian_admin` FOREIGN KEY (`id_admin`) REFERENCES `admin` (`id_admin`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_pembelian_jenis` FOREIGN KEY (`id_jenis`) REFERENCES `jenis_sampah` (`id_jenis`) ON UPDATE CASCADE,
  CONSTRAINT `fk_pembelian_pengguna` FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE,
  CONSTRAINT `pembelian_chk_1` CHECK ((`jumlah_barang` > 0)),
  CONSTRAINT `pembelian_chk_2` CHECK ((`harga_beli` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.pengguna
CREATE TABLE IF NOT EXISTS `pengguna` (
  `id_pengguna` int unsigned NOT NULL AUTO_INCREMENT,
  `id_alamat` int unsigned NOT NULL,
  `nama` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `email` varchar(150) COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `no_telepon` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `status_akun` enum('aktif','nonaktif') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'aktif',
  `tipe_pengguna` enum('rumah_tangga','umkm','industri') COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`id_pengguna`),
  UNIQUE KEY `uq_pengguna_email` (`email`),
  UNIQUE KEY `uq_pengguna_alamat` (`id_alamat`),
  UNIQUE KEY `uq_pengguna_tipe` (`id_pengguna`,`tipe_pengguna`),
  CONSTRAINT `fk_pengguna_alamat` FOREIGN KEY (`id_alamat`) REFERENCES `alamat` (`id_alamat`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.rekap_jumlah_setor
CREATE TABLE IF NOT EXISTS `rekap_jumlah_setor` (
  `id_pengguna` int unsigned NOT NULL DEFAULT '0',
  `nama` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `jumlah_setor` bigint NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.rumah_tangga
CREATE TABLE IF NOT EXISTS `rumah_tangga` (
  `id_pengguna` int unsigned NOT NULL,
  `tipe_pengguna` enum('rumah_tangga','umkm','industri') NOT NULL DEFAULT 'rumah_tangga',
  `rt_rw` varchar(20) DEFAULT NULL,
  `jumlah_rumah_tgg` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id_pengguna`),
  KEY `fk_rt_pengguna` (`id_pengguna`,`tipe_pengguna`),
  CONSTRAINT `fk_rt_pengguna` FOREIGN KEY (`id_pengguna`, `tipe_pengguna`) REFERENCES `pengguna` (`id_pengguna`, `tipe_pengguna`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.setoran
CREATE TABLE IF NOT EXISTS `setoran` (
  `id_setoran` int unsigned NOT NULL AUTO_INCREMENT,
  `id_pengguna` int unsigned NOT NULL,
  `id_admin` int unsigned DEFAULT NULL,
  `id_jenis` int unsigned NOT NULL,
  `tanggal_setoran` date NOT NULL,
  `status_setoran` enum('menunggu','disetujui','ditolak') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'menunggu',
  `jumlah` decimal(12,2) NOT NULL,
  `harga_setor` decimal(12,2) NOT NULL,
  `subtotal_setor` decimal(15,2) GENERATED ALWAYS AS ((`jumlah` * `harga_setor`)) STORED,
  `foto_bukti` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  PRIMARY KEY (`id_setoran`),
  KEY `idx_setoran_pengguna` (`id_pengguna`),
  KEY `idx_setoran_admin` (`id_admin`),
  KEY `idx_setoran_jenis` (`id_jenis`),
  CONSTRAINT `fk_setoran_admin` FOREIGN KEY (`id_admin`) REFERENCES `admin` (`id_admin`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_setoran_jenis` FOREIGN KEY (`id_jenis`) REFERENCES `jenis_sampah` (`id_jenis`) ON UPDATE CASCADE,
  CONSTRAINT `fk_setoran_pengguna` FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE,
  CONSTRAINT `setoran_chk_1` CHECK ((`jumlah` > 0)),
  CONSTRAINT `setoran_chk_2` CHECK ((`harga_setor` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.transaksi
CREATE TABLE IF NOT EXISTS `transaksi` (
  `id_transaksi` int unsigned NOT NULL AUTO_INCREMENT,
  `id_setoran` int unsigned DEFAULT NULL,
  `id_pembelian` int unsigned DEFAULT NULL,
  `jenis_transaksi` enum('setoran','pembelian') NOT NULL,
  `total_nilai` decimal(15,2) NOT NULL DEFAULT '0.00',
  `tanggal_transaksi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_transaksi`),
  UNIQUE KEY `uq_transaksi_setoran` (`id_setoran`),
  UNIQUE KEY `uq_transaksi_pembelian` (`id_pembelian`),
  CONSTRAINT `fk_transaksi_pembelian` FOREIGN KEY (`id_pembelian`) REFERENCES `pembelian` (`id_pembelian`) ON UPDATE CASCADE,
  CONSTRAINT `fk_transaksi_setoran` FOREIGN KEY (`id_setoran`) REFERENCES `setoran` (`id_setoran`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Data exporting was unselected.

-- Dumping structure for table marketplace_olutra.umkm
CREATE TABLE IF NOT EXISTS `umkm` (
  `id_pengguna` int unsigned NOT NULL,
  `tipe_pengguna` enum('rumah_tangga','umkm','industri') NOT NULL DEFAULT 'umkm',
  `nama_usaha` varchar(150) NOT NULL,
  `jenis_usaha` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id_pengguna`),
  KEY `fk_umkm_pengguna` (`id_pengguna`,`tipe_pengguna`),
  CONSTRAINT `fk_umkm_pengguna` FOREIGN KEY (`id_pengguna`, `tipe_pengguna`) REFERENCES `pengguna` (`id_pengguna`, `tipe_pengguna`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Data exporting was unselected.

-- Dumping structure for trigger marketplace_olutra.trg_setoran_bukan_industri
SET @OLDTMP_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO';
DELIMITER //
CREATE TRIGGER `trg_setoran_bukan_industri` BEFORE INSERT ON `setoran` FOR EACH ROW BEGIN
    DECLARE v_tipe VARCHAR(20);
    SELECT tipe_pengguna INTO v_tipe
    FROM pengguna WHERE id_pengguna = NEW.id_pengguna;

    IF v_tipe = 'industri' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pengguna industri tidak dapat melakukan setoran';
    END IF;
END//
DELIMITER ;
SET SQL_MODE=@OLDTMP_SQL_MODE;

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
