# 🎵 VYBZZZ - DOCUMENTATION BASE DE DONNÉES

## 📋 Vue d'ensemble

**VyBzzZ** est une plateforme de concerts en streaming nouvelle génération permettant de visualiser des concerts physiques en streaming à travers le monde entier.

## 🏗️ Architecture de la Base de Données

### Base de Données
- **Nom** : `vybzzz_db`
- **Encodage** : UTF8MB4 avec collation unicode
- **Moteur** : InnoDB
- **Version MySQL** : 8.0+

## 📊 Structure des Tables

### 1. 🧑‍💼 **UTILISATEURS ET AUTHENTIFICATION**

#### `users` - Utilisateurs principaux
- **Fonction** : Stockage des informations de base des utilisateurs
- **Types** : fan, artist, rr (Responsable Régional), aa (Apporteur d'Affaires), admin
- **Géolocalisation** : latitude, longitude pour les bassins géographiques
- **Statuts** : active, inactive, suspended, pending

#### `user_auth_tokens` - Tokens d'authentification
- **Types** : access, refresh, reset
- **Sécurité** : Expiration automatique des tokens

### 2. 🎨 **ARTISTES ET PACKS**

#### `artist_profiles` - Profils artistes
- **Vérification** : Système de vérification avec documents
- **Types** : solo, band, group, orchestra
- **Médias sociaux** : Stockage JSON des liens

#### `artist_packs` - Packs d'abonnement
- **Freemium** : 0€/mois, 40% revenus
- **Starter** : 19,99€/mois, 60% revenus
- **Rising Star** : 49,99€/mois, 60% revenus + merch
- **Headliner** : 99,99€/mois, 60% revenus + tout
- **Legend** : 199,99€/mois, 60% revenus + exclusivités

#### `artist_subscriptions` - Abonnements actifs
- **Gestion** : Dates de début/fin, renouvellement automatique
- **Intégration** : Stripe pour les paiements

### 3. 🌍 **RESPONSABLES RÉGIONAUX (RR)**

#### `regional_responsibles` - Profils RR
- **Pack Basic** : 4.997€ + 19,99€/mois → 5% des revenus
- **Pack Premium** : 9.997€ + 19,99€/mois → 30% des revenus
- **Territoire** : Définition géographique des bassins

#### `geographic_basins` - Bassins géographiques
- **Polygones** : Coordonnées JSON pour délimiter les zones
- **Attribution** : Un RR par bassin

### 4. 💼 **APPORTEURS D'AFFAIRES (AA)**

#### `business_partners` - Profils AA
- **Inscription** : 2.997€ + 19,99€/mois
- **Commissionnement** : Système multi-niveaux

#### `partner_commissions` - Commissions AA
- **Niveau 1** : 2,5% (direct)
- **Niveau 2** : 1,5% (parrainé)
- **Niveau 3** : 1% (parrainé de parrainé)

### 5. 🎭 **CONCERTS ET ÉVÉNEMENTS**

#### `concerts` - Concerts principaux
- **Types** : virtual, hybrid, physical_stream
- **Statuts** : draft, published, live, ended, cancelled
- **Prix** : Prix de base et prix avec salle

#### `partner_venues` - Salles partenaires
- **Types** : club, theater, stadium, bar, restaurant
- **Qualité** : Écran (HD, 4K) et acoustique
- **Partnership** : Gestion des relations avec les RR

#### `venue_events` - Événements en salles
- **Prix** : base_price + 10€ (8€ pour la salle)
- **Capacité** : Gestion des places disponibles

### 6. 🎫 **BILLETTERIE ET RÉSERVATIONS**

#### `tickets` - Billets d'entrée
- **Types** : virtual, venue
- **Statuts** : active, used, cancelled, refunded
- **Paiements** : Intégration Stripe

### 7. 💰 **POURBOIRES ET MERCH**

#### `tips` - Système de pourboires
- **Types** : short, live, general
- **Répartition** : 40/60 (Freemium) vs 60/40 (Pro)
- **Contenu** : Liens avec shorts et lives

#### `merch_products` - Produits dérivés
- **Catégories** : clothing, accessories, music, posters
- **Gestion** : Stock, tailles, couleurs

### 8. 💸 **COMMISSIONS ET REVENUS**

#### `rr_commissions` - Commissions RR
- **Calcul** : Basé sur les ventes de billets dans leur bassin
- **Exclusion** : Pas de commission sur pourboires et merch

#### `aa_commissions` - Commissions AA
- **Multi-niveaux** : Système de parrainage
- **Calcul** : Basé sur les ventes générées

### 9. 📱 **CONTENUS ET SHORTS**

#### `shorts` - Contenus courts style TikTok
- **Métriques** : vues, likes, partages, pourboires
- **Statuts** : draft, published, processing, error

### 10. 💳 **PAIEMENTS ET FINANCIER**

#### `payments` - Tous les paiements
- **Méthodes** : Stripe, PayPal, Alma
- **Types** : subscription, ticket, tip, merch, setup_fee

#### `artist_withdrawals` - Retraits d'artistes
- **Méthodes** : Virement bancaire, PayPal, Stripe
- **Statuts** : pending, processing, completed, failed

### 11. 📍 **GÉOLOCALISATION ET BASSINS**

#### `geographic_basins` - Définition des zones
- **Format** : Polygones géographiques en JSON
- **Attribution** : Un RR par bassin

### 12. 🔔 **NOTIFICATIONS ET COMMUNICATIONS**

#### `notifications` - Système de notifications
- **Types** : info, success, warning, error, concert, payment, tip
- **Gestion** : Lecture, données supplémentaires

### 13. 📊 **ANALYTICS ET STATISTIQUES**

#### `user_statistics` - Stats utilisateurs
- **Métriques** : Billets achetés, pourboires donnés, dépenses

#### `artist_statistics` - Stats artistes
- **Métriques** : Concerts, ventes, pourboires, merch, shorts

### 14. 🛠️ **SUPPORT ET MODÉRATION**

#### `support_tickets` - Tickets de support
- **Priorités** : low, medium, high, urgent
- **Statuts** : open, in_progress, waiting_response, resolved, closed

## 🔗 Relations Clés

### Hiérarchie des Utilisateurs
```
users (base)
├── artist_profiles (artistes)
├── regional_responsibles (RR)
├── business_partners (AA)
└── admin (administrateurs)
```

### Flux des Concerts
```
concerts → venue_events → tickets
     ↓
rr_commissions + aa_commissions
```

### Système de Pourboires
```
shorts/lives → tips → artist_statistics
```

## 💡 Fonctionnalités Clés

### 1. **Système de Packs Artistes**
- **Freemium** : 40% des revenus
- **Pro** : 60% des revenus + fonctionnalités avancées
- **Bonus** : Jusqu'à +5% selon performance

### 2. **Gestion des Bassins Géographiques**
- **RR** : Responsables régionaux avec territoires définis
- **Commissions** : 5% ou 30% selon le pack

### 3. **Système Multi-niveaux AA**
- **Parrainage** : 3 niveaux de commissionnement
- **Rémunération** : 2,5% → 1,5% → 1%

### 4. **Intégration Salles Partenaires**
- **Prix** : +10€ (8€ pour la salle)
- **Exigences** : Bon écran + bonne acoustique

### 5. **Dashboard 3 Jauges**
- **Billets** : Revenus des concerts
- **Pourboires** : Dons des fans
- **Merch** : Produits dérivés

## 🚀 Optimisations et Performance

### Index Composés
- `concerts` : artist_id + status + scheduled_at
- `tickets` : concert_id + user_id + status
- `tips` : to_artist_id + tip_type + created_at
- `payments` : user_id + payment_type + status

### Clés Étrangères
- **CASCADE** : Suppression automatique des données liées
- **INTEGRITY** : Maintien de la cohérence des données

## 📈 Évolutivité

### Scalabilité
- **BigInt** : IDs sur 20 chiffres pour la croissance
- **JSON** : Stockage flexible des données complexes
- **Index** : Optimisation des requêtes fréquentes

### Extensibilité
- **Enums** : Facilite l'ajout de nouveaux types
- **Métadonnées** : Stockage flexible des informations additionnelles

## 🔒 Sécurité

### Authentification
- **Tokens** : Système de refresh/access
- **Expiration** : Gestion automatique des sessions

### Validation
- **Contraintes** : Vérification des données
- **Relations** : Intégrité référentielle

## 📝 Prochaines Étapes

### Phase 1 : Modèles Laravel
- Création des modèles Eloquent
- Relations et validations
- API endpoints de base

### Phase 2 : Interface Flutter
- Adaptation de l'app existante
- Système de découverte d'événements
- Interface de réservation

### Phase 3 : Dashboard Web
- Interface d'administration
- Analytics et reporting
- Gestion des utilisateurs

---

**VyBzzZ** - La plateforme de concerts en streaming nouvelle génération ! 🎸🚀
