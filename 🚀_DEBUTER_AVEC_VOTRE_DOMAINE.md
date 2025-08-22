# 🚀 Démarrez avec votre nom de domaine VyBzzZ en 5 minutes !

## ⚡ Guide ultra-rapide

### 📋 **Étape 1 : Achetez votre nom de domaine**
- **Allez sur** : [Namecheap.com](https://namecheap.com) ou [GoDaddy.com](https://godaddy.com)
- **Achetez** : `vybzzz.com` (ou votre nom préféré)
- **Coût** : ~10-15€/an
- **Notez** : L'IP de votre serveur DigitalOcean

### 🔧 **Étape 2 : Configurez vos DNS**
Chez votre registrar, ajoutez ces 4 enregistrements :

```dns
A       vybzzz.com          VOTRE_IP_DROPLET
A       www.vybzzz.com      VOTRE_IP_DROPLET
A       api.vybzzz.com      VOTRE_IP_DROPLET
A       admin.vybzzz.com    VOTRE_IP_DROPLET
```

**⚠️ Remplacez `VOTRE_IP_DROPLET` par votre vraie IP !**

### 🖥️ **Étape 3 : Exécutez le script automatique**
Sur votre serveur DigitalOcean :

```bash
# Connexion SSH
ssh root@VOTRE_IP_DROPLET

# Exécution du script
cd /var/www/vybzzz
./scripts/setup_domain.sh vybzzz.com votre@email.com
```

### ⏰ **Étape 4 : Attendez la propagation DNS**
- **Temps** : 24-48 heures
- **Vérification** : [whatsmydns.net](https://whatsmydns.net)

### 🧪 **Étape 5 : Testez !**
```bash
curl -I https://vybzzz.com
curl -I https://api.vybzzz.com/api/health
```

## 🎯 **Résultat final**

✅ **Site principal** : https://vybzzz.com  
✅ **API** : https://api.vybzzz.com  
✅ **Admin** : https://admin.vybzzz.com  
✅ **SSL automatique** : Certificats Let's Encrypt  
✅ **App mobile** : Configurée automatiquement  

## 📚 **Documentation complète**

- **Guide détaillé** : `VyBzzZ_backend/domain_config.md`
- **Démarrage rapide** : `VyBzzZ_backend/QUICK_DOMAIN_SETUP.md`
- **Exemples DNS** : `VyBzzZ_backend/DNS_CONFIGURATION_EXAMPLES.md`
- **Résumé complet** : `DOMAIN_SETUP_SUMMARY.md`

## 🚨 **Points importants**

1. **Utilisez une vraie adresse email** pour Let's Encrypt
2. **Vérifiez votre IP** DigitalOcean avant de configurer les DNS
3. **Attendez la propagation DNS** (24-48h)
4. **Testez tous les domaines** après configuration

## 🆘 **Besoin d'aide ?**

- **Logs serveur** : `/var/log/nginx/` et `/var/www/vybzzz/storage/logs/`
- **Statut services** : `systemctl status nginx php8.1-fpm`
- **Vérification SSL** : `certbot certificates`

---

**🎉 Votre application VyBzzZ sera bientôt accessible sur votre nom de domaine professionnel !**
