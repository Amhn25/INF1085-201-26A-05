# 📊 6.Projects — Serveur de monitoring avec Prometheus et Grafana

| | |
|---|---|
| **Étudiant** | Madjid Bouamara |
| **Matricule** | 300157424 |
| **Cours** | INF1085 — Administration Linux |
| **VM** | 105 `VM-300157424` — Ubuntu Server 24.04.5 — `10.7.236.193` |
| **Grafana** | http://10.7.236.193:3000 |

---

## 🎯 Présentation du projet

J'ai installé sur ma VM un **serveur de monitoring** qui surveille en temps réel l'état du système Linux : CPU, mémoire, disque, réseau, uptime. Ce projet répond au RAC 3 du cours : *surveiller les performances et l'état du système*.

| Outil | Version | Port | Rôle |
|---|---|---|---|
| **Node Exporter** | paquet Ubuntu | `9100` | Lit les métriques du noyau Linux (`/proc`, `/sys`) et les expose en HTTP |
| **Prometheus** | 2.45.3 | `9090` | Interroge Node Exporter à intervalle régulier et stocke les métriques (base de séries temporelles) |
| **Grafana** | 13.3.2 | `3000` | Interroge Prometheus et affiche les tableaux de bord |

## 🏗️ Architecture

```text
            VM-300157424 (10.7.236.193)
┌──────────────────────────────────────────────────┐
│                                                  │
│  Noyau Linux ──► Node Exporter :9100             │
│                        ▲                         │
│                        │ collecte toutes les 15 s│
│                  Prometheus :9090                │
│                        ▲                         │
│                        │ requêtes PromQL         │
│                   Grafana :3000                  │
└────────────────────────┬─────────────────────────┘
                         │ HTTP
                  Navigateur (mon PC)
```

---

## 1️⃣ Installation de Prometheus et Node Exporter

Connexion à la VM depuis PowerShell : `ssh ubuntu@10.7.236.193`

```bash
sudo apt update
sudo apt install -y prometheus prometheus-node-exporter
systemctl status prometheus prometheus-node-exporter --no-pager | grep -E "●|Active"
```

![Installation Prometheus](images/01-install-prometheus.png)

Les deux services sont `active (running)` et démarrent automatiquement avec la VM (*enabled*). La configuration d'Ubuntu (`/etc/prometheus/prometheus.yml`) contient déjà deux cibles :

| job | cible | intervalle |
|---|---|---|
| `prometheus` | `localhost:9090` | 5 s |
| `node` | `localhost:9100` | 15 s |

---

## 2️⃣ Installation de Grafana

Grafana n'est pas dans les dépôts d'Ubuntu. J'ai ajouté le **dépôt officiel de Grafana**, avec sa clé GPG :

```bash
sudo apt install -y apt-transport-https wget gpg
sudo mkdir -p /etc/apt/keyrings
wget -q -O - https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/grafana.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | sudo tee /etc/apt/sources.list.d/grafana.list
sudo apt update
sudo apt install -y grafana
sudo systemctl enable --now grafana-server
```

| Commande | Rôle |
|---|---|
| `gpg --dearmor` → `/etc/apt/keyrings/grafana.gpg` | Enregistre la clé qui permet à `apt` de vérifier que les paquets viennent bien de Grafana |
| `signed-by=…` | Limite cette clé au seul dépôt Grafana (bonne pratique de sécurité) |
| `systemctl enable --now` | Démarre le service **et** l'active au démarrage. Le paquet ne le démarre pas tout seul (« NOT starting on installation ») |

![Installation Grafana](images/02-install-grafana.png)

---

## 3️⃣ Vérification de Prometheus

> 💡 **Problème rencontré :** `http://10.7.236.193:9090/targets` renvoie **404 page not found**. Le paquet Prometheus d'Ubuntu est compilé **sans l'interface web**. Le serveur fonctionne pourtant : j'ai vérifié les cibles par l'**API**.

```text
http://10.7.236.193:9090/api/v1/targets?state=active
```

Les deux cibles `node` et `prometheus` sont en `"health":"up"` :

![Prometheus targets](images/03-prometheus-targets.png)

---

## 4️⃣ Configuration de Grafana

1. `http://10.7.236.193:3000`, connexion avec `admin` / `admin`, puis **changement du mot de passe par défaut**.
2. **Connections → Data sources → Add → Prometheus**, URL `http://localhost:9090`, puis **Save & test**.

![Data source](images/04-datasource-ok.png)

3. **Dashboards → New → Import**, ID **1860** (*Node Exporter Full*, tableau de bord communautaire de Grafana.com).

![Import 1860](images/05-import-1860.png)

---

## 5️⃣ Résultat : tableau de bord de ma VM

![Dashboard](images/06-dashboard.png)

| Indicateur | Valeur |
|---|---|
| Nodename | `vm-300157424` |
| CPU Cores / RAM / Swap | 2 / 4 Gio / 3 Gio |
| RootFS | 15 Gio, utilisé à 60 % |
| Utilisation de la RAM | ≈ 20 % |
| Uptime | ≈ 2 h |

---

## 6️⃣ Test : le monitoring détecte une charge CPU

Pour prouver que la surveillance fonctionne, j'ai saturé les 2 cœurs pendant 90 secondes :

```bash
for i in 1 2; do timeout 90 yes > /dev/null & done
sleep 5; top -bn1 | head -12
ss -tlnp | grep -E "9090|9100|3000"
```

- `top` montre `0.0 id` (0 % d'inactivité) et deux processus `yes` ;
- `ss` montre les trois services à l'écoute sur **9090**, **9100** et **3000**.

![Test de charge](images/07-test-charge.png)

Dans Grafana, après **Refresh**, la jauge **CPU Busy** passe à **79 %** et le graphique **CPU Basic** fait un **pic vers 100 % à 17 h 01**, exactement au moment du test. La charge redescend toute seule après 90 s grâce à `timeout`.

![Pic CPU dans Grafana](images/08-pic-cpu-grafana.png)

---

## 🔐 Sécurité

- Le mot de passe par défaut de Grafana (`admin`/`admin`) a été changé dès la première connexion.
- Le dépôt Grafana est vérifié par une clé GPG (`signed-by`).
- Les ports 9090 et 9100 n'ont pas besoin d'être exposés : seul Grafana (3000) sert à l'utilisateur. Une amélioration possible serait de les limiter à `localhost` avec `ufw`.

## 🚀 Améliorations possibles

- Ajouter des **alertes** Grafana (par exemple CPU > 90 % pendant 5 min, ou disque > 85 %) envoyées par courriel ;
- surveiller **plusieurs VM** en ajoutant leur Node Exporter dans `prometheus.yml` ;
- mettre Grafana derrière **Nginx en HTTPS**.

## ✅ Conclusion

Ma VM héberge une chaîne complète de monitoring : **Node Exporter** collecte les métriques du système, **Prometheus** les stocke et **Grafana** les affiche. Le test de charge montre que l'outil détecte en temps réel un problème de performance, ce qu'un administrateur Linux doit savoir faire pour diagnostiquer un serveur.
