# 🍁 6.Projects — TorontoGo hébergé sur ma VM Linux

**Étudiant :** Rayan Lounis  
**Matricule :** 300157117  
**GitHub :** [lounisrayan](https://github.com/lounisrayan)  
**Groupe :** 4  
**Cours :** INF1085 — Administration Linux  

---

## 🎯 Objectif

Héberger une vraie application web sur **ma propre machine virtuelle Ubuntu** créée dans Proxmox.
J'ai repris l'idée de mon projet INF1083 (**TorontoGo** : les incontournables de Toronto) et je l'ai déployée sur la VM avec le serveur web **Nginx**.

L'application contient :

- une **page web** (`index.html`) avec recherche et filtres par catégorie ;
- une petite **API JSON** (`/api/lieux.json`) servie par Nginx (12 lieux de Toronto) ;
- la **météo en direct** de Toronto (API publique Open-Meteo), avec les prévisions sur 5 jours.

## 🏗️ Architecture

```
Navigateur (mon PC + VPN Boréal)
        │  http://10.7.236.186
        ▼
Proxmox VE  server56 (10.7.236.200)
        └── VM 103 « VM-300157117 »  Ubuntu 24.04  (disque sur nvme-storage)
              └── Nginx 1.24  →  /var/www/html/
                     ├── index.html          (la page TorontoGo)
                     └── api/lieux.json      (l'API des lieux)

La page appelle aussi  api.open-meteo.com  pour la météo.
```

| Élément | Valeur |
|---|---|
| Hyperviseur | Proxmox VE — `server56` (10.7.236.200) |
| VM | ID `103`, nom `VM-300157117` |
| Système | Ubuntu 24.04 LTS |
| Adresse IP | `10.7.236.186` |
| Serveur web | Nginx 1.24.0 |
| Dossier web | `/var/www/html` |
| Code source | [`site/`](site/) |

## 🛠️ Étapes réalisées

### 1. Installer Nginx sur la VM

Connexion à la VM avec ma clé SSH :

```powershell
ssh -i $HOME\.ssh\ma_cle ubuntu@10.7.236.186
```

Puis, sur la VM :

```bash
sudo apt update
sudo apt install -y nginx
systemctl is-active nginx
```

Nginx est installé et le service est **active**.

![Nginx installé](images/01-nginx-installe.png)

### 2. Copier le site de mon PC vers la VM

Depuis PowerShell sur mon PC, avec `scp` (copie via SSH) :

```powershell
scp -i $HOME\.ssh\ma_cle -r 6.Projects\300157117\site ubuntu@10.7.236.186:/home/ubuntu/
```

![Copie du site avec scp](images/02-scp-site.png)

### 3. Installer le site dans le dossier de Nginx

```bash
sudo rm -f /var/www/html/index.nginx-debian.html
sudo cp -r ~/site/* /var/www/html/
ls -R /var/www/html
curl -s http://localhost/api/lieux.json | head -12
```

### 4. Dépannage : erreur de permissions 🔧

La page s'affichait, mais **aucun lieu** n'apparaissait (« 0 lieu(x) »).
En vérifiant, j'ai vu deux erreurs :

- `ls: cannot open directory '/var/www/html/api': Permission denied`
- `curl` sur `/api/lieux.json` renvoyait **404 Not Found**

**Cause :** les fichiers copiés depuis Windows sont arrivés avec des droits trop fermés. Nginx (utilisateur `www-data`) n'avait pas le droit d'entrer dans le dossier `api`.

![Erreur de permissions](images/03-erreur-permission.png)

**Solution :** donner le droit de lecture à tout le monde (`r`) et le droit d'entrer dans les dossiers (`X`) :

```bash
sudo chmod -R a+rX /var/www/html
ls -lR /var/www/html
curl -s http://localhost/api/lieux.json | head -12
```

Après la correction, le dossier est en `drwxr-xr-x` et le fichier en `-rw-r--r--`. L'API renvoie bien le JSON (premier lieu : **Tour CN**).

![chmod et API qui fonctionne](images/04-chmod-api-ok.png)

### 5. Résultat dans le navigateur 🎉

En allant sur **http://10.7.236.186** (avec le VPN du collège), on voit l'application : 12 lieux, les filtres et la météo en direct de Toronto.

![Site TorontoGo](images/05-site-torontogo.png)

Avec le filtre **Culture**, il reste 4 lieux (ROM, AGO, Casa Loma, Distillery District) :

![Filtre Culture](images/06-filtre-culture.png)

## ✅ Résultats

| Vérification | Commande / Test | Résultat |
|---|---|---|
| Nginx actif | `systemctl is-active nginx` | `active` ✅ |
| Fichiers copiés | `scp ... site ubuntu@10.7.236.186:` | `index.html` et `lieux.json` à 100 % ✅ |
| Permissions | `ls -lR /var/www/html` | `drwxr-xr-x` / `-rw-r--r--` ✅ |
| API JSON | `curl http://localhost/api/lieux.json` | liste des lieux ✅ |
| Site web | http://10.7.236.186 | 12 lieux, filtres et météo ✅ |
| Redémarrage automatique | `qm set 103 --onboot 1` et `systemctl enable nginx` | `onboot: 1` / `enabled` ✅ |

## 📚 Ce que j'ai appris

- Installer et vérifier un service sous Linux (`apt`, `systemctl`).
- Transférer des fichiers de Windows vers Linux avec `scp` et une clé SSH.
- Le rôle du dossier `/var/www/html` pour Nginx.
- Diagnostiquer un problème avec `ls -l` et `curl`, et le corriger avec `chmod`.
- Faire le lien entre une application web (INF1083) et son hébergement sur un serveur Linux (INF1085).
