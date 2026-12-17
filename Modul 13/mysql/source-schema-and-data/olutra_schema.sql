-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 16 Des 2026 pada 11.13
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `olutra_jejaring_limbah_digital`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `admin`
--

CREATE TABLE `admin` (
  `id_admin` int(10) UNSIGNED NOT NULL,
  `nama` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `alamat`
--

CREATE TABLE `alamat` (
  `id_alamat` int(10) UNSIGNED NOT NULL,
  `jalan` varchar(255) NOT NULL,
  `kota` varchar(100) NOT NULL,
  `label` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `industri`
--

CREATE TABLE `industri` (
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `tipe_pengguna` enum('rumah_tangga','umkm','industri') NOT NULL DEFAULT 'industri',
  `nama_perusahaan` varchar(150) NOT NULL,
  `nib` varchar(30) DEFAULT NULL,
  `npwp_perusahaan` varchar(30) DEFAULT NULL,
  `kontak_logistik_pabrik` varchar(50) DEFAULT NULL,
  `nama_penanggung_jawab` varchar(100) DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `jenis_limbah`
--

CREATE TABLE `jenis_limbah` (
  `id_jenis` int(10) UNSIGNED NOT NULL,
  `id_kategori` int(10) UNSIGNED NOT NULL,
  `nama_jenis` varchar(100) NOT NULL,
  `harga` decimal(12,2) NOT NULL DEFAULT 0.00 CHECK (`harga` >= 0),
  `stok_limbah` decimal(12,2) NOT NULL DEFAULT 0.00 CHECK (`stok_limbah` >= 0),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `kategori_limbah`
--

CREATE TABLE `kategori_limbah` (
  `id_kategori` int(10) UNSIGNED NOT NULL,
  `nama_kategori` varchar(100) NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `log_transaksi`
--

CREATE TABLE `log_transaksi` (
  `id_log` int(10) UNSIGNED NOT NULL,
  `id_transaksi` int(10) UNSIGNED NOT NULL,
  `aksi` enum('dibatalkan','diproses','selesai','ditunda') NOT NULL,
  `waktu` datetime NOT NULL DEFAULT current_timestamp(),
  `keterangan` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `pembelian`
--

CREATE TABLE `pembelian` (
  `id_pembelian` int(10) UNSIGNED NOT NULL,
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `id_admin` int(10) UNSIGNED DEFAULT NULL,
  `id_jenis` int(10) UNSIGNED NOT NULL,
  `tanggal_pembelian` date NOT NULL,
  `status` enum('menunggu','diproses','selesai','ditolak') NOT NULL DEFAULT 'menunggu',
  `jumlah_barang` decimal(12,2) NOT NULL CHECK (`jumlah_barang` > 0),
  `harga_beli` decimal(12,2) NOT NULL CHECK (`harga_beli` >= 0),
  `sub_total` decimal(15,2) GENERATED ALWAYS AS (`jumlah_barang` * `harga_beli`) STORED,
  `total_harga` decimal(15,2) GENERATED ALWAYS AS (`jumlah_barang` * `harga_beli`) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `pengguna`
--

CREATE TABLE `pengguna` (
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `id_alamat` int(10) UNSIGNED NOT NULL,
  `nama` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password` varchar(255) NOT NULL,
  `no_telepon` varchar(20) DEFAULT NULL,
  `status_akun` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `tipe_pengguna` enum('rumah_tangga','umkm','industri') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `rumah_tangga`
--

CREATE TABLE `rumah_tangga` (
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `tipe_pengguna` enum('rumah_tangga','umkm','industri') NOT NULL DEFAULT 'rumah_tangga',
  `rt_rw` varchar(20) DEFAULT NULL,
  `jumlah_anggota_keluarga` int(10) UNSIGNED DEFAULT NULL
) ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `setoran`
--

CREATE TABLE `setoran` (
  `id_setoran` int(10) UNSIGNED NOT NULL,
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `id_admin` int(10) UNSIGNED DEFAULT NULL,
  `id_jenis` int(10) UNSIGNED NOT NULL,
  `tanggal_setoran` date NOT NULL,
  `status_setoran` enum('menunggu','disetujui','ditolak') NOT NULL DEFAULT 'menunggu',
  `jumlah` decimal(12,2) NOT NULL CHECK (`jumlah` > 0),
  `harga_setor` decimal(12,2) NOT NULL CHECK (`harga_setor` >= 0),
  `subtotal_setor` decimal(15,2) GENERATED ALWAYS AS (`jumlah` * `harga_setor`) STORED,
  `foto_bukti` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Trigger `setoran`
--
DELIMITER $$
CREATE TRIGGER `trg_setoran_bukan_industri` BEFORE INSERT ON `setoran` FOR EACH ROW BEGIN
    DECLARE v_tipe VARCHAR(20);
    SELECT tipe_pengguna INTO v_tipe
    FROM pengguna WHERE id_pengguna = NEW.id_pengguna;

    IF v_tipe = 'industri' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pengguna industri tidak dapat melakukan setoran';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `transaksi`
--

CREATE TABLE `transaksi` (
  `id_transaksi` int(10) UNSIGNED NOT NULL,
  `id_setoran` int(10) UNSIGNED DEFAULT NULL,
  `id_pembelian` int(10) UNSIGNED DEFAULT NULL,
  `jenis_transaksi` enum('setoran','pembelian') NOT NULL,
  `total_nilai` decimal(15,2) NOT NULL DEFAULT 0.00,
  `tanggal_transaksi` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `umkm`
--

CREATE TABLE `umkm` (
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `tipe_pengguna` enum('rumah_tangga','umkm','industri') NOT NULL DEFAULT 'umkm',
  `nama_usaha` varchar(150) NOT NULL,
  `jenis_usaha` varchar(100) DEFAULT NULL,
  `nib` varchar(30) DEFAULT NULL
) ;

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `admin`
--
ALTER TABLE `admin`
  ADD PRIMARY KEY (`id_admin`),
  ADD UNIQUE KEY `uq_admin_email` (`email`);

--
-- Indeks untuk tabel `alamat`
--
ALTER TABLE `alamat`
  ADD PRIMARY KEY (`id_alamat`);

--
-- Indeks untuk tabel `industri`
--
ALTER TABLE `industri`
  ADD PRIMARY KEY (`id_pengguna`),
  ADD KEY `fk_industri_pengguna` (`id_pengguna`,`tipe_pengguna`);

--
-- Indeks untuk tabel `jenis_limbah`
--
ALTER TABLE `jenis_limbah`
  ADD PRIMARY KEY (`id_jenis`),
  ADD KEY `fk_jenis_kategori` (`id_kategori`);

--
-- Indeks untuk tabel `kategori_limbah`
--
ALTER TABLE `kategori_limbah`
  ADD PRIMARY KEY (`id_kategori`),
  ADD KEY `idx_kategori_nama` (`nama_kategori`);

--
-- Indeks untuk tabel `log_transaksi`
--
ALTER TABLE `log_transaksi`
  ADD PRIMARY KEY (`id_log`),
  ADD KEY `idx_log_transaksi` (`id_transaksi`);

--
-- Indeks untuk tabel `pembelian`
--
ALTER TABLE `pembelian`
  ADD PRIMARY KEY (`id_pembelian`),
  ADD KEY `idx_pembelian_pengguna` (`id_pengguna`),
  ADD KEY `idx_pembelian_admin` (`id_admin`),
  ADD KEY `idx_pembelian_jenis` (`id_jenis`);

--
-- Indeks untuk tabel `pengguna`
--
ALTER TABLE `pengguna`
  ADD PRIMARY KEY (`id_pengguna`),
  ADD UNIQUE KEY `uq_pengguna_email` (`email`),
  ADD UNIQUE KEY `uq_pengguna_alamat` (`id_alamat`),
  ADD UNIQUE KEY `uq_pengguna_tipe` (`id_pengguna`,`tipe_pengguna`);

--
-- Indeks untuk tabel `rumah_tangga`
--
ALTER TABLE `rumah_tangga`
  ADD PRIMARY KEY (`id_pengguna`),
  ADD KEY `fk_rt_pengguna` (`id_pengguna`,`tipe_pengguna`);

--
-- Indeks untuk tabel `setoran`
--
ALTER TABLE `setoran`
  ADD PRIMARY KEY (`id_setoran`),
  ADD KEY `idx_setoran_pengguna` (`id_pengguna`),
  ADD KEY `idx_setoran_admin` (`id_admin`),
  ADD KEY `idx_setoran_jenis` (`id_jenis`),
  ADD KEY `id_setoran` (`id_setoran`,`id_pengguna`,`jumlah`),
  ADD KEY `idx_setoran_jenis_status_tgl` (`id_jenis`,`status_setoran`,`tanggal_setoran`);

--
-- Indeks untuk tabel `transaksi`
--
ALTER TABLE `transaksi`
  ADD PRIMARY KEY (`id_transaksi`),
  ADD UNIQUE KEY `uq_transaksi_setoran` (`id_setoran`),
  ADD UNIQUE KEY `uq_transaksi_pembelian` (`id_pembelian`);

--
-- Indeks untuk tabel `umkm`
--
ALTER TABLE `umkm`
  ADD PRIMARY KEY (`id_pengguna`),
  ADD KEY `fk_umkm_pengguna` (`id_pengguna`,`tipe_pengguna`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `admin`
--
ALTER TABLE `admin`
  MODIFY `id_admin` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT untuk tabel `alamat`
--
ALTER TABLE `alamat`
  MODIFY `id_alamat` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=100502;

--
-- AUTO_INCREMENT untuk tabel `jenis_limbah`
--
ALTER TABLE `jenis_limbah`
  MODIFY `id_jenis` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT untuk tabel `kategori_limbah`
--
ALTER TABLE `kategori_limbah`
  MODIFY `id_kategori` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT untuk tabel `log_transaksi`
--
ALTER TABLE `log_transaksi`
  MODIFY `id_log` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3265;

--
-- AUTO_INCREMENT untuk tabel `pembelian`
--
ALTER TABLE `pembelian`
  MODIFY `id_pembelian` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=815;

--
-- AUTO_INCREMENT untuk tabel `pengguna`
--
ALTER TABLE `pengguna`
  MODIFY `id_pengguna` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=100502;

--
-- AUTO_INCREMENT untuk tabel `setoran`
--
ALTER TABLE `setoran`
  MODIFY `id_setoran` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=800002;

--
-- AUTO_INCREMENT untuk tabel `transaksi`
--
ALTER TABLE `transaksi`
  MODIFY `id_transaksi` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2444;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `industri`
--
ALTER TABLE `industri`
  ADD CONSTRAINT `fk_industri_pengguna` FOREIGN KEY (`id_pengguna`,`tipe_pengguna`) REFERENCES `pengguna` (`id_pengguna`, `tipe_pengguna`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `jenis_limbah`
--
ALTER TABLE `jenis_limbah`
  ADD CONSTRAINT `fk_jenis_kategori` FOREIGN KEY (`id_kategori`) REFERENCES `kategori_limbah` (`id_kategori`) ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `log_transaksi`
--
ALTER TABLE `log_transaksi`
  ADD CONSTRAINT `fk_log_transaksi` FOREIGN KEY (`id_transaksi`) REFERENCES `transaksi` (`id_transaksi`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `pembelian`
--
ALTER TABLE `pembelian`
  ADD CONSTRAINT `fk_pembelian_admin` FOREIGN KEY (`id_admin`) REFERENCES `admin` (`id_admin`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pembelian_jenis` FOREIGN KEY (`id_jenis`) REFERENCES `jenis_limbah` (`id_jenis`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pembelian_pengguna` FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `pengguna`
--
ALTER TABLE `pengguna`
  ADD CONSTRAINT `fk_pengguna_alamat` FOREIGN KEY (`id_alamat`) REFERENCES `alamat` (`id_alamat`) ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `rumah_tangga`
--
ALTER TABLE `rumah_tangga`
  ADD CONSTRAINT `fk_rt_pengguna` FOREIGN KEY (`id_pengguna`,`tipe_pengguna`) REFERENCES `pengguna` (`id_pengguna`, `tipe_pengguna`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `setoran`
--
ALTER TABLE `setoran`
  ADD CONSTRAINT `fk_setoran_admin` FOREIGN KEY (`id_admin`) REFERENCES `admin` (`id_admin`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_setoran_jenis` FOREIGN KEY (`id_jenis`) REFERENCES `jenis_limbah` (`id_jenis`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_setoran_pengguna` FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `transaksi`
--
ALTER TABLE `transaksi`
  ADD CONSTRAINT `fk_transaksi_pembelian` FOREIGN KEY (`id_pembelian`) REFERENCES `pembelian` (`id_pembelian`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_transaksi_setoran` FOREIGN KEY (`id_setoran`) REFERENCES `setoran` (`id_setoran`) ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `umkm`
--
ALTER TABLE `umkm`
  ADD CONSTRAINT `fk_umkm_pengguna` FOREIGN KEY (`id_pengguna`,`tipe_pengguna`) REFERENCES `pengguna` (`id_pengguna`, `tipe_pengguna`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
