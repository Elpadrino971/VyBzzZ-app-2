-- =====================================================
-- VYBZZZ - BASE DE DONNÉES COMPLÈTE
-- Plateforme de Concerts en Streaming Nouvelle Génération
-- =====================================================

-- Base de données
CREATE DATABASE IF NOT EXISTS `vybzzz_db` 
CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `vybzzz_db`;

-- =====================================================
-- 1. TABLES UTILISATEURS ET AUTHENTIFICATION
-- =====================================================

-- Table des utilisateurs principaux
CREATE TABLE `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL UNIQUE,
  `email` varchar(255) NOT NULL UNIQUE,
  `phone` varchar(20) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `first_name` varchar(100) DEFAULT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `avatar` varchar(500) DEFAULT NULL,
  `bio` text DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `gender` enum('male','female','other') DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `timezone` varchar(50) DEFAULT 'UTC',
  `language` varchar(10) DEFAULT 'en',
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `phone_verified_at` timestamp NULL DEFAULT NULL,
  `status` enum('active','inactive','suspended','pending') DEFAULT 'pending',
  `user_type` enum('fan','artist','rr','aa','admin') DEFAULT 'fan',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_email` (`email`),
  KEY `idx_username` (`username`),
  KEY `idx_status` (`status`),
  KEY `idx_user_type` (`user_type`),
  KEY `idx_location` (`latitude`, `longitude`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des tokens d'authentification
CREATE TABLE `user_auth_tokens` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `token` varchar(255) NOT NULL UNIQUE,
  `type` enum('access','refresh','reset') DEFAULT 'access',
  `expires_at` timestamp NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_token` (`token`),
  KEY `idx_expires_at` (`expires_at`),
  CONSTRAINT `fk_user_auth_tokens_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 2. TABLES ARTISTES ET PACKS
-- =====================================================

-- Table des profils artistes
CREATE TABLE `artist_profiles` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `stage_name` varchar(100) NOT NULL,
  `artist_type` enum('solo','band','group','orchestra') DEFAULT 'solo',
  `genres` json DEFAULT NULL,
  `instruments` json DEFAULT NULL,
  `experience_years` int(11) DEFAULT 0,
  `social_media` json DEFAULT NULL,
  `official_website` varchar(500) DEFAULT NULL,
  `record_label` varchar(200) DEFAULT NULL,
  `management_company` varchar(200) DEFAULT NULL,
  `verification_status` enum('pending','verified','rejected') DEFAULT 'pending',
  `verification_documents` json DEFAULT NULL,
  `verification_notes` text DEFAULT NULL,
  `verified_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  KEY `idx_stage_name` (`stage_name`),
  KEY `idx_verification_status` (`verification_status`),
  CONSTRAINT `fk_artist_profiles_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des packs artistes
CREATE TABLE `artist_packs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `slug` varchar(100) NOT NULL UNIQUE,
  `description` text DEFAULT NULL,
  `monthly_price` decimal(10,2) NOT NULL,
  `setup_fee` decimal(10,2) DEFAULT 0.00,
  `ticket_revenue_share` decimal(5,2) NOT NULL COMMENT 'Pourcentage pour l\'artiste',
  `tip_revenue_share` decimal(5,2) NOT NULL COMMENT 'Pourcentage pour l\'artiste',
  `merch_access` boolean DEFAULT FALSE,
  `visibility_boost` boolean DEFAULT FALSE,
  `exclusive_offers` boolean DEFAULT FALSE,
  `support_level` enum('basic','standard','premium','dedicated') DEFAULT 'basic',
  `max_concerts_month` int(11) DEFAULT NULL COMMENT 'NULL = illimité',
  `features` json DEFAULT NULL,
  `is_active` boolean DEFAULT TRUE,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_slug` (`slug`),
  KEY `idx_is_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des abonnements artistes
CREATE TABLE `artist_subscriptions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `artist_id` bigint(20) unsigned NOT NULL,
  `pack_id` bigint(20) unsigned NOT NULL,
  `status` enum('active','cancelled','expired','pending') DEFAULT 'pending',
  `start_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `end_date` timestamp NULL DEFAULT NULL,
  `next_billing_date` timestamp NOT NULL,
  `auto_renew` boolean DEFAULT TRUE,
  `stripe_subscription_id` varchar(255) DEFAULT NULL,
  `stripe_customer_id` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_artist_id` (`artist_id`),
  KEY `idx_pack_id` (`pack_id`),
  KEY `idx_status` (`status`),
  KEY `idx_next_billing_date` (`next_billing_date`),
  CONSTRAINT `fk_artist_subscriptions_artist_id` FOREIGN KEY (`artist_id`) REFERENCES `artist_profiles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_artist_subscriptions_pack_id` FOREIGN KEY (`pack_id`) REFERENCES `artist_packs` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 3. TABLES RESPONSABLES RÉGIONAUX (RR)
-- =====================================================

-- Table des profils RR
CREATE TABLE `regional_responsibles` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `organization_name` varchar(200) NOT NULL,
  `organization_type` enum('company','association','individual') DEFAULT 'individual',
  `pack_type` enum('basic','premium') NOT NULL,
  `setup_fee_paid` decimal(10,2) NOT NULL,
  `monthly_fee` decimal(10,2) NOT NULL DEFAULT 19.99,
  `revenue_share` decimal(5,2) NOT NULL COMMENT '5% ou 30% selon le pack',
  `territory_description` text NOT NULL,
  `territory_coordinates` json DEFAULT NULL COMMENT 'Polygone géographique',
  `status` enum('active','inactive','pending','suspended') DEFAULT 'pending',
  `activation_date` timestamp NULL DEFAULT NULL,
  `stripe_customer_id` varchar(255) DEFAULT NULL,
  `stripe_subscription_id` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  KEY `idx_pack_type` (`pack_type`),
  KEY `idx_status` (`status`),
  KEY `idx_territory` (`territory_coordinates`),
  CONSTRAINT `fk_regional_responsibles_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 4. TABLES APPORTEURS D'AFFAIRES (AA)
-- =====================================================

-- Table des profils AA
CREATE TABLE `business_partners` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `organization_name` varchar(200) DEFAULT NULL,
  `setup_fee_paid` decimal(10,2) NOT NULL DEFAULT 2997.00,
  `monthly_fee` decimal(10,2) NOT NULL DEFAULT 19.99,
  `status` enum('active','inactive','pending','suspended') DEFAULT 'pending',
  `activation_date` timestamp NULL DEFAULT NULL,
  `stripe_customer_id` varchar(255) DEFAULT NULL,
  `stripe_subscription_id` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `fk_business_partners_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des commissions AA (système multi-niveaux)
CREATE TABLE `partner_commissions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `partner_id` bigint(20) unsigned NOT NULL,
  `level` int(11) NOT NULL COMMENT '1, 2 ou 3',
  `commission_rate` decimal(5,2) NOT NULL COMMENT '2.5%, 1.5%, 1%',
  `parent_partner_id` bigint(20) unsigned DEFAULT NULL COMMENT 'Référent du niveau supérieur',
  `is_active` boolean DEFAULT TRUE,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_partner_id` (`partner_id`),
  KEY `idx_level` (`level`),
  KEY `idx_parent_partner_id` (`parent_partner_id`),
  CONSTRAINT `fk_partner_commissions_partner_id` FOREIGN KEY (`partner_id`) REFERENCES `business_partners` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_partner_commissions_parent_partner_id` FOREIGN KEY (`parent_partner_id`) REFERENCES `business_partners` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 5. TABLES CONCERTS ET ÉVÉNEMENTS
-- =====================================================

-- Table des concerts/événements
CREATE TABLE `concerts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `artist_id` bigint(20) unsigned NOT NULL,
  `title` varchar(200) NOT NULL,
  `description` text DEFAULT NULL,
  `genre` varchar(100) DEFAULT NULL,
  `concert_type` enum('virtual','hybrid','physical_stream') DEFAULT 'virtual',
  `status` enum('draft','published','live','ended','cancelled') DEFAULT 'draft',
  `scheduled_at` timestamp NOT NULL,
  `duration_minutes` int(11) DEFAULT 120,
  `timezone` varchar(50) DEFAULT 'UTC',
  `base_price` decimal(10,2) NOT NULL COMMENT 'Prix de base du billet',
  `venue_price` decimal(10,2) DEFAULT NULL COMMENT 'Prix avec salle partenaire',
  `max_capacity` int(11) DEFAULT NULL,
  `current_bookings` int(11) DEFAULT 0,
  `streaming_url` varchar(500) DEFAULT NULL,
  `thumbnail` varchar(500) DEFAULT NULL,
  `tags` json DEFAULT NULL,
  `is_featured` boolean DEFAULT FALSE,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_artist_id` (`artist_id`),
  KEY `idx_status` (`status`),
  KEY `idx_scheduled_at` (`scheduled_at`),
  KEY `idx_is_featured` (`is_featured`),
  CONSTRAINT `fk_concerts_artist_id` FOREIGN KEY (`artist_id`) REFERENCES `artist_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des salles partenaires
CREATE TABLE `partner_venues` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(200) NOT NULL,
  `description` text DEFAULT NULL,
  `venue_type` enum('club','theater','stadium','bar','restaurant','other') DEFAULT 'other',
  `address` text NOT NULL,
  `city` varchar(100) NOT NULL,
  `country` varchar(100) NOT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `capacity` int(11) DEFAULT NULL,
  `screen_quality` enum('basic','hd','4k','ultra_hd') DEFAULT 'hd',
  `acoustics_quality` enum('basic','good','excellent','professional') DEFAULT 'good',
  `contact_person` varchar(100) DEFAULT NULL,
  `contact_email` varchar(255) DEFAULT NULL,
  `contact_phone` varchar(20) DEFAULT NULL,
  `partnership_status` enum('pending','active','inactive','rejected') DEFAULT 'pending',
  `partnership_date` timestamp NULL DEFAULT NULL,
  `rr_id` bigint(20) unsigned DEFAULT NULL COMMENT 'RR responsable de cette salle',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_venue_type` (`venue_type`),
  KEY `idx_partnership_status` (`partnership_status`),
  KEY `idx_rr_id` (`rr_id`),
  KEY `idx_location` (`latitude`, `longitude`),
  CONSTRAINT `fk_partner_venues_rr_id` FOREIGN KEY (`rr_id`) REFERENCES `regional_responsibles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des événements en salles partenaires
CREATE TABLE `venue_events` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `concert_id` bigint(20) unsigned NOT NULL,
  `venue_id` bigint(20) unsigned NOT NULL,
  `venue_price` decimal(10,2) NOT NULL COMMENT 'Prix avec salle (base_price + 10€)',
  `venue_revenue` decimal(10,2) NOT NULL COMMENT '8€ reversés à la salle',
  `max_capacity` int(11) DEFAULT NULL,
  `current_bookings` int(11) DEFAULT 0,
  `status` enum('active','sold_out','cancelled') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_concert_venue` (`concert_id`, `venue_id`),
  KEY `idx_venue_id` (`venue_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `fk_venue_events_concert_id` FOREIGN KEY (`concert_id`) REFERENCES `concerts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_venue_events_venue_id` FOREIGN KEY (`venue_id`) REFERENCES `partner_venues` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 6. TABLES BILLETTERIE ET RÉSERVATIONS
-- =====================================================

-- Table des billets
CREATE TABLE `tickets` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `ticket_number` varchar(50) NOT NULL UNIQUE,
  `concert_id` bigint(20) unsigned NOT NULL,
  `venue_event_id` bigint(20) unsigned DEFAULT NULL COMMENT 'NULL si concert virtuel pur',
  `user_id` bigint(20) unsigned NOT NULL,
  `ticket_type` enum('virtual','venue') DEFAULT 'virtual',
  `price` decimal(10,2) NOT NULL,
  `status` enum('active','used','cancelled','refunded') DEFAULT 'active',
  `purchase_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `stripe_payment_intent_id` varchar(255) DEFAULT NULL,
  `stripe_charge_id` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ticket_number` (`ticket_number`),
  KEY `idx_concert_id` (`concert_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_purchase_date` (`purchase_date`),
  CONSTRAINT `fk_tickets_concert_id` FOREIGN KEY (`concert_id`) REFERENCES `concerts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_tickets_venue_event_id` FOREIGN KEY (`venue_event_id`) REFERENCES `venue_events` (`id`),
  CONSTRAINT `fk_tickets_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 7. TABLES POURBOIRES ET MERCH
-- =====================================================

-- Table des pourboires
CREATE TABLE `tips` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `from_user_id` bigint(20) unsigned NOT NULL,
  `to_artist_id` bigint(20) unsigned NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `currency` varchar(3) DEFAULT 'EUR',
  `tip_type` enum('short','live','general') DEFAULT 'general',
  `content_id` bigint(20) unsigned DEFAULT NULL COMMENT 'ID du short ou live',
  `content_type` enum('short','live') DEFAULT NULL,
  `message` text DEFAULT NULL,
  `stripe_payment_intent_id` varchar(255) DEFAULT NULL,
  `status` enum('pending','completed','failed','refunded') DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_from_user_id` (`from_user_id`),
  KEY `idx_to_artist_id` (`to_artist_id`),
  KEY `idx_tip_type` (`tip_type`),
  KEY `idx_status` (`status`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `fk_tips_from_user_id` FOREIGN KEY (`from_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_tips_to_artist_id` FOREIGN KEY (`to_artist_id`) REFERENCES `artist_profiles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des produits merch
CREATE TABLE `merch_products` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `artist_id` bigint(20) unsigned NOT NULL,
  `name` varchar(200) NOT NULL,
  `description` text DEFAULT NULL,
  `category` enum('clothing','accessories','music','posters','other') DEFAULT 'other',
  `price` decimal(10,2) NOT NULL,
  `currency` varchar(3) DEFAULT 'EUR',
  `images` json DEFAULT NULL,
  `sizes` json DEFAULT NULL,
  `colors` json DEFAULT NULL,
  `stock_quantity` int(11) DEFAULT NULL,
  `is_active` boolean DEFAULT TRUE,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_artist_id` (`artist_id`),
  KEY `idx_category` (`category`),
  KEY `idx_is_active` (`is_active`),
  CONSTRAINT `fk_merch_products_artist_id` FOREIGN KEY (`artist_id`) REFERENCES `artist_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 8. TABLES COMMISSIONS ET REVENUS
-- =====================================================

-- Table des commissions RR
CREATE TABLE `rr_commissions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `rr_id` bigint(20) unsigned NOT NULL,
  `concert_id` bigint(20) unsigned NOT NULL,
  `ticket_count` int(11) NOT NULL DEFAULT 0,
  `total_revenue` decimal(10,2) NOT NULL DEFAULT 0.00,
  `commission_rate` decimal(5,2) NOT NULL,
  `commission_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `status` enum('pending','paid','cancelled') DEFAULT 'pending',
  `payment_date` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_rr_id` (`rr_id`),
  KEY `idx_concert_id` (`concert_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `fk_rr_commissions_rr_id` FOREIGN KEY (`rr_id`) REFERENCES `regional_responsibles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rr_commissions_concert_id` FOREIGN KEY (`concert_id`) REFERENCES `concerts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des commissions AA
CREATE TABLE `aa_commissions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `partner_id` bigint(20) unsigned NOT NULL,
  `concert_id` bigint(20) unsigned NOT NULL,
  `ticket_count` int(11) NOT NULL DEFAULT 0,
  `total_revenue` decimal(10,2) NOT NULL DEFAULT 0.00,
  `commission_rate` decimal(5,2) NOT NULL,
  `commission_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `level` int(11) NOT NULL COMMENT '1, 2 ou 3',
  `status` enum('pending','paid','cancelled') DEFAULT 'pending',
  `payment_date` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_partner_id` (`partner_id`),
  KEY `idx_concert_id` (`concert_id`),
  KEY `idx_level` (`level`),
  KEY `idx_status` (`status`),
  CONSTRAINT `fk_aa_commissions_partner_id` FOREIGN KEY (`partner_id`) REFERENCES `business_partners` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_aa_commissions_concert_id` FOREIGN KEY (`concert_id`) REFERENCES `concerts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 9. TABLES CONTENUS ET SHORTS
-- =====================================================

-- Table des shorts (contenus courts)
CREATE TABLE `shorts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `artist_id` bigint(20) unsigned NOT NULL,
  `title` varchar(200) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `video_url` varchar(500) NOT NULL,
  `thumbnail` varchar(500) DEFAULT NULL,
  `duration_seconds` int(11) DEFAULT NULL,
  `view_count` bigint(20) unsigned DEFAULT 0,
  `like_count` bigint(20) unsigned DEFAULT 0,
  `share_count` bigint(20) unsigned DEFAULT 0,
  `tip_count` bigint(20) unsigned DEFAULT 0,
  `total_tips_amount` decimal(10,2) DEFAULT 0.00,
  `status` enum('draft','published','processing','error') DEFAULT 'draft',
  `is_featured` boolean DEFAULT FALSE,
  `tags` json DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_artist_id` (`artist_id`),
  KEY `idx_status` (`status`),
  KEY `idx_is_featured` (`is_featured`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `fk_shorts_artist_id` FOREIGN KEY (`artist_id`) REFERENCES `artist_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 10. TABLES PAIEMENTS ET FINANCIER
-- =====================================================

-- Table des paiements
CREATE TABLE `payments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `currency` varchar(3) DEFAULT 'EUR',
  `payment_type` enum('subscription','ticket','tip','merch','setup_fee') NOT NULL,
  `payment_method` enum('stripe','paypal','alma') DEFAULT 'stripe',
  `status` enum('pending','processing','completed','failed','cancelled','refunded') DEFAULT 'pending',
  `stripe_payment_intent_id` varchar(255) DEFAULT NULL,
  `stripe_charge_id` varchar(255) DEFAULT NULL,
  `paypal_payment_id` varchar(255) DEFAULT NULL,
  `alma_payment_id` varchar(255) DEFAULT NULL,
  `reference_id` bigint(20) unsigned DEFAULT NULL COMMENT 'ID de l\'élément payé',
  `reference_type` varchar(50) DEFAULT NULL COMMENT 'Type de l\'élément payé',
  `metadata` json DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_payment_type` (`payment_type`),
  KEY `idx_status` (`status`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `fk_payments_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des retraits d'artistes
CREATE TABLE `artist_withdrawals` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `artist_id` bigint(20) unsigned NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `currency` varchar(3) DEFAULT 'EUR',
  `withdrawal_method` enum('bank_transfer','paypal','stripe') DEFAULT 'bank_transfer',
  `bank_details` json DEFAULT NULL,
  `paypal_email` varchar(255) DEFAULT NULL,
  `status` enum('pending','processing','completed','failed','cancelled') DEFAULT 'pending',
  `processed_at` timestamp NULL DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_artist_id` (`artist_id`),
  KEY `idx_status` (`status`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `fk_artist_withdrawals_artist_id` FOREIGN KEY (`artist_id`) REFERENCES `artist_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 11. TABLES GÉOLOCALISATION ET BASSINS
-- =====================================================

-- Table des bassins géographiques
CREATE TABLE `geographic_basins` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(200) NOT NULL,
  `description` text DEFAULT NULL,
  `country` varchar(100) NOT NULL,
  `region` varchar(100) DEFAULT NULL,
  `coordinates` json NOT NULL COMMENT 'Polygone géographique',
  `rr_id` bigint(20) unsigned DEFAULT NULL COMMENT 'RR responsable de ce bassin',
  `is_active` boolean DEFAULT TRUE,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_country` (`country`),
  KEY `idx_rr_id` (`rr_id`),
  KEY `idx_is_active` (`is_active`),
  CONSTRAINT `fk_geographic_basins_rr_id` FOREIGN KEY (`rr_id`) REFERENCES `regional_responsibles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 12. TABLES NOTIFICATIONS ET COMMUNICATIONS
-- =====================================================

-- Table des notifications
CREATE TABLE `notifications` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `title` varchar(200) NOT NULL,
  `message` text NOT NULL,
  `type` enum('info','success','warning','error','concert','payment','tip') DEFAULT 'info',
  `is_read` boolean DEFAULT FALSE,
  `read_at` timestamp NULL DEFAULT NULL,
  `data` json DEFAULT NULL COMMENT 'Données supplémentaires',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_type` (`type`),
  KEY `idx_is_read` (`is_read`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `fk_notifications_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 13. TABLES ANALYTICS ET STATISTIQUES
-- =====================================================

-- Table des statistiques utilisateurs
CREATE TABLE `user_statistics` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `total_tickets_purchased` int(11) DEFAULT 0,
  `total_tips_given` int(11) DEFAULT 0,
  `total_tips_amount` decimal(10,2) DEFAULT 0.00,
  `total_merch_purchased` int(11) DEFAULT 0,
  `total_spent` decimal(10,2) DEFAULT 0.00,
  `last_activity` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  KEY `idx_last_activity` (`last_activity`),
  CONSTRAINT `fk_user_statistics_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des statistiques artistes
CREATE TABLE `artist_statistics` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `artist_id` bigint(20) unsigned NOT NULL,
  `total_concerts` int(11) DEFAULT 0,
  `total_tickets_sold` int(11) DEFAULT 0,
  `total_revenue_tickets` decimal(10,2) DEFAULT 0.00,
  `total_tips_received` int(11) DEFAULT 0,
  `total_tips_amount` decimal(10,2) DEFAULT 0.00,
  `total_merch_sold` int(11) DEFAULT 0,
  `total_merch_revenue` decimal(10,2) DEFAULT 0.00,
  `total_shorts_created` int(11) DEFAULT 0,
  `total_shorts_views` bigint(20) unsigned DEFAULT 0,
  `total_followers` int(11) DEFAULT 0,
  `last_concert_date` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_artist_id` (`artist_id`),
  KEY `idx_last_concert_date` (`last_concert_date`),
  CONSTRAINT `fk_artist_statistics_artist_id` FOREIGN KEY (`artist_id`) REFERENCES `artist_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 14. TABLES SUPPORT ET MODÉRATION
-- =====================================================

-- Table des tickets de support
CREATE TABLE `support_tickets` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `subject` varchar(200) NOT NULL,
  `message` text NOT NULL,
  `priority` enum('low','medium','high','urgent') DEFAULT 'medium',
  `status` enum('open','in_progress','waiting_response','resolved','closed') DEFAULT 'open',
  `category` enum('technical','billing','account','concert','other') DEFAULT 'other',
  `assigned_to` bigint(20) unsigned DEFAULT NULL COMMENT 'Admin assigné',
  `resolved_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_priority` (`priority`),
  KEY `idx_assigned_to` (`assigned_to`),
  CONSTRAINT `fk_support_tickets_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_support_tickets_assigned_to` FOREIGN KEY (`assigned_to`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- 15. INSERTION DES DONNÉES DE BASE
-- =====================================================

-- Insertion des packs artistes
INSERT INTO `artist_packs` (`name`, `slug`, `description`, `monthly_price`, `setup_fee`, `ticket_revenue_share`, `tip_revenue_share`, `merch_access`, `visibility_boost`, `exclusive_offers`, `support_level`, `max_concerts_month`, `features`) VALUES
('Freemium', 'freemium', 'Pack gratuit avec accès limité', 0.00, 0.00, 40.00, 40.00, FALSE, FALSE, FALSE, 'basic', 1, '["1 concert/mois", "Profil basique", "Accès aux pourboires"]'),
('Starter', 'starter', 'Pack de démarrage pour artistes', 19.99, 0.00, 60.00, 60.00, FALSE, FALSE, FALSE, 'standard', 1, '["1 concert/mois", "60% des revenus", "Support standard"]'),
('Rising Star', 'rising-star', 'Pack pour artistes en développement', 49.99, 0.00, 60.00, 60.00, TRUE, TRUE, FALSE, 'premium', 3, '["3 concerts/mois", "Merch personnalisé", "Visibilité boostée", "Analytics avancés"]'),
('Headliner', 'headliner', 'Pack pour artistes confirmés', 99.99, 0.00, 60.00, 60.00, TRUE, TRUE, TRUE, 'premium', NULL, '["Concerts illimités", "Merch illimité", "Boutique personnalisée", "Offres exclusives", "Support prioritaire"]'),
('Legend', 'legend', 'Pack pour artistes de légende', 199.99, 0.00, 60.00, 60.00, TRUE, TRUE, TRUE, 'dedicated', NULL, '["Tout du pack Headliner", "Placement automatique", "Partnerships exclusifs", "Événements spéciaux", "Manager dédié"]');

-- =====================================================
-- 16. INDEX ET OPTIMISATIONS
-- =====================================================

-- Index composites pour les performances
CREATE INDEX `idx_concerts_artist_status_date` ON `concerts` (`artist_id`, `status`, `scheduled_at`);
CREATE INDEX `idx_tickets_concert_user_status` ON `tickets` (`concert_id`, `user_id`, `status`);
CREATE INDEX `idx_tips_artist_type_date` ON `tips` (`to_artist_id`, `tip_type`, `created_at`);
CREATE INDEX `idx_payments_user_type_status` ON `payments` (`user_id`, `payment_type`, `status`);
CREATE INDEX `idx_notifications_user_read_date` ON `notifications` (`user_id`, `is_read`, `created_at`);

-- =====================================================
-- 17. TABLE GESTION DES DOMAINES MULTIPLES
-- =====================================================

-- Table des domaines configurés
CREATE TABLE `domains` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `domain_name` varchar(255) NOT NULL UNIQUE,
  `domain_type` enum('primary','secondary','redirect') DEFAULT 'primary',
  `status` enum('active','inactive','pending','expired') DEFAULT 'active',
  `ssl_enabled` boolean DEFAULT FALSE,
  `ssl_expires_at` timestamp NULL DEFAULT NULL,
  `dns_configured` boolean DEFAULT FALSE,
  `a_record_ip` varchar(45) DEFAULT NULL,
  `cname_records` json DEFAULT NULL,
  `mx_records` json DEFAULT NULL,
  `txt_records` json DEFAULT NULL,
  `registrar` varchar(100) DEFAULT NULL,
  `expires_at` date DEFAULT NULL,
  `auto_renew` boolean DEFAULT TRUE,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_domain_name` (`domain_name`),
  KEY `idx_status` (`status`),
  KEY `idx_domain_type` (`domain_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des redirections de domaines
CREATE TABLE `domain_redirects` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `source_domain` varchar(255) NOT NULL,
  `target_domain` varchar(255) NOT NULL,
  `redirect_type` enum('301','302','canonical') DEFAULT '301',
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_source_domain` (`source_domain`),
  KEY `idx_target_domain` (`target_domain`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insertion du domaine principal vybzzz.online
INSERT INTO `domains` (`domain_name`, `domain_type`, `status`, `ssl_enabled`, `dns_configured`, `a_record_ip`, `registrar`, `notes`) VALUES
('vybzzz.online', 'primary', 'active', FALSE, FALSE, '173.212.250.204', 'Namecheap', 'Domaine principal - configuration en cours'),
('www.vybzzz.online', 'redirect', 'active', FALSE, FALSE, '173.212.250.204', 'Namecheap', 'Redirection www vers domaine principal');

-- Configuration des redirections
INSERT INTO `domain_redirects` (`source_domain`, `target_domain`, `redirect_type`, `status`) VALUES
('www.vybzzz.online', 'vybzzz.online', '301', 'active');

-- =====================================================
-- FIN DE LA STRUCTURE DE BASE DE DONNÉES VYBZZZ
-- =====================================================
