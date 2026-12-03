# 300155927


# 📊 Supervision Proxmox avec Prometheus et Grafana

Documentation de la mise en place d'une supervision pour le nœud Proxmox **server46** et la VM Ubuntu : **Prometheus** collecte les chiffres (CPU, mémoire, disque, réseau), **Node Exporter** fournit les chiffres de chaque machine, et **Grafana** les montre en graphiques.

## 🛠️ Environnement

| Élément | Détail |
|---|---|
| Nœud Proxmox | `server46` (`10.7.236.199`) |
| VM Ubuntu | `10.7.236.181` (Garvey, VM 109) |
| Prometheus | `http://10.7.236.181:9090` |
| Grafana | `http://10.7.236.181:3000` |
| Node Exporter (VM) | `http://10.7.236.181:9100/metrics` |
| Node Exporter (Proxmox) | `http://10.7.236.199:9100/metrics` |

## 📋 Étapes

### 1️⃣ 🎯 Vérifier les cibles dans Prometheus

Dans l'interface web de Prometheus (page **Cibles**), on voit les 3 cibles que Prometheus surveille. Les 3 sont **HAUT** (en marche, sans erreur) :

| Cible | Adresse | État | Dernière récupération | Durée |
|---|---|---|---|---|
| `nœud` | `http://localhost:9100/metrics` | HAUT | il y a 13,101 secondes | 228,7 ms |
| `Prométhée` | `http://localhost:9090/metrics` | HAUT | il y a 1,39 s | 8,78 ms |
| `proxmox` | `http://10.7.236.199:9100/metrics` | HAUT | il y a 2,713 secondes | 243,4 ms |

- **`nœud`** : le Node Exporter de la VM Ubuntu (Prometheus tourne sur la VM, donc `localhost:9100` = la VM) ;
- **`Prométhée`** : Prometheus qui se surveille lui-même ;
- **`proxmox`** : le Node Exporter du nœud Proxmox `server46`.

![Cibles Prometheus](images/etape-01-cibles-prometheus.png)

### 2️⃣ 🖥️ Tableau de bord Grafana — server46

Dans Grafana, le tableau de bord **Node Exporter Full** pour le nœud `server46` (instance `10.7.236.199:9100`, emploi `proxmox`, dernières 24 heures) montre :

- **CPU Busy : 46,1 %** — **Sys Load : 17,6 %** — **RAM Used : 28,8 %** — **SWAP Used : 0,0 %** — **Root FS Used : 21,6 %**
- **CPU Cores : 8** — **RAM Total : 63 GiB** — **SWAP Total : 8 GiB** — **RootFS Total : 76 GiB** — **Uptime : 8,0 weeks**
- Pression : CPU 0,3 %, Mem 0,0 %, I/O 0,1 %

En bas, les graphiques **CPU Basic**, **Memory Basic**, **Network Traffic Basic** et **Disk Space Used Basic** montrent l'évolution sur 24 heures (les données viennent juste de commencer, on voit surtout le début à 14 h 00).

![Tableau de bord server46](images/etape-02-tableau-bord-server46.png)

### 3️⃣ 🐧 Tableau de bord Grafana — VM Ubuntu

Le même tableau de bord **Node Exporter Full**, cette fois pour le nœud `Ubuntu` (instance `localhost:9100`, emploi `nœud`) :

- **CPU Busy : 3,3 %** — **Sys Load : 0,0 %** — **RAM Used : 35,8 %** — **SWAP Used : 0,0 %** — **Root FS Used : 44,5 %**
- **CPU Cores : 2** — **RAM Total : 2 GiB** — **SWAP Total : 4 GiB** — **RootFS Total : 23 GiB** — **Uptime : 7,0 weeks**
- Pression : CPU 0,8 %, Mem 0,0 %, I/O 0,2 %

On voit aussi un pic de trafic réseau (~17,5 Mb/s) vers 14 h 00 dans le graphique **Network Traffic Basic**.

![Tableau de bord VM Ubuntu](images/etape-03-tableau-bord-ubuntu.png)

### 4️⃣ 🔄 Redémarrer et vérifier Prometheus (sur la VM)

Sur la VM Ubuntu, on redémarre le service Prometheus puis on vérifie qu'il tourne :

```bash
sudo systemctl restart prometheus
sudo systemctl status prometheus
```

Le service **prometheus.service** est **actif (running)** depuis le jeudi 3 décembre 2026 à 19:17:22 UTC, et il est **activé** (il démarre tout seul au démarrage de la VM) :
- Processus principal : PID 151461 (`/usr/bin/prometheus`)
- Mémoire : 34,8 Mo
- Tâches : 8

![Service Prometheus](images/etape-04-service-prometheus.png)

### 5️⃣ ✅ Vérifier Node Exporter (sur le nœud Proxmox)

Sur le nœud Proxmox, on vérifie le service qui envoie les chiffres de la machine à Prometheus :

```bash
systemctl status prometheus-node-exporter
```

Le service **prometheus-node-exporter.service** est **actif (running)** depuis le jeudi 3 décembre 2026 à 14:11:38 EST :
- Processus principal : PID 107503 (`/usr/bin/prometheus-node-exporter`)
- Mémoire : 3,2 Mo
- Tâches : 6

![Service Node Exporter](images/etape-05-service-node-exporter.png)

### 6️⃣ 🌐 Adresses des services

Récapitulatif des adresses pour ouvrir chaque service dans un navigateur :

| Service | Adresse |
|---|---|
| Grafana | `http://10.7.236.181:3000` |
| Prometheus | `http://10.7.236.181:9090` |
| Node Exporter (VM) | `http://10.7.236.181:9100/metrics` |
| Node Exporter (Proxmox) | `http://10.7.236.199:9100/metrics` |

![Adresses des services](images/etape-06-adresses-services.png)

## 💻 Commandes utilisées

```bash
# Sur le nœud Proxmox (root)
systemctl status prometheus-node-exporter     # vérifier Node Exporter

# Sur la VM Ubuntu
sudo systemctl restart prometheus             # redémarrer Prometheus
sudo systemctl status prometheus              # vérifier Prometheus
```

## ⚠️ Pour que les images s'affichent sur GitHub

Le fichier `README.md` doit être à la **racine du dépôt** et le dossier `images/` (avec les 6 fichiers `.png`) doit être téléversé **au même niveau**, avec exactement les mêmes noms (minuscules, sans espaces). Si seules les légendes s'affichent sans les images, c'est que le dossier `images/` n'a pas été poussé sur GitHub.
