# 🌍 Projet – AfriMarché : mon serveur sur une VM Proxmox

**🆔 Étudiante :** 300157184
**🖥️ Serveur :** server56 — Proxmox VE 9.2.2
**💻 VM :** 100 (VM-300157184)
**🌐 Site :** http://10.7.236.206
**🔌 API :** http://10.7.236.206/api/produits.php
**🔑 Accès SSH :** `ssh anta@10.7.236.206`

---

## 🎯 Objectif

Transformer ma VM Linux en **serveur complet** pour **AfriMarché**, une boutique de produits 100 % africains : un **serveur web**, une **API** et une **base de données**.

Ce projet relie mes deux cours :

| Cours | Ma réalisation |
|---|---|
| **INF1083 – Développement d'applications** | L'application AfriMarché (NativeScript), son prototype web, le catalogue `produits.json` et l'utilisation d'ExchangeRate-API → [voir le projet INF1083](https://github.com/CollegeBoreal/INF1083-200-26A-05/tree/main/7.Projects/300157184) |
| **INF1085 – Linux / Proxmox** | La VM, Apache, PHP, MariaDB et **ma propre API** qui sert le catalogue et reçoit les commandes |

![AfriMarché servi par ma VM](images/03-afrimarche-vm.png)

---

## 🧱 Architecture

```
          Navigateur (PC)                       Internet
                │                                   │
                ▼                                   ▼
   http://10.7.236.206                 open.er-api.com (taux de change)
                │
┌───────────────┴──────────────────────────────────────┐
│  Proxmox VE — server56                               │
│  ┌────────────────────────────────────────────────┐  │
│  │ VM 100 — Kali Linux (disque sur nvme-storage)  │  │
│  │                                                │  │
│  │  Apache 2  ── /var/www/html                    │  │
│  │    ├── index.html · style.css · script.js      │  │
│  │    └── api/                                    │  │
│  │         ├── produits.php   (GET)  ─┐           │  │
│  │         └── commandes.php  (POST) ─┤           │  │
│  │                                    ▼           │  │
│  │  MariaDB ── base « afrimarche »                │  │
│  │    produits · formats · artisans               │  │
│  │    commandes · lignes_commande                 │  │
│  └────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────┘
```

| Élément | Technologie |
|---|---|
| Hyperviseur | Proxmox VE 9.2.2 |
| Système | Kali Linux Rolling (installation minimale) |
| Ressources VM | 1 vCPU · 2 Go RAM · 32 Go sur `nvme-storage` |
| Serveur web | Apache 2.4 |
| API | PHP 8.4 (PDO, requêtes préparées) |
| Base de données | MariaDB |
| Site | Prototype AfriMarché en HTML · CSS · JavaScript |

---

## 🔌 Mon API

| Méthode | Adresse | Rôle |
|---|---|---|
| `GET` | `/api/produits.php` | Renvoie le catalogue (14 produits, catégories, artisans) en JSON, lu dans MariaDB |
| `POST` | `/api/commandes.php` | Reçoit une commande en JSON, l'enregistre dans MariaDB et renvoie son numéro |

- `produits.php` renvoie **le même format** que `produits.json` du cours INF1083. L'application peut donc utiliser l'un ou l'autre en changeant seulement l'adresse.
- `commandes.php` **recalcule les prix** à partir de la base : le serveur ne fait pas confiance aux prix envoyés par le navigateur.
- Le mot de passe de la base est dans `/var/www/afrimarche-config.php`, **en dehors** du dossier du site. Personne ne peut le télécharger, et il n'est pas sur GitHub.

![Catalogue JSON servi par mon API](images/04-api-produits-json.png)

Exemple de commande reçue :

```json
{ "profil": { "nom": "Anta", "courriel": "anta@exemple.ca", "adresse": "Toronto" },
  "panier": [ { "id": 13, "format": 0, "quantite": 1 }, { "id": 5, "format": 0, "quantite": 1 } ] }
```

Réponse :

```json
{ "numero": 2, "total": 30.49 }
```

Première commande enregistrée dans MariaDB (test depuis la VM) :

```
+----+---------------------+------+----------+---------+------------+-----------+-------+
| id | date_commande       | nom  | courriel | adresse | sous_total | livraison | total |
+----+---------------------+------+----------+---------+------------+-----------+-------+
|  1 | 2026-11-28 18:11:54 | Test |          | Toronto |      14.00 |      7.99 | 21.99 |
+----+---------------------+------+----------+---------+------------+-----------+-------+
| id | commande_id | produit_id | format | prix_unitaire | quantite |
|  1 |           1 |          5 | 250 g  |         14.00 |        1 |
```

---

## 1️⃣ Préparation de la VM

### Réseau

La configuration utilisait `ens18`, mais l'interface s'appelle `eth0`. J'ai corrigé, puis fixé l'adresse IP dans `/etc/network/interfaces` :

```
auto eth0
iface eth0 inet static
    address 10.7.236.206/23
    gateway 10.7.237.1
```

### Dépôts et logiciels

```bash
echo "deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware" | sudo tee /etc/apt/sources.list
sudo apt update
sudo apt install -y apache2 mariadb-server php libapache2-mod-php php-mysql php-mbstring
sudo systemctl enable --now apache2 mariadb
```

![Apache fonctionne](images/01-apache-it-works.png)

---

## 2️⃣ Base de données

```bash
sudo mariadb < /tmp/base/schema.sql
sudo mariadb -e "CREATE USER IF NOT EXISTS 'afrimarche'@'localhost' IDENTIFIED BY '********';
                 GRANT SELECT, INSERT ON afrimarche.* TO 'afrimarche'@'localhost';"
```

Le compte `afrimarche` peut seulement **lire** et **ajouter**. Il ne peut ni modifier ni supprimer de données : c'est le principe du **moindre privilège**.

Sur ma version de Kali, MariaDB place son **socket** (la « prise » locale entre PHP et la base) dans `/run/mariadbd/`, alors que PHP le cherche ailleurs. J'ai indiqué le bon chemin à PHP :

```bash
sudo mariadb -e "SELECT @@socket;"          # → /run/mariadbd/mysqld.sock
echo "pdo_mysql.default_socket=/run/mariadbd/mysqld.sock" | sudo tee /etc/php/8.4/apache2/conf.d/99-afrimarche.ini
echo "pdo_mysql.default_socket=/run/mariadbd/mysqld.sock" | sudo tee /etc/php/8.4/cli/conf.d/99-afrimarche.ini
sudo systemctl restart apache2
```

![Diagnostic du socket MariaDB](images/05-diagnostic-socket.png)

Configuration protégée :

```bash
sudo cp /tmp/base/config.exemple.php /var/www/afrimarche-config.php   # puis mot de passe avec nano
sudo chown root:www-data /var/www/afrimarche-config.php
sudo chmod 640 /var/www/afrimarche-config.php
```

---

## 3️⃣ Déploiement du site et de l'API

```powershell
# Sur mon PC
scp -r site base anta@10.7.236.206:/tmp/
```
```bash
# Sur la VM
sudo rm -rf /var/www/html/*
sudo cp -r /tmp/site/* /var/www/html/
sudo chmod -R a+rX /var/www/html
sudo systemctl restart apache2
```

![Déploiement en SSH](images/02-deploiement-ssh.png)

### Vérifications

```bash
curl http://10.7.236.206/api/produits.php                       # catalogue en JSON
sudo mariadb afrimarche -e "SELECT * FROM commandes;"           # commandes reçues
sudo mariadb afrimarche -e "SELECT * FROM lignes_commande;"
```

---

## 🐞 Problèmes rencontrés et solutions

| Problème | Cause | Solution |
|---|---|---|
| Connexion impossible à la VM | Mot de passe oublié | Montage du disque depuis Proxmox (`losetup`, `mount`) et `chroot … passwd` |
| `Login incorrect` avec le bon mot de passe | Clavier de la console différent (`@` devenait `«`) | Mot de passe en lettres minuscules seulement |
| Pas d'adresse IP | Config réseau sur `ens18`, interface réelle `eth0` | Remplacer `ens18` par `eth0` |
| IP qui change | DHCP | IP statique `10.7.236.206/23` |
| `Unable to locate package apache2` | Aucun dépôt APT | Ajout du dépôt `kali-rolling` |
| `scp: No such file or directory` | `scp` lancé dans Kali au lieu de Windows | `scp` toujours depuis Windows (`PS C:\…`) |
| Page « Index of / » vide | Fichiers pas encore envoyés | Relancer `scp` depuis le bon dossier |
| `403 Forbidden` | Droits de lecture manquants | `sudo chmod -R a+rX /var/www/html` |
| API : `Base de données indisponible` | `SQLSTATE[HY000] [2002] No such file or directory` : PHP cherchait le socket MariaDB au mauvais endroit | `pdo_mysql.default_socket=/run/mariadbd/mysqld.sock` dans la configuration PHP |
| Commande : erreur `500` | Fonction `mb_substr()` inconnue : module PHP **mbstring** absent sur Kali minimale | `sudo apt install -y php-mbstring` puis redémarrer Apache |
| Site sans le bandeau de l'API | Edge gardait l'ancien `script.js` en cache | `Ctrl + F5` ou fenêtre InPrivate |

**Méthode de diagnostic utilisée :** tester chaque couche séparément. D'abord la base avec le client `mariadb`, puis PHP lancé comme Apache (`sudo -u www-data php -r ...`), puis le journal `/var/log/apache2/error.log`, et enfin l'API avec une requête POST de test.

---

## ✅ Résultat

- ✅ VM avec IP fixe, accès SSH et disque sur NVMe
- ✅ Apache, PHP et MariaDB installés et démarrés automatiquement
- ✅ Catalogue de 14 produits servi par **ma propre API** depuis MariaDB
- ✅ Commandes du site enregistrées dans la base, avec un numéro
- ✅ Taux de change du jour via ExchangeRate-API (prix en FCFA, euros, dollars US…)

## 🚀 Améliorations possibles

- Ajouter **HTTPS** (Apache + `mod_ssl`)
- Brancher aussi l'application mobile NativeScript sur `http://10.7.236.206/api/`
- Sauvegarder la base automatiquement avec `mariadb-dump` et `cron`
