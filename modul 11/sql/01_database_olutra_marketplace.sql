-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 17 Des 2026 pada 09.49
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
-- Database: `olutra`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `jenis_sampah`
--

CREATE TABLE `jenis_sampah` (
  `id_jenis` int(10) UNSIGNED NOT NULL,
  `nama_jenis` varchar(100) NOT NULL,
  `harga` decimal(12,2) NOT NULL,
  `stok_sampah` decimal(12,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `jenis_sampah`
--

INSERT INTO `jenis_sampah` (`id_jenis`, `nama_jenis`, `harga`, `stok_sampah`) VALUES
(1, 'Plastik PET', 3000.00, 100.00),
(2, 'Kardus', 2000.00, 250.00),
(3, 'Kaleng', 5000.00, 80.00);

-- --------------------------------------------------------

--
-- Struktur dari tabel `pengguna`
--

CREATE TABLE `pengguna` (
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `nama` varchar(100) NOT NULL,
  `email` varchar(120) NOT NULL,
  `no_telepon` varchar(20) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `status_akun` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `pengguna`
--

INSERT INTO `pengguna` (`id_pengguna`, `nama`, `email`, `no_telepon`, `password`, `status_akun`) VALUES
(1, 'Andi', 'andi@example.test', '0881912919', 'D&%#97#0#7', 'aktif'),
(4, 'Siti', 'siti@example.test', '081200000002', 'hash_dummy', 'aktif'),
(5, 'dimas', 'dimas@example.test', '081200000003', 'hash_dummy', 'aktif');

-- --------------------------------------------------------

--
-- Struktur dari tabel `setoran`
--

CREATE TABLE `setoran` (
  `id_setoran` int(10) UNSIGNED NOT NULL,
  `id_pengguna` int(10) UNSIGNED NOT NULL,
  `id_jenis` int(10) UNSIGNED NOT NULL,
  `jumlah` decimal(10,2) NOT NULL,
  `tanggal_setoran` datetime NOT NULL DEFAULT current_timestamp(),
  `status_setoran` enum('menunggu','diverifikasi','ditolak') NOT NULL DEFAULT 'menunggu',
  `foto_bukti` varchar(255) DEFAULT NULL,
  `harga_setor` decimal(12,2) NOT NULL,
  `detail_tambahan` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`detail_tambahan`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `setoran`
--

INSERT INTO `setoran` (`id_setoran`, `id_pengguna`, `id_jenis`, `jumlah`, `tanggal_setoran`, `status_setoran`, `foto_bukti`, `harga_setor`, `detail_tambahan`) VALUES
(104, 1, 3, 7.00, '2026-11-17 03:01:43', 'menunggu', NULL, 5000.00, '{\r\n        \"kondisi\": \"bersih\",\r\n        \"sudah_dipilah\": true,\r\n        \"kemasan\": \"karung\",\r\n        \"metode_setor\": \"dijemput\",\r\n     	\"merk\":\"pepsi\",\r\n        \"tipe_jumlah\":\"KG\"\r\n     }'),
(105, 4, 1, 6.50, '2026-11-12 22:44:44', 'menunggu', NULL, 3000.00, '{\"kondisi\": \"kotor\", \"kemasan\": \"karung\", \"metode_setor\": \"dijemput\", \"jam_penjemputan\": \"09:00-11:00\", \"merk_botol\": \"pepsi\"}'),
(106, 1, 2, 7.00, '2026-11-17 02:59:29', 'menunggu', NULL, 2000.00, '{\r\n        \"kondisi\": \"bersih\",\r\n        \"sudah_dipilah\": true,\r\n        \"kemasan\": \"karung\",\r\n        \"metode_setor\": \"dijemput\",\r\n        \"jam_penjemputan\": \"09:00-11:00\",\r\n        \"jenis_kardus\":\"kardus kraft\",\r\n        \"tipe_jumlah\":\"KG\"\r\n     }');

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `jenis_sampah`
--
ALTER TABLE `jenis_sampah`
  ADD PRIMARY KEY (`id_jenis`);

--
-- Indeks untuk tabel `pengguna`
--
ALTER TABLE `pengguna`
  ADD PRIMARY KEY (`id_pengguna`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indeks untuk tabel `setoran`
--
ALTER TABLE `setoran`
  ADD PRIMARY KEY (`id_setoran`),
  ADD KEY `fk_setoran_pengguna` (`id_pengguna`),
  ADD KEY `fk_setoran_jenis` (`id_jenis`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `jenis_sampah`
--
ALTER TABLE `jenis_sampah`
  MODIFY `id_jenis` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT untuk tabel `pengguna`
--
ALTER TABLE `pengguna`
  MODIFY `id_pengguna` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT untuk tabel `setoran`
--
ALTER TABLE `setoran`
  MODIFY `id_setoran` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=108;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `setoran`
--
ALTER TABLE `setoran`
  ADD CONSTRAINT `fk_setoran_jenis` FOREIGN KEY (`id_jenis`) REFERENCES `jenis_sampah` (`id_jenis`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_setoran_pengguna` FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
