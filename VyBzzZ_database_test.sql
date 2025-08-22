-- =====================================================
-- VYBZZZ - SCRIPT DE TEST ET DONNÉES D'EXEMPLE
-- =====================================================

USE `vybzzz_db`;

-- =====================================================
-- 1. INSERTION UTILISATEURS DE TEST
-- =====================================================

-- Utilisateur fan
INSERT INTO `users` (`username`, `email`, `password`, `first_name`, `last_name`, `country`, `city`, `user_type`, `status`) VALUES
('fan_john', 'john.fan@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John', 'Fan', 'France', 'Paris', 'fan', 'active');

-- Utilisateur artiste
INSERT INTO `users` (`username`, `email`, `password`, `first_name`, `last_name`, `country`, `city`, `user_type`, `status`) VALUES
('artist_maria', 'maria.artist@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Maria', 'Artist', 'Jamaica', 'Kingston', 'artist', 'active');

-- Utilisateur RR (Responsable Régional)
INSERT INTO `users` (`username`, `email`, `password`, `first_name`, `last_name`, `country`, `city`, `user_type`, `status`) VALUES
('rr_caribbean', 'rr.caribbean@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Carlos', 'Caribbean', 'Jamaica', 'Kingston', 'rr', 'active');

-- Utilisateur AA (Apporteur d'Affaires)
INSERT INTO `users` (`username`, `email`, `password`, `first_name`, `last_name`, `country`, `city`, `user_type`, `status`) VALUES
('aa_music', 'aa.music@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Sarah', 'Music', 'France', 'Paris', 'aa', 'active');

-- =====================================================
-- 2. INSERTION PROFILS ARTISTES
-- =====================================================

INSERT INTO `artist_profiles` (`user_id`, `stage_name`, `artist_type`, `genres`, `verification_status`, `verified_at`) VALUES
(2, 'Maria Reggae', 'solo', '["reggae", "dancehall", "soca"]', 'verified', NOW());

-- =====================================================
-- 3. INSERTION PROFILS RR
-- =====================================================

INSERT INTO `regional_responsibles` (`user_id`, `organization_name`, `organization_type`, `pack_type`, `setup_fee_paid`, `monthly_fee`, `revenue_share`, `territory_description`, `territory_coordinates`, `status`, `activation_date`) VALUES
(3, 'Caribbean Music Hub', 'company', 'premium', 9997.00, 19.99, 30.00, 'Bassin caribéen - Jamaïque, Trinité-et-Tobago, Barbade', '{"type": "Polygon", "coordinates": [[[-78.0, 18.0], [-78.0, 14.0], [-74.0, 14.0], [-74.0, 18.0], [-78.0, 18.0]]]}', 'active', NOW());

-- =====================================================
-- 4. INSERTION PROFILS AA
-- =====================================================

INSERT INTO `business_partners` (`user_id`, `organization_name`, `setup_fee_paid`, `monthly_fee`, `status`, `activation_date`) VALUES
(4, 'Music Promotions France', 2997.00, 19.99, 'active', NOW());

-- =====================================================
-- 5. INSERTION COMMISSIONS AA
-- =====================================================

INSERT INTO `partner_commissions` (`partner_id`, `level`, `commission_rate`, `is_active`) VALUES
(1, 1, 2.50, TRUE);

-- =====================================================
-- 6. INSERTION BASSIN GÉOGRAPHIQUE
-- =====================================================

INSERT INTO `geographic_basins` (`name`, `description`, `country`, `region`, `coordinates`, `rr_id`, `is_active`) VALUES
('Bassin Caribéen', 'Zone géographique couvrant les îles des Caraïbes', 'Jamaica', 'Caribbean', '{"type": "Polygon", "coordinates": [[[-78.0, 18.0], [-78.0, 14.0], [-74.0, 14.0], [-74.0, 18.0], [-78.0, 18.0]]]}', 1, TRUE);

-- =====================================================
-- 7. INSERTION SALLE PARTENAIRE
-- =====================================================

INSERT INTO `partner_venues` (`name`, `description`, `venue_type`, `address`, `city`, `country`, `capacity`, `screen_quality`, `acoustics_quality`, `partnership_status`, `partnership_date`, `rr_id`) VALUES
('Kingston Music Hall', 'Salle de concert moderne au cœur de Kingston', 'club', '123 Music Street, Kingston', 'Kingston', 'Jamaica', 500, '4k', 'excellent', 'active', NOW(), 1);

-- =====================================================
-- 8. INSERTION CONCERT
-- =====================================================

INSERT INTO `concerts` (`artist_id`, `title`, `description`, `genre`, `concert_type`, `status`, `scheduled_at`, `duration_minutes`, `base_price`, `max_capacity`, `is_featured`) VALUES
(1, 'Reggae Night Live', 'Concert de reggae en direct depuis Kingston', 'reggae', 'physical_stream', 'published', DATE_ADD(NOW(), INTERVAL 7 DAY), 120, 19.99, 1000, TRUE);

-- =====================================================
-- 9. INSERTION ÉVÉNEMENT EN SALLE
-- =====================================================

INSERT INTO `venue_events` (`concert_id`, `venue_id`, `venue_price`, `venue_revenue`, `max_capacity`, `status`) VALUES
(1, 1, 29.99, 8.00, 500, 'active');

-- =====================================================
-- 10. INSERTION BILLET
-- =====================================================

INSERT INTO `tickets` (`ticket_number`, `concert_id`, `venue_event_id`, `user_id`, `ticket_type`, `price`, `status`) VALUES
('TKT-2024-001', 1, 1, 1, 'venue', 29.99, 'active');

-- =====================================================
-- 11. INSERTION SHORT
-- =====================================================

INSERT INTO `shorts` (`artist_id`, `title`, `description`, `video_url`, `thumbnail`, `duration_seconds`, `status`) VALUES
(1, 'Reggae Vibes', 'Teaser du concert de samedi', 'https://example.com/videos/reggae-vibes.mp4', 'https://example.com/thumbnails/reggae-vibes.jpg', 30, 'published');

-- =====================================================
-- 12. INSERTION POURBOIRE
-- =====================================================

INSERT INTO `tips` (`from_user_id`, `to_artist_id`, `amount`, `tip_type`, `content_id`, `content_type`, `status`) VALUES
(1, 1, 5.00, 'short', 1, 'short', 'completed');

-- =====================================================
-- 13. INSERTION COMMISSION RR
-- =====================================================

INSERT INTO `rr_commissions` (`rr_id`, `concert_id`, `ticket_count`, `total_revenue`, `commission_rate`, `commission_amount`, `status`) VALUES
(1, 1, 1, 29.99, 30.00, 8.997, 'pending');

-- =====================================================
-- 14. INSERTION COMMISSION AA
-- =====================================================

INSERT INTO `aa_commissions` (`partner_id`, `concert_id`, `ticket_count`, `total_revenue`, `commission_rate`, `commission_amount`, `level`, `status`) VALUES
(1, 1, 1, 29.99, 2.50, 0.74975, 1, 'pending');

-- =====================================================
-- 15. INSERTION STATISTIQUES
-- =====================================================

INSERT INTO `user_statistics` (`user_id`, `total_tickets_purchased`, `total_tips_given`, `total_tips_amount`, `total_spent`) VALUES
(1, 1, 1, 5.00, 34.99);

INSERT INTO `artist_statistics` (`artist_id`, `total_concerts`, `total_tickets_sold`, `total_revenue_tickets`, `total_tips_received`, `total_tips_amount`, `total_shorts_created`) VALUES
(1, 1, 1, 29.99, 1, 5.00, 1);

-- =====================================================
-- 16. INSERTION NOTIFICATION
-- =====================================================

INSERT INTO `notifications` (`user_id`, `title`, `message`, `type`, `data`) VALUES
(1, 'Billet confirmé !', 'Votre billet pour "Reggae Night Live" a été confirmé.', 'concert', '{"concert_id": 1, "ticket_id": 1}');

-- =====================================================
-- 17. VÉRIFICATION DES DONNÉES
-- =====================================================

-- Vérification du nombre d'utilisateurs
SELECT 'Utilisateurs' as table_name, COUNT(*) as count FROM users
UNION ALL
SELECT 'Artistes', COUNT(*) FROM artist_profiles
UNION ALL
SELECT 'RR', COUNT(*) FROM regional_responsibles
UNION ALL
SELECT 'AA', COUNT(*) FROM business_partners
UNION ALL
SELECT 'Concerts', COUNT(*) FROM concerts
UNION ALL
SELECT 'Billets', COUNT(*) FROM tickets
UNION ALL
SELECT 'Shorts', COUNT(*) FROM shorts
UNION ALL
SELECT 'Pourboires', COUNT(*) FROM tips;

-- Vérification des commissions
SELECT 
    'Commissions RR' as type,
    COUNT(*) as count,
    SUM(commission_amount) as total_amount
FROM rr_commissions
UNION ALL
SELECT 
    'Commissions AA',
    COUNT(*),
    SUM(commission_amount)
FROM aa_commissions;

-- Vérification des statistiques
SELECT 
    u.username,
    us.total_tickets_purchased,
    us.total_tips_given,
    us.total_spent
FROM users u
JOIN user_statistics us ON u.id = us.user_id
WHERE u.user_type = 'fan';

SELECT 
    ap.stage_name,
    ast.total_concerts,
    ast.total_tickets_sold,
    ast.total_revenue_tickets,
    ast.total_tips_amount
FROM artist_profiles ap
JOIN artist_statistics ast ON ap.id = ast.artist_id;

-- =====================================================
-- 18. TESTS DE RELATIONS
-- =====================================================

-- Test de la chaîne complète : Concert → Salle → Billet → Commissions
SELECT 
    c.title as concert,
    pv.name as salle,
    t.ticket_number,
    u.username as acheteur,
    t.price as prix_billet,
    rr.organization_name as rr_name,
    rr.revenue_share as rr_commission_rate,
    rrc.commission_amount as rr_commission_amount,
    bp.organization_name as aa_name,
    aac.commission_rate as aa_commission_rate,
    aac.commission_amount as aa_commission_amount
FROM concerts c
JOIN venue_events ve ON c.id = ve.concert_id
JOIN partner_venues pv ON ve.venue_id = pv.id
JOIN tickets t ON ve.id = t.venue_event_id
JOIN users u ON t.user_id = u.id
JOIN regional_responsibles rr ON pv.rr_id = rr.id
JOIN rr_commissions rrc ON rr.id = rrc.rr_id AND c.id = rrc.concert_id
JOIN aa_commissions aac ON c.id = aac.concert_id
JOIN business_partners bp ON aac.partner_id = bp.id
WHERE c.id = 1;

-- =====================================================
-- FIN DU SCRIPT DE TEST
-- =====================================================

SELECT 'Base de données VyBzzZ testée avec succès ! 🎉' as message;
