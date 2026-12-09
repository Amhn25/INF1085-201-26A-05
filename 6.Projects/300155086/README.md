<div align="center">

<img src="images/aura-cloud-banner.svg" alt="AURA Cloud Server" width="100%" />

# AURA — Cloud Server

**Your world. Connected.**

Déploiement d'un assistant personnel intelligent sur une infrastructure Linux virtualisée, avec accès distant chiffré.

![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04_LTS-20232A?logo=ubuntu&logoColor=C4B5FD)
![Proxmox](https://img.shields.io/badge/Proxmox-9.2.2-20232A?logo=proxmox&logoColor=C4B5FD)
![Node.js](https://img.shields.io/badge/Node.js-24-20232A?logo=nodedotjs&logoColor=C4B5FD)
![Nginx](https://img.shields.io/badge/NGINX-20232A?logo=nginx&logoColor=C4B5FD)
![SSH](https://img.shields.io/badge/SSH-Tunnel-7955B8)
![API](https://img.shields.io/badge/API-1.1.0-7955B8)

**Tarek Akli · 300155086 · Groupe 2 · INF1085 · Collège Boréal**

[Présentation](#présentation) · [Architecture](#architecture) · [Déploiement](#déploiement) · [Sécurité](#sécurité) · [Validation](#validation) · [Limites](#limites-et-perspectives)

</div>

---

## Présentation

AURA Cloud Server prolonge mon projet final INF1083, AURA — Personal Intelligence. L'application mobile NativeScript Angular réunit un assistant conversationnel, les finances, la planification et la productivité. Dans INF1085, j'ai transféré son backend Express vers ma machine virtuelle Ubuntu afin de séparer l'interface mobile de l'infrastructure serveur.

| Projet | Responsabilité |
| :--- | :--- |
| [INF1083 — AURA Mobile](https://github.com/CollegeBoreal/INF1083-200-26A-05/tree/main/7.Projects/300155086/b300155086) | Interface, interactions et services locaux |
| [INF1083 — Backend source](https://github.com/CollegeBoreal/INF1083-200-26A-05/tree/main/7.Projects/300155086/aura-backend) | API Express et intégration Gemini |
| INF1085 — AURA Cloud Server | Hébergement, administration, stockage, reverse proxy et accès distant |

<div align="center"><img src="images/13-mobile.png" alt="Interface mobile AURA" width="290" /></div>

## Architecture

```mermaid
flowchart TD
    A[Android - AURA Mobile] -->|10.0.2.2:3000| W[Windows - localhost:3000]
    W -->|SSH port 22| N
    subgraph P[Proxmox VE - server198]
        subgraph V[Ubuntu Server - VM 105]
            N[NGINX - localhost:8080] --> B[Express - localhost:3000]
            S[systemd - aura.service] -. supervise .-> B
            B --> C[Cache audio]
        end
        D[NVMe LVM-Thin] --- V
    end
    B -->|HTTPS| G[Google Gemini Chat et TTS]
```

| Composant | Configuration |
| :--- | :--- |
| Hyperviseur | Proxmox VE 9.2.2 — server198 |
| VM | 105 — tarek |
| Système | Ubuntu Server 24.04.3 LTS |
| Nom d'hôte | `vm300155086` |
| Adresse VM | `10.7.236.176/23` |
| Passerelle configurée | `10.7.236.1` |
| Ressources | 2 vCPU, 4 Gio RAM, disque NVMe 32 Gio |
| Node.js / npm | 24.23.0 / 11.21.3 |
| Nginx | 1.24.0 |
| API | Express — version AURA 1.1.0 |
| IA / voix | gemini-3.5-flash-lite / gemini-2.5-flash-preview-tts, Sulafat |

## Déploiement

### 01 — Environnement Linux

J'ai vérifié les ressources et les outils présents sur la VM avant le déploiement.

```bash
hostnamectl
df -h /
free -h
git --version
```

<img src="images/01-environnement.png" alt="Environnement Ubuntu" width="100%" />

### 02 — Installation de Node.js

Node.js 24 a été installé via le dépôt NodeSource. Pour reproduire cette installation, vérifier le script du fournisseur avant son exécution.

```bash
sudo apt update
sudo apt install -y curl ca-certificates
curl -fsSL https://deb.nodesource.com/setup_24.x -o /tmp/nodesource_setup.sh
sudo bash /tmp/nodesource_setup.sh
sudo apt install -y nodejs
node -v
npm -v
which node
```

<img src="images/02-nodejs.png" alt="Versions Node.js et npm" width="100%" />

### 03 — Récupération du backend

Le sparse checkout permet de sélectionner le backend sans extraire les projets des autres étudiants.

```bash
cd ~
git clone --depth 1 --filter=blob:none --sparse https://github.com/CollegeBoreal/INF1083-200-26A-05.git aura-project
cd aura-project
git sparse-checkout set 7.Projects/300155086/aura-backend
cd 7.Projects/300155086/aura-backend
npm ci
node --check server.mjs
```

107 paquets ont été installés ; l'audit npm affichait zéro vulnérabilité détectée à ce moment. Des avertissements de dépendances et de scripts d'installation subsistaient.

<img src="images/03-backend.png" alt="Installation des dépendances" width="100%" />

### 04 — Configuration et démarrage

Le fichier `.env` a été transféré depuis Windows avec SCP. Il contient les paramètres Gemini et n'est jamais publié. Pour reproduire le déploiement, utiliser sa propre clé API et le modèle `.env.example`.

```bash
chmod 600 .env
git check-ignore .env
node server.mjs
```

<img src="images/04-server-online.png" alt="Démarrage AURA et protection de la configuration" width="100%" />

### 05 — Tests de l'API

```bash
curl http://127.0.0.1:3000/health
curl -s -X POST http://127.0.0.1:3000/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"message":"Bonjour AURA, presente-toi.","history":[]}'
```

<img src="images/05-health.png" alt="API health en ligne" width="100%" />
<img src="images/06-gemini.png" alt="Réponse Gemini réussie" width="100%" />

| Méthode | Route | Rôle |
| :--- | :--- | :--- |
| GET | `/health` | État de l'API |
| POST | `/api/chat` | Réponse conversationnelle |
| POST | `/api/voice` | Génération vocale |

### 06 — Service systemd

Après avoir arrêté le processus Node.js manuel, j'ai créé `/etc/systemd/system/aura.service` pour exécuter le backend sans session SSH interactive.

```ini
[Unit]
Description=AURA Intelligence API Server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=ubuntu
Group=ubuntu
WorkingDirectory=/home/ubuntu/aura-project/7.Projects/300155086/aura-backend
ExecStart=/usr/bin/node server.mjs
Restart=on-failure
RestartSec=5
Environment=NODE_ENV=production
NoNewPrivileges=true
PrivateTmp=true
UMask=0077

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now aura.service
sudo systemctl status aura.service --no-pager
```

<img src="images/07-systemd.png" alt="Service AURA actif et activé" width="100%" />

### 07 — Reverse proxy Nginx

```bash
sudo apt install -y nginx
sudo systemctl enable --now nginx
sudo nano /etc/nginx/sites-available/aura
```

Configuration de référence testée pour l'accès local :

```nginx
server {
    listen 127.0.0.1:8080;
    server_name localhost;
    client_max_body_size 512k;
    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 10s;
        proxy_send_timeout 150s;
        proxy_read_timeout 150s;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/aura /etc/nginx/sites-enabled/aura
sudo nginx -t
sudo systemctl reload nginx
curl http://127.0.0.1:8080/health
```

<img src="images/08-nginx.png" alt="Installation Nginx" width="100%" />
<img src="images/09-reverse-proxy.png" alt="Validation du reverse proxy" width="100%" />

### 08 — Intégration mobile par SSH

Sur Windows, arrêter le backend local si celui-ci utilise le port 3000, puis ouvrir le tunnel suivant :

```powershell
ssh -N -o ExitOnForwardFailure=yes -L 127.0.0.1:3000:127.0.0.1:8080 ubuntu@10.7.236.176
```

Dans un autre terminal :

```powershell
Invoke-RestMethod http://127.0.0.1:3000/health
```

<img src="images/11-tunnel.png" alt="Ouverture du tunnel SSH" width="100%" />
<img src="images/12-test-windows.png" alt="API distante accessible depuis Windows" width="100%" />

L'émulateur utilise l'adresse existante `http://10.0.2.2:3000`. Aucun serveur Node.js local n'est nécessaire pour cette démonstration. Le tunnel doit rester ouvert.

## Sécurité

| Mesure | État observé |
| :--- | :--- |
| Clé API côté serveur | `.env` exclu de Git, permissions 600 |
| Backend | Écoute sur 127.0.0.1:3000 |
| Proxy AURA | Écoute sur 127.0.0.1:8080 |
| Transport distant | Tunnel SSH chiffré |
| Privilèges | Service exécuté avec le compte ubuntu, non root |
| Pare-feu UFW | Inactif lors de la vérification |
| Nginx par défaut | Port 80 en écoute sur toutes les interfaces ; à désactiver si inutile |

```bash
sudo ss -ltnp
sudo ufw status verbose
systemctl is-active aura nginx
systemctl is-enabled aura nginx
```

<img src="images/10-securite.png" alt="Vérification des ports et des services" width="100%" />

L'avertissement `ERR_ERL_UNEXPECTED_X_FORWARDED_FOR` a été observé pendant les tests. La correction envisagée consiste à remplacer l'en-tête X-Forwarded-For de Nginx par `$remote_addr` et à déclarer `app.set('trust proxy', 'loopback');` dans Express, avant les middlewares de limitation. Sa validation après modification reste à effectuer.

## Validation

### Personal Intelligence — Chat et Neural Voice

```bash
sudo journalctl -u aura.service -f
```

<img src="images/14-journaux.png" alt="Journaux Ubuntu : génération Gemini, voix Sulafat et cache audio" width="100%" />

| Test | Résultat |
| :--- | :--- |
| API locale | Online, version 1.1.0 |
| Chat Gemini | SUCCESS dans les journaux |
| Synthèse vocale | Génération audio PCM 24 kHz réussie |
| Cache audio | SAVED |
| Reverse proxy | Health via port 8080 validé |
| Tunnel SSH | Health depuis Windows validé |
| Application Android | Interface lancée ; requêtes chat et voix observées côté serveur pendant la démonstration |
| Démarrage automatique | Services enabled ; test de redémarrage complet non effectué |
| Dernière vérification distante | Connexion SSH indisponible ; nouvel essai nécessaire depuis le réseau autorisé |

### Dépannage

Le premier démarrage systemd s'est terminé immédiatement alors que le processus manuel occupait encore le port 3000. Après l'arrêt du processus manuel et le redémarrage du service, l'état `active (running)` a été obtenu. Un blocage Android a également nécessité un redémarrage de l'émulateur. Plus tard, l'accès SSH à la VM a expiré ; la disponibilité actuelle du serveur n'a pas pu être revérifiée.

## Limites et perspectives

- Accès réservé à un poste disposant d'un accès réseau autorisé à la VM ; aucune publication Internet.
- Validation de la correction du proxy et du redémarrage automatique à terminer.
- Renforcement du pare-feu sans compromettre l'accès SSH du professeur, authentification applicative et maîtrise des quotas avant tout accès partagé.
- Mise à jour des paquets système, politique de rétention et protection du cache audio à prévoir.
- Les messages et le contexte peuvent être transmis à Gemini ; les secrets ne doivent jamais être inclus dans le dépôt.

## Auteur

**Tarek Akli** — Étudiant en Techniques des systèmes informatiques  
Collège Boréal · Campus de Toronto  
INF1085 — Projet final · Groupe 2 · 300155086

<div align="center">

---

**AURA.**  
*Designed for your everyday. Powered by Linux.*

</div>
