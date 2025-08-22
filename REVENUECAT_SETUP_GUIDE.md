# 🚀 Guide de Configuration RevenueCat pour VyBzzZ

Ce guide vous accompagne dans la configuration complète de RevenueCat pour votre application VyBzzZ, incluant le backend Laravel et l'application Flutter.

## 📋 Table des matières

1. [Configuration RevenueCat Dashboard](#1-configuration-revenuecat-dashboard)
2. [Configuration Backend Laravel](#2-configuration-backend-laravel)
3. [Configuration Flutter](#3-configuration-flutter)
4. [Configuration des Produits](#4-configuration-des-produits)
5. [Configuration des Webhooks](#5-configuration-des-webhooks)
6. [Tests et Validation](#6-tests-et-validation)
7. [Déploiement en Production](#7-déploiement-en-production)

## 1. Configuration RevenueCat Dashboard

### 1.1 Créer un compte RevenueCat

1. Allez sur [RevenueCat.com](https://www.revenuecat.com/)
2. Créez un compte ou connectez-vous
3. Créez un nouveau projet "VyBzzZ"

### 1.2 Configuration de l'application

1. **Ajoutez votre application iOS :**
   - Bundle ID: `com.vybzzz.app` (ou votre bundle ID)
   - App Store Connect: Connectez votre compte Apple Developer

2. **Ajoutez votre application Android :**
   - Package Name: `com.vybzzz.app` (ou votre package name)
   - Google Play Console: Connectez votre compte Google Play

### 1.3 Récupération des clés API

1. **Clé publique SDK :**
   - Allez dans "Project Settings" > "API Keys"
   - Copiez la "Public SDK Key" (commence par `appl_`)

2. **Clé secrète :**
   - ✅ **CONFIGURÉ** : `sk_oZjpgyYBpBbUPllCtVnPWkHshHWEt`
   - Cette clé est utilisée par le backend Laravel

3. **App ID :**
   - ✅ **CONFIGURÉ** : `proj03aa63bc`
   - Identifiant unique de votre projet RevenueCat

## 2. Configuration Backend Laravel

### 2.1 Variables d'environnement

✅ **CONFIGURÉ** - Votre fichier `.env` contient déjà :

```bash
# Configuration RevenueCat
REVENUECAT_PUBLIC_SDK_KEY=VOTRE_CLE_PUBLIQUE_REVENUECAT
REVENUECAT_SECRET_KEY=sk_oZjpgyYBpBbUPllCtVnPWkHshHWEt
REVENUECAT_WEBHOOK_SECRET=VOTRE_SECRET_WEBHOOK_ICI
REVENUECAT_APP_ID=proj03aa63bc
```

**⚠️ À compléter :**
- `REVENUECAT_PUBLIC_SDK_KEY` : Remplacez par votre clé publique (commence par `appl_`)
- `REVENUECAT_WEBHOOK_SECRET` : Remplacez par le secret webhook de RevenueCat

### 2.2 Installation des dépendances

```bash
cd VyBzzZ_backend
composer require guzzlehttp/guzzle
```

### 2.3 Vérification de la configuration

Vérifiez que les fichiers suivants sont créés :
- `config/revenuecat.php` ✅
- `app/Services/RevenueCatService.php` ✅
- `app/Http/Controllers/Api/RevenueCatController.php` ✅

### 2.4 Migration de base de données

Créez une migration pour la table des abonnements :

```bash
php artisan make:migration create_subscriptions_table
```

Contenu de la migration :

```php
public function up()
{
    Schema::create('subscriptions', function (Blueprint $table) {
        $table->id();
        $table->foreignId('user_id')->constrained()->onDelete('cascade');
        $table->string('status')->default('inactive');
        $table->string('product_id')->nullable();
        $table->timestamp('expires_at')->nullable();
        $table->timestamp('cancelled_at')->nullable();
        $table->json('revenuecat_data')->nullable();
        $table->timestamps();
        
        $table->index(['user_id', 'status']);
    });
}
```

Exécutez la migration :

```bash
php artisan migrate
```

## 3. Configuration Flutter

### 3.1 Vérification des dépendances

Vérifiez que `purchases_flutter: ^8.10.3` est dans votre `pubspec.yaml` ✅

### 3.2 Configuration iOS

1. **Info.plist :**
   Ajoutez dans `ios/Runner/Info.plist` :

```xml
<key>SKAdNetworkItems</key>
<array>
    <dict>
        <key>SKAdNetworkIdentifier</key>
        <string>v79kvwwj4g.skadnetwork</string>
    </dict>
</array>
```

2. **Capabilities :**
   - Ouvrez votre projet dans Xcode
   - Ajoutez la capability "In-App Purchase"

### 3.3 Configuration Android

1. **build.gradle :**
   Vérifiez que `minSdkVersion` est au moins 21

2. **Permissions :**
   Ajoutez dans `android/app/src/main/AndroidManifest.xml` :

```xml
<uses-permission android:name="com.android.vending.BILLING" />
```

### 3.4 Mise à jour du service RevenueCat

Dans `lib/services/revenuecat_service.dart`, remplacez :

```dart
'VOTRE_CLE_PUBLIQUE_REVENUECAT'
```

Par votre vraie clé publique RevenueCat.

## 4. Configuration des Produits

### 4.1 Configuration dans RevenueCat Dashboard

1. **Créez vos produits :**
   - `vybzzz_premium_monthly` - 9.99€/mois
   - `vybzzz_premium_yearly` - 99.99€/an
   - `vybzzz_pro_monthly` - 19.99€/mois
   - `vybzzz_pro_yearly` - 199.99€/an

2. **Configurez les entitlements :**
   - `premium_access` pour les produits premium
   - `pro_access` pour les produits pro

### 4.2 Configuration App Store Connect

1. **Créez vos produits :**
   - Product ID: `vybzzz_premium_monthly`
   - Type: Auto-Renewable Subscription
   - Price: 9.99€
   - Subscription Group: Créez un groupe "VyBzzZ Premium"

2. **Répétez pour tous les produits**

### 4.3 Configuration Google Play Console

1. **Créez vos produits :**
   - Product ID: `vybzzz_premium_monthly`
   - Type: Subscription
   - Price: 9.99€
   - Billing period: Monthly

2. **Répétez pour tous les produits**

## 5. Configuration des Webhooks

### 5.1 Configuration dans RevenueCat

1. Allez dans "Project Settings" > "Webhooks"
2. Ajoutez un nouveau webhook :
   - URL: `https://api.vybzzz.online/api/revenuecat/webhook`
   - Events: Sélectionnez tous les événements
   - Copiez le secret webhook

### 5.2 Mise à jour des variables d'environnement

Mettez à jour `REVENUECAT_WEBHOOK_SECRET` avec le secret copié.

### 5.3 Test des webhooks

Utilisez l'outil de test RevenueCat pour vérifier que vos webhooks fonctionnent.

## 6. Tests et Validation

### 6.1 Tests Backend

```bash
cd VyBzzZ_backend
php artisan test --filter=RevenueCat
```

### 6.2 Tests Flutter

1. **Mode sandbox :**
   - Utilisez des comptes de test App Store/Google Play
   - Testez les achats en mode développement

2. **Validation des fonctionnalités :**
   - Vérifiez l'accès aux fonctionnalités premium
   - Testez la restauration des achats
   - Validez la gestion des abonnements

### 6.3 Tests d'intégration

1. **Test complet du flux :**
   - Achat d'un produit
   - Vérification de l'entitlement
   - Test des webhooks
   - Validation de la base de données

## 7. Déploiement en Production

### 7.1 Vérifications pré-déploiement

- [ ] Toutes les clés API sont configurées
- [ ] Les webhooks sont testés et fonctionnels
- [ ] Les produits sont configurés dans les stores
- [ ] Les tests passent en mode production

### 7.2 Déploiement Backend

```bash
cd VyBzzZ_backend
git add .
git commit -m "Configuration RevenueCat complète"
git push origin main
```

### 7.3 Déploiement Flutter

```bash
cd VyBzzZ_flutter
flutter build ios --release
flutter build apk --release
```

### 7.4 Validation post-déploiement

1. **Vérifiez les logs :**
   - Backend: `storage/logs/laravel.log`
   - Flutter: Console de débogage

2. **Testez en production :**
   - Achetez un produit réel (petit montant)
   - Vérifiez la synchronisation
   - Validez les webhooks

## 🔧 Dépannage

### Problèmes courants

1. **Erreur d'initialisation RevenueCat :**
   - Vérifiez la clé publique
   - Assurez-vous que l'app est connectée à internet

2. **Webhooks non reçus :**
   - Vérifiez l'URL du webhook
   - Validez le secret webhook
   - Vérifiez les logs du serveur

3. **Produits non chargés :**
   - Vérifiez la configuration des produits dans RevenueCat
   - Assurez-vous que les produits sont approuvés dans les stores

### Logs et débogage

1. **Backend :**
   ```bash
   tail -f storage/logs/laravel.log | grep RevenueCat
   ```

2. **Flutter :**
   ```dart
   print('RevenueCat Debug: $message');
   ```

## 📚 Ressources additionnelles

- [Documentation RevenueCat](https://docs.revenuecat.com/)
- [Guide Flutter RevenueCat](https://docs.revenuecat.com/docs/flutter)
- [API RevenueCat](https://docs.revenuecat.com/reference)
- [Support RevenueCat](https://www.revenuecat.com/support/)

## ✅ Checklist de validation

- [ ] Compte RevenueCat créé et configuré
- [ ] Application iOS/Android ajoutée
- [ ] Clés API récupérées et configurées
- [ ] Produits configurés dans RevenueCat
- [ ] Produits configurés dans App Store/Google Play
- [ ] Webhooks configurés et testés
- [ ] Backend Laravel configuré et testé
- [ ] Application Flutter configurée et testée
- [ ] Tests en mode sandbox réussis
- [ ] Déploiement en production validé

---

**🎉 Félicitations !** Votre application VyBzzZ est maintenant configurée avec RevenueCat et prête à gérer les abonnements et achats in-app.

Pour toute question ou problème, consultez la documentation RevenueCat ou contactez leur support.
