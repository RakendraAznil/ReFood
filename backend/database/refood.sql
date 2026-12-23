-- MySQL dump 10.13  Distrib 8.4.3, for Win64 (x86_64)
--
-- Host: localhost    Database: refood
-- ------------------------------------------------------
-- Server version	8.4.3

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `cache`
--

DROP TABLE IF EXISTS `cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache`
--

LOCK TABLES `cache` WRITE;
/*!40000 ALTER TABLE `cache` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache_locks`
--

DROP TABLE IF EXISTS `cache_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache_locks`
--

LOCK TABLES `cache_locks` WRITE;
/*!40000 ALTER TABLE `cache_locks` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache_locks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `failed_jobs`
--

DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `failed_jobs`
--

LOCK TABLES `failed_jobs` WRITE;
/*!40000 ALTER TABLE `failed_jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `failed_jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `foods`
--

DROP TABLE IF EXISTS `foods`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `foods` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tenant_id` bigint unsigned NOT NULL,
  `nama` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `deskripsi` text COLLATE utf8mb4_unicode_ci,
  `kategori` enum('Makanan','Minuman','Roti/Kue') COLLATE utf8mb4_unicode_ci NOT NULL,
  `image_url` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `harga` int unsigned NOT NULL,
  `harga_diskon` int unsigned NOT NULL,
  `stok` int unsigned NOT NULL DEFAULT '0',
  `pickup_deadline` datetime NOT NULL,
  `status` enum('tersedia','habis','nonaktif') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'tersedia',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `foods_tenant_id_foreign` (`tenant_id`),
  CONSTRAINT `foods_tenant_id_foreign` FOREIGN KEY (`tenant_id`) REFERENCES `tenant_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `foods`
--

LOCK TABLES `foods` WRITE;
/*!40000 ALTER TABLE `foods` DISABLE KEYS */;
INSERT INTO `foods` VALUES (1,1,'Risol Mayo Ayam','Risol isi ayam suwir, telur, dan mayo segar.','Roti/Kue',NULL,2000,1000,5,'2026-12-23 21:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL),(2,1,'Nasi Goreng Kampung','Nasi goreng bumbu kampung dengan telur dadar dan kerupuk.','Makanan',NULL,15000,9500,8,'2026-12-23 22:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL),(3,1,'Es Teh Manis Jumbo','Teh melati manis segar ukuran jumbo.','Minuman',NULL,5000,3500,10,'2026-12-23 23:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL),(4,2,'Nasi Ayam Serundeng','Nasi hangat dengan ayam goreng serundeng dan sambal terasi.','Makanan',NULL,12000,8000,12,'2026-12-23 22:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL),(5,2,'Soto Ayam Lamongan','Soto ayam kuah kuning lengkap dengan koya dan bihun.','Makanan',NULL,15000,9000,6,'2026-12-23 21:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL),(6,3,'Kopi Susu Gula Aren','Espresso arabika dengan susu segar dan gula aren organik.','Minuman',NULL,13000,10000,8,'2026-12-23 23:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL),(7,3,'Croissant Butter','Croissant renyah panggang pagi ini, masih sangat layak konsumsi.','Roti/Kue',NULL,16000,8000,4,'2026-12-23 21:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL),(8,3,'Matcha Latte Dingin','Minuman matcha Jepang dengan susu full cream.','Minuman',NULL,15000,10500,7,'2026-12-23 22:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL),(9,4,'Gado-Gado Spesial','Sayuran segar dengan lontong, telur rebus, dan saus kacang.','Makanan',NULL,14000,8000,9,'2026-12-23 22:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL),(10,4,'Donat Kentang Isi 3','Paket 3 donat kentang empuk topping gula halus dan meses.','Roti/Kue',NULL,12000,6000,5,'2026-12-23 21:00:00','tersedia','2026-12-23 13:36:30','2026-12-23 13:36:30',NULL);
/*!40000 ALTER TABLE `foods` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `job_batches`
--

DROP TABLE IF EXISTS `job_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `job_batches`
--

LOCK TABLES `job_batches` WRITE;
/*!40000 ALTER TABLE `job_batches` DISABLE KEYS */;
/*!40000 ALTER TABLE `job_batches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` smallint unsigned NOT NULL,
  `reserved_at` int unsigned DEFAULT NULL,
  `available_at` int unsigned NOT NULL,
  `created_at` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobs`
--

LOCK TABLES `jobs` WRITE;
/*!40000 ALTER TABLE `jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES (1,'0001_01_01_000000_create_users_table',1),(2,'0001_01_01_000001_create_cache_table',1),(3,'0001_01_01_000002_create_jobs_table',1),(4,'2026_12_23_133208_create_personal_access_tokens_table',1),(5,'2026_12_23_140000_create_tenant_profiles_table',1),(6,'2026_12_23_140100_create_foods_table',1),(7,'2026_12_23_140200_create_orders_table',1),(8,'2026_12_23_140300_create_order_items_table',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint unsigned NOT NULL,
  `food_id` bigint unsigned NOT NULL,
  `jumlah` int unsigned NOT NULL,
  `harga_satuan` int unsigned NOT NULL,
  `subtotal` int unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `order_items_order_id_foreign` (`order_id`),
  KEY `order_items_food_id_foreign` (`food_id`),
  CONSTRAINT `order_items_food_id_foreign` FOREIGN KEY (`food_id`) REFERENCES `foods` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `order_items_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES (1,1,1,2,1000,2000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(2,1,2,1,9500,9500,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(3,2,4,2,8000,16000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(4,2,5,1,9000,9000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(5,3,6,2,10000,20000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(6,3,7,1,8000,8000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(7,4,1,2,1000,2000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(8,4,2,1,9500,9500,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(9,5,9,2,8000,16000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(10,5,10,1,6000,6000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(11,6,1,2,1000,2000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(12,6,2,1,9500,9500,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(13,7,4,2,8000,16000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(14,7,5,1,9000,9000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(15,8,6,2,10000,20000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(16,8,7,1,8000,8000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(17,9,9,2,8000,16000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(18,9,10,1,6000,6000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(19,10,1,2,1000,2000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(20,10,2,1,9500,9500,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(21,11,4,2,8000,16000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(22,11,5,1,9000,9000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(23,12,6,2,10000,20000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(24,12,7,1,8000,8000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(25,13,9,2,8000,16000,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(26,13,10,1,6000,6000,'2026-12-23 13:36:31','2026-12-23 13:36:31');
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `consumer_id` bigint unsigned NOT NULL,
  `tenant_id` bigint unsigned NOT NULL,
  `ticket_code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_harga` int unsigned NOT NULL,
  `payment_status` enum('belum_bayar','lunas') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'lunas',
  `status_pesanan` enum('Menunggu','Diproses','Selesai','Dibatalkan') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Menunggu',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `orders_ticket_code_unique` (`ticket_code`),
  KEY `orders_consumer_id_foreign` (`consumer_id`),
  KEY `orders_tenant_id_foreign` (`tenant_id`),
  CONSTRAINT `orders_consumer_id_foreign` FOREIGN KEY (`consumer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `orders_tenant_id_foreign` FOREIGN KEY (`tenant_id`) REFERENCES `tenant_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,2,1,'RF-1001',11500,'lunas','Menunggu','2026-12-23 13:36:31','2026-12-23 13:36:31'),(2,3,2,'RF-1002',25000,'lunas','Menunggu','2026-12-23 13:36:31','2026-12-23 13:36:31'),(3,4,3,'RF-1003',28000,'lunas','Diproses','2026-12-23 13:36:31','2026-12-23 13:36:31'),(4,5,1,'RF-1004',11500,'lunas','Diproses','2026-12-23 13:36:31','2026-12-23 13:36:31'),(5,2,4,'RF-1005',22000,'lunas','Diproses','2026-12-23 13:36:31','2026-12-23 13:36:31'),(6,3,1,'RF-1006',11500,'lunas','Selesai','2026-12-23 13:36:31','2026-12-23 13:36:31'),(7,4,2,'RF-1007',25000,'lunas','Selesai','2026-12-23 13:36:31','2026-12-23 13:36:31'),(8,5,3,'RF-1008',28000,'lunas','Selesai','2026-12-23 13:36:31','2026-12-23 13:36:31'),(9,2,4,'RF-1009',22000,'lunas','Selesai','2026-12-23 13:36:31','2026-12-23 13:36:31'),(10,4,1,'RF-1010',11500,'lunas','Selesai','2026-12-23 13:36:31','2026-12-23 13:36:31'),(11,5,2,'RF-1011',25000,'lunas','Selesai','2026-12-23 13:36:31','2026-12-23 13:36:31'),(12,2,3,'RF-1012',28000,'lunas','Selesai','2026-12-23 13:36:31','2026-12-23 13:36:31'),(13,3,4,'RF-1013',22000,'belum_bayar','Dibatalkan','2026-12-23 13:36:31','2026-12-23 13:36:31');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personal_access_tokens`
--

DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint unsigned NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personal_access_tokens`
--

LOCK TABLES `personal_access_tokens` WRITE;
/*!40000 ALTER TABLE `personal_access_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `personal_access_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions`
--

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tenant_profiles`
--

DROP TABLE IF EXISTS `tenant_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tenant_profiles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `nama_gerai` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `lokasi_tenant` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `approval_status` enum('pending','approved','rejected') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `approved_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tenant_profiles_user_id_unique` (`user_id`),
  CONSTRAINT `tenant_profiles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tenant_profiles`
--

LOCK TABLES `tenant_profiles` WRITE;
/*!40000 ALTER TABLE `tenant_profiles` DISABLE KEYS */;
INSERT INTO `tenant_profiles` VALUES (1,6,'Warung Lestari','Kantin TULT Lt. 1','approved','2026-12-17 13:36:30','2026-12-23 13:36:30','2026-12-23 13:36:30'),(2,7,'Kantin Asrama Putra','Gedung Asrama Putra','approved','2026-12-19 13:36:30','2026-12-23 13:36:30','2026-12-23 13:36:30'),(3,8,'Kedai Kopi Kampus','Selasar Gedung F','approved','2026-12-19 13:36:30','2026-12-23 13:36:30','2026-12-23 13:36:30'),(4,9,'Kantin Bu Sri','Kantin Teknik Lt. 2','approved','2026-12-14 13:36:30','2026-12-23 13:36:30','2026-12-23 13:36:30'),(5,10,'Bakso Mas Jaya','Kantin FIT Belakang','pending',NULL,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(6,11,'Roti Bakar Mahasiswa','Area Parkir Gedung G','pending',NULL,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(7,12,'Stan Cemilan Kilat','Kios Luar Gerbang Selatan','rejected',NULL,'2026-12-23 13:36:31','2026-12-23 13:36:31');
/*!40000 ALTER TABLE `tenant_profiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `nama` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `no_hp` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` enum('konsumen','tenant','admin') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'konsumen',
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'Admin Teknis ReFood','admin@refood.ac.id',NULL,'$2y$12$.odc7eQn2dGC7DtnUgRq2e2A1QivgSXbvDgw6kCWB9fcGZW3BxIgK','081200000001','admin',NULL,'2026-12-23 13:36:29','2026-12-23 13:36:29'),(2,'Andi Wijaya','andi.wijaya@student.ac.id',NULL,'$2y$12$OI0bFr3G6Z3MZRmu9x4YeONSrbtUwywgPxZhb7pRwS2tzTbJepjVq','081311112201','konsumen',NULL,'2026-12-23 13:36:29','2026-12-23 13:36:29'),(3,'Siti Rahma','siti.rahma@student.ac.id',NULL,'$2y$12$0dWlpI9EymAClfKHEVJmCeIuBAW0VRkZqKl.eR7Bezkq.xyr9Zfaa','081311112202','konsumen',NULL,'2026-12-23 13:36:29','2026-12-23 13:36:29'),(4,'Budi Santoso','budi.s@student.ac.id',NULL,'$2y$12$EdeuPxZck5BMKpa/.MlOfeRft/5otA7/CjoW804kkSNlLXjTfwbEe','081311112203','konsumen',NULL,'2026-12-23 13:36:29','2026-12-23 13:36:29'),(5,'Nadia Putri','nadia.putri@student.ac.id',NULL,'$2y$12$sisMn1QIXzbPEnZQcQSz.Oi3MDw6P54fx0MS6yL985qBrI62XXijq','081311112204','konsumen',NULL,'2026-12-23 13:36:30','2026-12-23 13:36:30'),(6,'Ibu Lestari','kantin.tult@refood.ac.id',NULL,'$2y$12$6AR8/fXBo20Ac91H9m62sexAKwzpZHKsmKhceBifI6wc0txZgS/AK','081234567801','tenant',NULL,'2026-12-23 13:36:30','2026-12-23 13:36:30'),(7,'Pak Hendra','asramaputra@refood.ac.id',NULL,'$2y$12$Cy3MxonF5cwHY.lUXFscM.DKK6Bd1G3RrreWqDuckhIRBuagsRa.O','081234567802','tenant',NULL,'2026-12-23 13:36:30','2026-12-23 13:36:30'),(8,'Raka Pratama','kedaikopi@refood.ac.id',NULL,'$2y$12$FEc4HWqvQrutrt7vW23C/umseTJu0tghKux9oJYwXsquhoABzDW52','081234567803','tenant',NULL,'2026-12-23 13:36:30','2026-12-23 13:36:30'),(9,'Ibu Sri Wahyuni','busri.kantin@refood.ac.id',NULL,'$2y$12$HtgpI8tr3m9Jln/ij2yBYeXRpHXSAAwpFoEman52m0Ma3samHghcy','081234567804','tenant',NULL,'2026-12-23 13:36:30','2026-12-23 13:36:30'),(10,'Mas Jaya','baksomasjaya@refood.ac.id',NULL,'$2y$12$p6QXC7NtcXutaUiB1kv4j.BAbT4xHmJ0kFv.QV5N1gECKi0hLE7Qa','081234567805','tenant',NULL,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(11,'Dinda Kartika','rotibakar@refood.ac.id',NULL,'$2y$12$xjVXiUu0YiQkjFCIkok5l.zOcHeLW8B1wNzCd/Lytp2rywedZrCfu','081234567806','tenant',NULL,'2026-12-23 13:36:31','2026-12-23 13:36:31'),(12,'Doni Saputra','cemilankilat@refood.ac.id',NULL,'$2y$12$/fT9mrF4vPtgoQ/68RH7TO63WRjeSRgfcztB2ACb.iIvQc.DcWhw.','081234567807','tenant',NULL,'2026-12-23 13:36:31','2026-12-23 13:36:31');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'refood'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-23 20:39:23
