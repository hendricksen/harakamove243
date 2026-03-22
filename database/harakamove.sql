-- Haraka Move - Initial MySQL schema (MVP)
-- Charset: utf8mb4
-- Engine: InnoDB
-- Note: import this file into an empty database.

SET NAMES utf8mb4;
SET time_zone = '+00:00';
SET foreign_key_checks = 0;

CREATE TABLE IF NOT EXISTS `users` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `email` VARCHAR(180) NOT NULL,
  `password_hash` VARCHAR(255) NULL,
  `roles_json` JSON NOT NULL,
  `created_at` DATETIME NOT NULL,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `trucks` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(120) NOT NULL,
  `plate_number` VARCHAR(40) NULL,
  `capacity_m3` DOUBLE NOT NULL DEFAULT 0,
  `price_per_hour` DOUBLE NOT NULL DEFAULT 0,
  `lat` DOUBLE NOT NULL DEFAULT 0,
  `lng` DOUBLE NOT NULL DEFAULT 0,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` DATETIME NOT NULL,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  KEY `idx_trucks_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `reservations` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `public_id` CHAR(36) NOT NULL,
  `user_id` BIGINT UNSIGNED NULL,
  `created_by` VARCHAR(180) NULL,
  `truck_id` BIGINT UNSIGNED NOT NULL,
  `truck_name` VARCHAR(120) NOT NULL,
  `type` VARCHAR(30) NOT NULL DEFAULT 'reservation',
  `status` VARCHAR(30) NOT NULL DEFAULT 'Proposée',
  `pickup` VARCHAR(255) NOT NULL,
  `dropoff` VARCHAR(255) NOT NULL,
  `pickup_lat` DOUBLE NULL,
  `pickup_lng` DOUBLE NULL,
  `start_at` DATETIME NOT NULL,
  `duration_hours` INT NOT NULL DEFAULT 1,
  `price_per_hour` DOUBLE NOT NULL DEFAULT 0,
  `price_total` DOUBLE NOT NULL DEFAULT 0,
  `created_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_reservations_public_id` (`public_id`),
  KEY `idx_reservations_user_id` (`user_id`),
  KEY `idx_reservations_truck_id` (`truck_id`),
  KEY `idx_reservations_status` (`status`),
  CONSTRAINT `fk_reservations_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_reservations_truck` FOREIGN KEY (`truck_id`) REFERENCES `trucks` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `reservation_inventory_items` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reservation_id` BIGINT UNSIGNED NOT NULL,
  `name` VARCHAR(160) NOT NULL,
  `quantity` INT NOT NULL DEFAULT 1,
  `description` VARCHAR(255) NULL,
  `photo_paths_json` JSON NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_res_inv_reservation_id` (`reservation_id`),
  CONSTRAINT `fk_res_inv_reservation` FOREIGN KEY (`reservation_id`) REFERENCES `reservations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `notifications` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NULL,
  `created_by` VARCHAR(180) NULL,
  `title` VARCHAR(160) NOT NULL,
  `body` VARCHAR(500) NOT NULL,
  `type` VARCHAR(50) NULL,
  `is_read` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_notifications_user_id` (`user_id`),
  KEY `idx_notifications_is_read` (`is_read`),
  CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `cartons` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` BIGINT UNSIGNED NULL,
  `code` VARCHAR(60) NOT NULL,
  `label` VARCHAR(120) NOT NULL,
  `created_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_cartons_code` (`code`),
  KEY `idx_cartons_user_id` (`user_id`),
  CONSTRAINT `fk_cartons_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `inventory_items` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `carton_id` BIGINT UNSIGNED NOT NULL,
  `name` VARCHAR(160) NOT NULL,
  `quantity` INT NOT NULL DEFAULT 1,
  `location` VARCHAR(120) NULL,
  `created_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inventory_items_carton_id` (`carton_id`),
  CONSTRAINT `fk_inventory_items_carton` FOREIGN KEY (`carton_id`) REFERENCES `cartons` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `carton_photos` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `carton_id` BIGINT UNSIGNED NOT NULL,
  `path` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_carton_photos_carton_id` (`carton_id`),
  CONSTRAINT `fk_carton_photos_carton` FOREIGN KEY (`carton_id`) REFERENCES `cartons` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET foreign_key_checks = 1;
