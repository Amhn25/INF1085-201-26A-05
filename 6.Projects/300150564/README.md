# 📊 Projet — Monitoring Linux et Proxmox VE

## 👨‍💻 Informations

| Information | Détail |
|---|---|
| Étudiant | Ouassim Ahmed Benamira |
| Numéro étudiant | 300150564 |
| Cours | INF1085 — Administration Linux |
| Session | Automne 2026 |
| Projet | Monitoring avec Grafana et Prometheus |
| Date de début | 26 novembre 2026 |
| Dernière mise à jour | 4 décembre 2026 |
| Statut | 🟢 Fonctionnel |

---

## 📌 Présentation générale

Ce projet consiste à mettre en place une infrastructure de monitoring Linux permettant de surveiller les ressources informatiques à l'aide de Prometheus et Grafana.

Le projet est divisé en deux parties :

- **Partie 1 :** Monitoring d'une machine virtuelle Ubuntu.
- **Partie 2 :** Monitoring du serveur physique Proxmox et de toutes ses machines virtuelles.

## 🛠️ Technologies utilisées

| Technologie | Fonction |
|---|---|
| Ubuntu Server | Système d'exploitation de la VM |
| Debian Linux | Système de base de Proxmox |
| Proxmox VE | Plateforme de virtualisation |
| Node Exporter | Collecte des métriques Linux |
| Prometheus | Collecte et stockage des métriques |
| Grafana | Visualisation des métriques |
| PVE Exporter | Collecte des métriques Proxmox |
| Python | Environnement de PVE Exporter |
| SSH | Administration à distance |
| Systemd | Gestion des services |
| UFW | Pare-feu de la VM Ubuntu |
| GitHub | Documentation du projet |

---

# 🐧 Partie 1 — Monitoring de la machine virtuelle Ubuntu

## 1. 🎯 Objectif

L'objectif de cette première partie est de mettre en place un serveur de monitoring permettant de surveiller les ressources d'une machine virtuelle Ubuntu.

Les ressources surveillées sont :

- Utilisation du processeur.
- Utilisation de la mémoire vive.
- Espace disque.
- Trafic réseau.
- Mémoire SWAP.
- Charge du système.
- Temps de fonctionnement du serveur.

---

## 2. 🏗️ Architecture du projet

```mermaid
flowchart LR
    A["Ubuntu Server"] --> B["Node Exporter :9100"]
    B -->|"Métriques"| C["Prometheus :9090"]
    C -->|"PromQL"| D["Grafana :3000"]
    D --> E["Navigateur Web"]
    F["Administrateur SSH :22"] --> A
```

---

## 3. 🖥️ Environnement technique

| Paramètre | Valeur |
|---|---|
| Nom de la machine | ouassim |
| VMID | 125 |
| Système | Ubuntu 24.04.5 LTS |
| Adresse IP | 10.7.236.165 |
| Masque réseau | /23 |
| Interface réseau | ens18 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |
| CPU | 1 vCPU |
| RAM | 4 Gio |
| Disque virtuel | 32 Gio |
| Partition système | 15 Gio |
| SWAP | Environ 3 Gio |

La machine virtuelle Ubuntu était déjà installée dans Proxmox avant le début du projet.

---

## 4. 🔑 Connexion SSH et accès root

Connexion depuis PowerShell :

```powershell
ssh ouassim@10.7.236.165
```

Passage en administrateur :

```bash
sudo -i
whoami
hostname
```

![Accès root](images/01-acces-root.png)

### Vérification du système

```bash
cat /etc/os-release
ip -br a
free -h
df -h /
```

![Informations Ubuntu](images/02-informations-ubuntu.png)

---

## 5. 🔐 Configuration de la clé SSH du professeur

Vérification des clés publiques présentes dans les fichiers authorized_keys :

```bash
ssh-keygen -lf /root/.ssh/authorized_keys
ssh-keygen -lf /home/ouassim/.ssh/authorized_keys
```

![Vérification des clés](images/03-verification-cles-ssh.png)

Le fichier authorized_keys du compte root était initialement vide.

```bash
ls -l /root/.ssh/authorized_keys
wc -l /root/.ssh/authorized_keys
```

![Fichier root vide](images/04-cle-root-vide.png)

La clé publique du professeur était déjà présente dans le compte ouassim.

Elle a été ajoutée au compte root.

```bash
mkdir -p /root/.ssh
chmod 700 /root/.ssh

cat /home/ouassim/.ssh/authorized_keys >> /root/.ssh/authorized_keys

chmod 600 /root/.ssh/authorized_keys
chown -R root:root /root/.ssh
```

### Vérification

```bash
ssh-keygen -lf /root/.ssh/authorized_keys

sshd -T | grep -E 'permitrootlogin|pubkeyauthentication'
```

Résultat :

```text
permitrootlogin without-password
pubkeyauthentication yes
```

![Clé du professeur](images/05-cle-professeur-root.png)

L'authentification SSH du compte root par mot de passe est interdite sur la VM Ubuntu.

L'authentification par clé publique est autorisée.

La connexion réelle du professeur reste à confirmer.

---

## 6. 📡 Installation de Node Exporter

Node Exporter permet de récupérer les métriques du système Linux.

### Installation

```bash
apt update
apt install -y prometheus-node-exporter
systemctl enable --now prometheus-node-exporter
```

### Vérification

```bash
systemctl status prometheus-node-exporter --no-pager
ss -lntp | grep 9100
```

### Consultation des métriques

```bash
curl -s http://localhost:9100/metrics
```

| Métrique | Description |
|---|---|
| node_cpu_seconds_total | Activité du processeur |
| node_memory_MemAvailable_bytes | Mémoire disponible |
| node_filesystem_avail_bytes | Espace disque disponible |
| node_network_receive_bytes_total | Données réseau reçues |
| node_network_transmit_bytes_total | Données réseau envoyées |

Le service fonctionne sur le port 9100.

---

## 7. 📈 Installation de Prometheus

Prometheus collecte et stocke les métriques fournies par Node Exporter.

### Installation

```bash
apt install -y prometheus
systemctl enable --now prometheus
```

### Vérification

```bash
systemctl status prometheus --no-pager
prometheus --version
```

Version installée : **2.45.3+ds**.

### Configuration de la collecte

Fichier principal :

```text
/etc/prometheus/prometheus.yml
```

Configuration de Node Exporter :

```yaml
- job_name: node
  scrape_interval: 15s
  static_configs:
    - targets:
        - localhost:9100
```

Prometheus collecte également ses propres métriques sur le port 9090.

### Vérification de l'API

```bash
curl -s http://localhost:9090/api/v1/targets | python3 -m json.tool
```

![API Prometheus](images/06-prometheus-api-targets.png)

Les deux cibles retournent un état UP.

---

## 8. 🔧 Résolution du problème HTTP 404

Lors du premier accès à Prometheus, l'adresse suivante retournait une erreur 404 :

```text
http://10.7.236.165:9090/targets
```

![Erreur 404](images/07-erreur-404.png)

### Diagnostic

```bash
ss -lntp | grep 9090
systemctl status prometheus
prometheus --version
cat /etc/default/prometheus
```

L'API Prometheus fonctionnait correctement.

Le problème concernait le chemin d'accès à l'interface Web.

### Solution

Utilisation de l'interface classique :

```text
http://10.7.236.165:9090/classic/targets
```

![Prometheus Targets](images/08-prometheus-targets.png)

| Cible | État |
|---|---|
| Node Exporter | 🟢 UP |
| Prometheus | 🟢 UP |

Le problème a été résolu sans réinstaller Prometheus.

---

## 9. 📊 Installation de Grafana

Grafana permet de transformer les métriques collectées en graphiques interactifs.

### Installation

Après configuration du dépôt officiel Grafana :

```bash
apt update
apt install -y grafana
```

### Activation

```bash
systemctl daemon-reload
systemctl enable --now grafana-server
systemctl status grafana-server --no-pager
```

![Service Grafana](images/08b-grafana-service.png)

Version installée : **Grafana 13.3.2**.

### Accès à l'interface Web

```text
http://10.7.236.165:3000
```

![Connexion Grafana](images/09-grafana-login.png)

Le mot de passe administrateur initial a été modifié.

Aucun mot de passe n'est publié dans cette documentation.

---

## 10. 🔗 Connexion de Grafana à Prometheus

Dans Grafana :

1. Ouvrir Connections.
2. Sélectionner Data sources.
3. Ajouter Prometheus.
4. Configurer l'adresse du serveur.
5. Cliquer sur Save & test.

Adresse utilisée :

```text
http://localhost:9090
```

![Connexion Prometheus](images/10-grafana-prometheus-connection.png)

Résultat :

> Successfully queried the Prometheus API.

La communication entre Grafana et Prometheus fonctionne correctement.

---

## 11. 📉 Configuration du tableau de bord

Le dashboard communautaire Node Exporter Full, publié par rfmoz, a été utilisé.

| Paramètre | Valeur |
|---|---|
| Dashboard ID | 1860 |
| Nom | Node Exporter Full |
| Data source | prometheus |
| Job | node |
| Nodename | ouassim |
| Instance | localhost:9100 |

### Importation

1. Ouvrir Dashboards.
2. Cliquer sur New.
3. Sélectionner Import.
4. Entrer l'identifiant 1860.
5. Cliquer sur Load.
6. Sélectionner Prometheus.
7. Cliquer sur Import.

![Importation du dashboard](images/10b-import-dashboard.png)

### Résultat

![Dashboard Grafana](images/11-grafana-dashboard.png)

| Indicateur | Valeur observée |
|---|---:|
| CPU | 5,1 % |
| RAM utilisée | 21,1 % |
| Disque système utilisé | 62,9 % |
| SWAP utilisée | 0 % |
| CPU disponibles | 1 |
| RAM totale | 4 Gio |
| Uptime | Environ 2 semaines |

Les métriques affichées correspondent à la machine virtuelle Ubuntu.

---

## 12. 🧪 Test de charge CPU

Afin de vérifier le fonctionnement dynamique du monitoring, une charge temporaire a été générée sur le processeur de la VM Ubuntu.

```bash
timeout 60s yes > /dev/null
```

Cette commande sollicite le processeur pendant une durée maximale de 60 secondes.

### Pendant le test

![Test de charge CPU](images/12-test-charge-cpu.png)

Le CPU atteint 57,1 % sur cette première capture.

![Charge CPU](images/12b-charge-cpu-60.png)

Une utilisation de 60,1 % est également observée.

### Observation sur cinq minutes

![Période cinq minutes](images/12c-periode-cinq-minutes.png)

### Après le test

![Après le test CPU](images/13-apres-test-cpu.png)

### Résultats

| Phase | Utilisation CPU |
|---|---:|
| Avant le test | 5,1 % |
| Pendant le test | 60,1 % |
| Après le test | 3,4 % |

```mermaid
xychart-beta
    title "Utilisation du CPU de la VM Ubuntu"
    x-axis ["Avant", "Pendant", "Après"]
    y-axis "CPU (%)" 0 --> 100
    bar [5.1, 60.1, 3.4]
```

Le test démontre que le système détecte les variations de charge du processeur.

---

## 13. ✅ Validation des services Ubuntu

```bash
systemctl is-active prometheus-node-exporter prometheus grafana-server

systemctl is-enabled prometheus-node-exporter prometheus grafana-server

ss -lntp | grep -E ':(3000|9090|9100)\b'

df -h /
```

![Validation des services](images/14-validation-services.png)

| Service | État | Démarrage automatique |
|---|---|---|
| Node Exporter | 🟢 Active | Enabled |
| Prometheus | 🟢 Active | Enabled |
| Grafana | 🟢 Active | Enabled |

### Stockage après installation

| Indicateur | Valeur |
|---|---|
| Partition système | 15 Gio |
| Espace utilisé | 8,5 Gio |
| Espace disponible | 5,5 Gio |
| Taux d'utilisation | 61 % |

---

## 14. 🛡️ Sécurité du serveur Ubuntu

### Vérification des comptes de service

```bash
ps -eo user,comm | grep -E 'prometheus|grafana'

ufw status

sshd -T | grep -E 'permitrootlogin|pubkeyauthentication'
```

![Vérification de sécurité](images/15-verification-securite.png)

Les services Prometheus, Node Exporter et Grafana utilisent des comptes dédiés.

Ils ne sont pas exécutés directement avec le compte root.

### Vérification des connexions réseau

```bash
ss -tnp state established '( sport = :22 or sport = :3000 )'
```

![Connexions réseau](images/15b-connexions-reseau.png)

Cette vérification permet de confirmer que le poste client appartient au sous-réseau autorisé.

---

## 15. 🔥 Configuration du pare-feu UFW

Le pare-feu était initialement désactivé.

Les règles suivantes ont été configurées :

```bash
ufw default deny incoming
ufw default allow outgoing

ufw allow 22/tcp

ufw allow from 10.7.236.0/23 to any port 3000 proto tcp
ufw allow from 10.7.236.0/23 to any port 9090 proto tcp
ufw allow from 10.7.236.0/23 to any port 9100 proto tcp

ufw enable
ufw status verbose
```

![Pare-feu UFW](images/16-firewall-ufw.png)

| Port | Service | Accès autorisé |
|---|---|---|
| 22/TCP | SSH | Toutes les adresses |
| 3000/TCP | Grafana | 10.7.236.0/23 |
| 9090/TCP | Prometheus | 10.7.236.0/23 |
| 9100/TCP | Node Exporter | 10.7.236.0/23 |
| Autres connexions entrantes | — | Refusées par défaut |

Le port SSH reste accessible afin de préserver l'accès administratif.

---

## 16. 🌐 Validation réseau depuis Windows

```powershell
22,3000,9090,9100 | ForEach-Object {
    Test-NetConnection 10.7.236.165 -Port $_ |
    Select-Object RemotePort,TcpTestSucceeded
}
```

![Validation réseau](images/17-validation-reseau.png)

| Port | Résultat |
|---|---|
| 22 | ✅ True |
| 3000 | ✅ True |
| 9090 | ✅ True |
| 9100 | ✅ True |

Les quatre tests de connectivité TCP ont réussi.

---

## 17. 📋 Bilan de la première partie

- [x] Préparation de la VM Ubuntu.
- [x] Configuration de l'accès SSH.
- [x] Ajout de la clé publique du professeur.
- [x] Installation de Node Exporter.
- [x] Installation de Prometheus.
- [x] Installation de Grafana.
- [x] Connexion de Grafana à Prometheus.
- [x] Importation du dashboard.
- [x] Test de charge CPU.
- [x] Configuration du pare-feu UFW.
- [x] Validation des services.
- [x] Validation de la connectivité réseau.
- [x] Documentation avec captures d'écran.

---

## 18. 🚀 Améliorations de la première partie

- Configurer HTTPS.
- Configurer des alertes CPU et RAM.
- Configurer des alertes pour l'espace disque.
- Renforcer les mots de passe administratifs.
- Restreindre davantage les accès réseau.
- Vérifier la persistance des services après redémarrage.
- Appliquer la mise à jour du noyau lors d'une maintenance.
- Confirmer la connexion SSH réelle du professeur.

---

## 19. 📚 Références de la première partie

- [Ubuntu Server](https://ubuntu.com/server)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [Node Exporter](https://github.com/prometheus/node_exporter)
- [Grafana Documentation](https://grafana.com/docs/)
- [Node Exporter Full — Dashboard 1860](https://grafana.com/grafana/dashboards/1860-node-exporter-full/)

---

## 20. 📝 Conclusion de la première partie

Cette première partie m'a permis de mettre en place une solution de monitoring Linux avec Node Exporter, Prometheus et Grafana.

J'ai appris à installer et administrer des services Linux, à collecter des métriques, à configurer des tableaux de bord et à diagnostiquer des problèmes d'accès Web.

Le test de charge CPU a démontré que le système détecte les variations d'utilisation des ressources.

La configuration du pare-feu UFW permet également de limiter les accès réseau.

---

# 🖥️ Partie 2 — Monitoring du serveur physique Proxmox

| Information | Détail |
|---|---|
| Serveur | server197 |
| Adresse IP | 10.7.236.197 |
| Plateforme | Proxmox VE 9.2.2 |
| Date de réalisation | 4 décembre 2026 |
| Machines virtuelles détectées | 8 |
| Statut | 🟢 Fonctionnel |

---

## 21. 🎯 Objectif de l'extension

À la suite de la première partie du projet, le professeur m'a demandé d'étendre le monitoring directement au serveur physique Proxmox afin de superviser toutes les machines virtuelles hébergées.

L'objectif est de surveiller :

- Le processeur du serveur physique.
- La mémoire vive du serveur.
- Les espaces de stockage.
- Le trafic réseau.
- L'état des machines virtuelles.
- L'utilisation CPU des VM.
- L'utilisation RAM des VM.
- Les opérations de lecture et d'écriture sur les disques.
- Le temps de fonctionnement des ressources.

Les services de monitoring sont installés directement sur Proxmox.

---

## 22. 🏗️ Architecture du monitoring Proxmox

```mermaid
flowchart TB
    subgraph PVE["Serveur physique Proxmox — server197"]
        A["CPU - RAM - Stockage - Réseau"]
        B["8 machines virtuelles"]
        C["API Proxmox :8006"]
        D["Node Exporter :9100"]
        E["PVE Exporter :9221"]
        F["Prometheus :9090"]
        G["Grafana :3000"]

        A --> D
        B --> C
        C --> E
        D --> F
        E --> F
        F --> G
    end

    G -->|"Tunnel SSH :22"| H["PowerShell Windows"]
    H --> I["Navigateur Chrome"]
```

| Composant | Fonction |
|---|---|
| Node Exporter | Métriques Linux du serveur physique |
| PVE Exporter | Métriques spécifiques à Proxmox |
| Prometheus | Collecte et stockage des métriques |
| Grafana | Visualisation des données |
| API Proxmox | Informations sur les VM et les stockages |
| SSH | Accès distant sécurisé |
| Systemd | Gestion des services permanents |

---

## 23. 🖥️ Caractéristiques du serveur physique

| Paramètre | Valeur |
|---|---|
| Nom du serveur | server197 |
| Adresse IP | 10.7.236.197 |
| Version Proxmox | 9.2.2 |
| Noyau Linux | 7.0.2-6-pve |
| Système de base | Debian Linux |
| Architecture | x86_64 |
| Processeur | Intel Xeon E5540 |
| Fréquence | 2,53 GHz |
| Processeurs physiques | 2 |
| Cœurs physiques | 8 |
| Processeurs logiques | 16 |
| RAM totale | Environ 63 Gio |
| SWAP | 8 Gio |
| Partition système | Environ 76 Gio |

### Vérification du serveur

```bash
hostname
whoami
pveversion
lscpu
free -h
df -h /
qm list
```

![Caractéristiques du serveur Proxmox](images/18-proxmox-caracteristiques.png)

---

## 24. 🔑 Connexion SSH à Proxmox

### Connexion avec le compte personnel

```powershell
ssh -i "$HOME\.ssh\ma_cle.pk" B300150564@10.7.236.197
```

### Connexion administrative

Pour effectuer les installations système demandées :

```powershell
ssh root@10.7.236.197
```

### Vérification

```bash
hostname
whoami
```

Résultat :

```text
server197
root
```

Le compte root a été utilisé pour les opérations d'installation et de configuration système.

Le compte personnel est utilisé pour l'accès au monitoring par tunnel SSH.

---

## 25. 🌐 Diagnostic des problèmes SSH

Durant la réalisation du projet, la connexion SSH au serveur physique était intermittente.

L'erreur suivante était observée :

```text
ssh: connect to host 10.7.236.197 port 22: Connection timed out
```

### Tests réalisés depuis PowerShell

```powershell
ping 10.7.236.197

Test-NetConnection 10.7.236.197 -Port 22

Test-NetConnection 10.7.236.197 -Port 8006

arp -a
```

### Tests réalisés depuis Ubuntu

```bash
ping -c 4 10.7.236.197

nc -vz -w 5 10.7.236.197 22

ip neigh show 10.7.236.197

ip route
```

Le serveur répondait au ping, mais certains accès TCP échouaient.

Un conflit d'adresse IP a été envisagé, sans pouvoir être confirmé.

La connexion SSH est redevenue accessible par la suite.

Aucune modification de l'adresse IP du serveur ni aucun redémarrage du serveur physique n'a été effectué pour résoudre ce problème.

---

## 26. 📦 Installation de Node Exporter et Prometheus

### Vérification des paquets

```bash
apt-cache policy prometheus prometheus-node-exporter
```

![Paquets disponibles](images/19-proxmox-paquets-disponibles.png)

### Simulation avant installation

```bash
apt-get -s install --no-install-recommends \
  prometheus-node-exporter prometheus
```

La simulation permet de vérifier les dépendances avant de modifier le serveur partagé.

### Installation

```bash
apt-get install --no-install-recommends \
  prometheus-node-exporter prometheus
```

![Installation Prometheus](images/20-proxmox-installation-prometheus.png)

### Activation des services

```bash
systemctl enable --now prometheus-node-exporter
systemctl enable --now prometheus
```

### Vérification

```bash
systemctl is-active prometheus-node-exporter prometheus

systemctl is-enabled prometheus-node-exporter prometheus
```

![Services Prometheus](images/21-proxmox-services-prometheus.png)

| Service | Version du paquet |
|---|---|
| Node Exporter | 1.9.0-1+b4 |
| Prometheus | 2.53.3+ds1-2 |

Les deux services sont actifs.

---

## 27. 🛡️ Sécurisation des ports de monitoring

Les interfaces de monitoring sont limitées à l'adresse locale :

```text
127.0.0.1
```

Les fichiers de configuration utilisés sont :

```text
/etc/default/prometheus
/etc/default/prometheus-node-exporter
```

### Paramètres d'écoute

Pour Prometheus :

```bash
ARGS="--web.listen-address=127.0.0.1:9090"
```

Pour Node Exporter :

```bash
ARGS="--web.listen-address=127.0.0.1:9100"
```

### Vérification

```bash
ss -lntp | grep -E ':(9090|9100)\b'
```

![Ports locaux](images/22-proxmox-ports-locaux.png)

Les ports de monitoring ne sont pas directement accessibles depuis les autres machines du réseau.

---

## 28. 📈 Validation initiale de Prometheus

Prometheus collecte initialement deux catégories de métriques :

- Les métriques du serveur physique.
- Ses propres métriques.

### Vérification

```bash
curl -fsS http://127.0.0.1:9090/api/v1/targets
```

![Cibles initiales](images/23-proxmox-targets-initiaux.png)

| Cible | Port | État |
|---|---:|---|
| Node Exporter | 9100 | 🟢 UP |
| Prometheus | 9090 | 🟢 UP |

### Exemple de métrique mémoire

```bash
curl -fsS http://127.0.0.1:9100/metrics \
  | grep '^node_memory_MemTotal_bytes'
```

Résultat :

```text
node_memory_MemTotal_bytes 6.7513184256e+10
```

Cette valeur correspond à la mémoire physique du serveur.

---

## 29. 🔐 Création d'un compte API en lecture seule

Afin de récupérer les informations spécifiques à Proxmox, un compte API dédié a été utilisé.

| Paramètre | Valeur |
|---|---|
| Utilisateur | monitoring@pve |
| Token | prometheus |
| Rôle | PVEAuditor |
| Chemin ACL | / |
| Séparation des privilèges | Activée |
| Accès | Lecture seule |

Le rôle PVEAuditor permet de consulter les ressources Proxmox sans autoriser leur modification.

### Configuration du compte

```bash
pveum user add monitoring@pve

pveum acl modify / \
  --users monitoring@pve \
  --roles PVEAuditor
```

### Configuration du token

Le token API a été créé avec séparation des privilèges.

Les permissions du token ont également été configurées :

```bash
pveum acl modify / \
  --tokens 'monitoring@pve!prometheus' \
  --roles PVEAuditor
```

### Vérification

```bash
pveum user token list monitoring@pve

pveum acl list | grep monitoring
```

![Compte API auditeur](images/24-proxmox-compte-auditeur.png)

Le secret du token API n'est pas publié.

---

## 30. 🐍 Installation de PVE Exporter

PVE Exporter permet de collecter les métriques des machines virtuelles et des ressources Proxmox à travers son API.

### Vérification de Python

```bash
python3 --version
```

Version disponible :

```text
Python 3.13.5
```

### Environnement Python dédié

```text
/opt/pve-exporter/
```

L'utilisation d'un environnement dédié permet d'isoler les dépendances Python de PVE Exporter du système Proxmox.

### Installation de pip

L'installation classique de python3-venv aurait entraîné la mise à jour de plusieurs paquets Python du système.

Une méthode alternative a donc été utilisée afin de limiter les modifications du serveur partagé.

```bash
mkdir -p /opt/pve-exporter/downloads

cd /opt/pve-exporter/downloads

apt download python3-pip-whl
```

Extraction du paquet téléchargé :

```bash
dpkg-deb -x \
  python3-pip-whl_25.1.1+dfsg-1_all.deb \
  extracted
```

Installation de pip dans l'environnement Python dédié :

```bash
PYTHONPATH=/opt/pve-exporter/downloads/extracted/usr/share/python-wheels/pip-25.1.1-py3-none-any.whl \
  /opt/pve-exporter/bin/python -m pip install --no-index \
  /opt/pve-exporter/downloads/extracted/usr/share/python-wheels/pip-25.1.1-py3-none-any.whl
```

### Vérification

```bash
/opt/pve-exporter/bin/python -m pip --version
```

### Installation de PVE Exporter

La première tentative d'installation a rencontré des problèmes DNS et des délais de téléchargement.

```bash
/opt/pve-exporter/bin/python -m pip install \
  --timeout 15 \
  --retries 1 \
  prometheus-pve-exporter
```

L'installation a finalement été menée à terme après résolution des difficultés de téléchargement.

### Vérification de l'exécutable

```bash
/opt/pve-exporter/bin/pve_exporter --help
```

---

## 31. ⚙️ Configuration de PVE Exporter

Le fichier de configuration est situé dans :

```text
/etc/prometheus/pve.yml
```

Structure de la configuration :

```yaml
default:
  user: monitoring@pve
  token_name: prometheus
  token_value: "<SECRET_NON_PUBLIE>"
  verify_ssl: true
```

Le secret réel est conservé sur le serveur.

### Exemples de métriques

| Métrique | Description |
|---|---|
| pve_up | État des ressources |
| pve_cpu_usage_ratio | Utilisation du processeur |
| pve_memory_usage_bytes | Mémoire utilisée |
| pve_memory_size_bytes | Mémoire totale |
| pve_disk_usage_bytes | Espace disque utilisé |
| pve_uptime_seconds | Temps de fonctionnement |

---

## 32. 🔧 Résolution du problème SSL

Lors du premier test de PVE Exporter, une erreur de certificat SSL est apparue.

```text
SSL: CERTIFICATE_VERIFY_FAILED
```

![Erreur SSL](images/25-proxmox-erreur-ssl.png)

### Cause

Le certificat HTTPS de Proxmox est signé par une autorité de certification interne.

Cette autorité n'était pas reconnue automatiquement par l'environnement Python.

### Diagnostic

```bash
ls -l /etc/pve/pve-root-ca.pem
```

```bash
openssl x509 \
  -in /etc/pve/local/pve-ssl.pem \
  -noout -subject -issuer -ext subjectAltName
```

Le certificat contient notamment les noms et adresses suivants :

```text
localhost
server197
server197.labinfo.local
127.0.0.1
10.7.236.197
```

### Solution

Utilisation de l'autorité de certification Proxmox :

```bash
REQUESTS_CA_BUNDLE=/etc/pve/pve-root-ca.pem
```

La vérification SSL reste activée :

```yaml
verify_ssl: true
```

Cette méthode permet de conserver une communication HTTPS vérifiée avec l'API Proxmox.

---

## 33. 🔧 Résolution du problème d'authentification API

Après la correction du certificat SSL, une erreur d'authentification est apparue.

```text
401 Unauthorized: Authentication failed
```

![Erreur d'authentification](images/26-proxmox-erreur-authentification.png)

### Diagnostic

Les éléments suivants ont été vérifiés :

- Existence du compte API.
- Existence du token.
- Permissions du compte.
- Permissions du token.
- Configuration YAML.
- Correspondance du secret API.

### Solution

Le token a été régénéré et son secret a été enregistré automatiquement dans le fichier YAML.

Cette méthode évite les erreurs de copie manuelle.

Les permissions ont ensuite été réappliquées :

```bash
pveum acl modify / \
  --tokens 'monitoring@pve!prometheus' \
  --roles PVEAuditor
```

L'authentification a ensuite fonctionné correctement.

---

## 34. 👤 Création d'un compte système dédié

Afin de ne pas exécuter PVE Exporter avec les privilèges root, un compte système dédié a été créé.

```bash
useradd --system \
  --no-create-home \
  --shell /usr/sbin/nologin \
  pve-exporter
```

### Vérification

```bash
id pve-exporter
```

![Compte de service](images/27-proxmox-compte-service.png)

### Configuration des permissions

```bash
chown root:pve-exporter /etc/prometheus/pve.yml

chmod 640 /etc/prometheus/pve.yml
```

Copie du certificat public :

```bash
install -m 644 \
  /etc/pve/pve-root-ca.pem \
  /opt/pve-exporter/pve-root-ca.pem
```

### Vérification des accès

```bash
runuser -u pve-exporter -- \
  test -r /etc/prometheus/pve.yml \
  && echo "Configuration OK"
```

```bash
runuser -u pve-exporter -- \
  test -r /opt/pve-exporter/pve-root-ca.pem \
  && echo "Certificat OK"
```

![Permissions du service](images/28-proxmox-permissions-service.png)

Résultat :

```text
Configuration OK
Certificat OK
```

---

## 35. ⚙️ Création du service Systemd

PVE Exporter doit continuer à fonctionner même après la fermeture de la connexion SSH.

Un service permanent a donc été créé.

Fichier :

```text
/etc/systemd/system/pve-exporter.service
```

Configuration :

```ini
[Unit]
Description=Prometheus Proxmox VE Exporter
After=network-online.target pveproxy.service
Wants=network-online.target

[Service]
Type=simple
User=pve-exporter
Group=pve-exporter
Environment=REQUESTS_CA_BUNDLE=/opt/pve-exporter/pve-root-ca.pem
ExecStart=/opt/pve-exporter/bin/pve_exporter --config.file=/etc/prometheus/pve.yml --web.listen-address=127.0.0.1:9221
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true

[Install]
WantedBy=multi-user.target
```

### Activation

```bash
systemctl daemon-reload

systemctl enable --now pve-exporter
```

### Vérification

```bash
systemctl is-active pve-exporter

systemctl is-enabled pve-exporter

ss -lntp | grep ':9221'
```

Résultat :

```text
active
enabled
127.0.0.1:9221
```

PVE Exporter fonctionne désormais avec un compte système non privilégié.

---

## 36. 🧪 Validation des métriques Proxmox

### Test de collecte

```bash
curl -fsS --max-time 30 \
  'http://127.0.0.1:9221/pve?target=localhost&module=default' \
  | grep '^pve_up{'
```

Résultat :

```text
pve_up{id="node/server197"} 1.0
pve_up{id="qemu/100"} 1.0
pve_up{id="qemu/101"} 1.0
pve_up{id="qemu/102"} 1.0
pve_up{id="qemu/103"} 1.0
pve_up{id="qemu/104"} 1.0
pve_up{id="qemu/111"} 1.0
pve_up{id="qemu/125"} 1.0
pve_up{id="qemu/126"} 0.0
pve_up{id="storage/server197/local-lvm"} 1.0
pve_up{id="storage/server197/local"} 1.0
pve_up{id="storage/server197/nvme-storage"} 1.0
```

### Interprétation

| Valeur | Signification |
|---|---|
| 1.0 | Ressource active |
| 0.0 | Ressource inactive ou arrêtée |

Les huit machines virtuelles et les trois espaces de stockage sont détectés.

La VM 126 est arrêtée au moment de la vérification.

---

## 37. 🔗 Intégration de PVE Exporter dans Prometheus

### Sauvegarde de la configuration

```bash
cp /etc/prometheus/prometheus.yml \
  /etc/prometheus/prometheus.yml.bak
```

### Ajout de la cible Proxmox

Le job suivant a été ajouté dans la section scrape_configs :

```yaml
  - job_name: 'proxmox'
    metrics_path: /pve
    params:
      module: ['default']
      target: ['localhost']
    static_configs:
      - targets: ['127.0.0.1:9221']
```

### Validation de la syntaxe

```bash
promtool check config /etc/prometheus/prometheus.yml
```

![Configuration Prometheus](images/29-proxmox-configuration-prometheus.png)

### Application de la configuration

```bash
systemctl reload prometheus

systemctl is-active prometheus
```

### Vérification des cibles

```bash
curl -fsS http://127.0.0.1:9090/api/v1/targets \
  | python3 -c "import json,sys; [print(t['labels']['job'], t['health'], t['lastError']) for t in json.load(sys.stdin)['data']['activeTargets']]"
```

Résultat :

```text
node up
prometheus up
proxmox up
```

| Job | État |
|---|---|
| node | 🟢 UP |
| prometheus | 🟢 UP |
| proxmox | 🟢 UP |

Prometheus collecte maintenant les métriques Linux et Proxmox.

---

## 38. 📊 Installation de Grafana sur Proxmox

### Vérification de la connexion au dépôt

```bash
curl -I --connect-timeout 15 \
  --max-time 30 https://apt.grafana.com
```

Résultat :

```text
HTTP/2 200
```

### Vérification du port

```bash
ss -lntp | grep ':3000'
```

Le port 3000 était disponible avant l'installation.

### Téléchargement de la clé GPG

```bash
mkdir -p /etc/apt/keyrings

curl -fsSL --retry 3 \
  https://apt.grafana.com/gpg.key \
  -o /etc/apt/keyrings/grafana.asc

chmod 644 /etc/apt/keyrings/grafana.asc
```

### Vérification de la clé

```bash
gpg --show-keys --fingerprint \
  /etc/apt/keyrings/grafana.asc
```

### Ajout du dépôt officiel

```bash
echo "deb [signed-by=/etc/apt/keyrings/grafana.asc] https://apt.grafana.com stable main" \
  > /etc/apt/sources.list.d/grafana.list
```

### Actualisation du dépôt Grafana

```bash
apt-get update \
  -o Dir::Etc::sourcelist="sources.list.d/grafana.list" \
  -o Dir::Etc::sourceparts="-"
```

Cette méthode permet d'éviter les erreurs 401 provenant des dépôts Proxmox Enterprise lors de l'actualisation.

### Simulation

```bash
apt-get -s install --no-install-recommends grafana
```

![Dépôt Grafana](images/32-proxmox-depot-grafana.png)

### Installation

```bash
apt-get install --no-install-recommends --no-upgrade grafana
```

![Installation Grafana](images/33-proxmox-installation-grafana.png)

| Paramètre | Valeur |
|---|---|
| Version Grafana | 13.3.2 |
| Nouveaux paquets | 1 |
| Paquets mis à niveau | 0 |
| Paquets supprimés | 0 |

L'installation n'a pas nécessité de mise à niveau de Proxmox.

---

## 39. 🛡️ Configuration et activation de Grafana

### Sauvegarde

```bash
cp /etc/grafana/grafana.ini \
  /etc/grafana/grafana.ini.bak
```

### Configuration de l'adresse locale

```bash
sed -i 's/^;http_addr =.*/http_addr = 127.0.0.1/' \
  /etc/grafana/grafana.ini
```

### Activation du service

```bash
systemctl daemon-reload

systemctl enable --now grafana-server
```

### Vérification

```bash
systemctl is-active grafana-server

systemctl is-enabled grafana-server

ss -lntp | grep ':3000'
```

### Vérification de l'API Grafana

```bash
curl -fsS http://127.0.0.1:3000/api/health
```

Résultat :

```json
{
  "database": "ok",
  "version": "13.3.2"
}
```

![Validation Grafana](images/35-proxmox-grafana-service.png)

Grafana fonctionne directement sur le serveur physique Proxmox.

---

## 40. 🔒 Accès à Grafana par tunnel SSH

Grafana écoute uniquement sur l'adresse locale du serveur.

Pour accéder à son interface depuis Windows, un tunnel SSH est utilisé.

### Commande PowerShell

```powershell
ssh -N -o ExitOnForwardFailure=yes -L 127.0.0.1:3000:127.0.0.1:3000 B300150564@10.7.236.197
```

### Accès depuis Chrome

```text
http://localhost:3000
```

![Connexion Grafana](images/36-proxmox-grafana-login.png)

Le terminal PowerShell doit rester ouvert pendant l'utilisation de Grafana.

### Architecture du tunnel

```mermaid
flowchart LR
    A["Chrome localhost:3000"]
    B["PowerShell"]
    C["Tunnel SSH :22"]
    D["Proxmox server197"]
    E["Grafana 127.0.0.1:3000"]

    A --> B
    B --> C
    C --> D
    D --> E
```

Cette méthode permet d'accéder à Grafana sans exposer directement le port 3000 sur le réseau.

---

## 41. 🔗 Connexion de Grafana à Prometheus

Dans Grafana :

1. Ouvrir Connections.
2. Sélectionner Data sources.
3. Ajouter Prometheus.
4. Configurer l'adresse du serveur.
5. Cliquer sur Save & test.

Adresse utilisée :

```text
http://127.0.0.1:9090
```

![Connexion Grafana à Prometheus](images/37-proxmox-grafana-prometheus.png)

Résultat :

> Successfully queried the Prometheus API.

Grafana communique correctement avec Prometheus.

---

## 42. 📊 Dashboard du serveur physique

Le dashboard communautaire Node Exporter Full a été importé.

| Paramètre | Valeur |
|---|---|
| Dashboard ID | 1860 |
| Nom | Proxmox - Server197 Monitoring |
| Data source | prometheus |
| Job | node |
| Nodename | server197 |
| Instance | localhost:9100 |

![Dashboard du serveur physique](images/38-proxmox-dashboard-node-exporter.png)

### Ressources observées

| Indicateur | Valeur |
|---|---:|
| CPU utilisé | 1,7 % |
| RAM utilisée | 31 % |
| Partition système utilisée | 19,5 % |
| SWAP utilisée | 0 % |
| Processeurs logiques | 16 |
| RAM totale | Environ 63 Gio |
| SWAP totale | 8 Gio |
| Partition système | 76 Gio |
| Uptime | Environ 3,2 semaines |

```mermaid
xychart-beta
    title "Utilisation des ressources du serveur physique"
    x-axis ["CPU", "RAM", "Disque", "SWAP"]
    y-axis "Utilisation (%)" 0 --> 100
    bar [1.7, 31, 19.5, 0]
```

Ces valeurs correspondent à une observation effectuée pendant la réalisation du projet.

Le dashboard confirme que les métriques proviennent du serveur physique et non de la VM Ubuntu.

---

## 43. 🖥️ Dashboard des machines virtuelles

Un deuxième dashboard communautaire a été importé.

| Paramètre | Valeur |
|---|---|
| Dashboard ID | 10347 |
| Dashboard original | Proxmox via Prometheus |
| Nom personnalisé | Proxmox - Virtual Machines Monitoring |
| Data source | prometheus |
| Source des métriques | PVE Exporter |

![Dashboard des machines virtuelles](images/39-proxmox-dashboard-vms.png)

### État des machines virtuelles

| VMID | État |
|---|---|
| 100 | 🟢 Running |
| 101 | 🟢 Running |
| 102 | 🟢 Running |
| 103 | 🟢 Running |
| 104 | 🟢 Running |
| 111 | 🟢 Running |
| 125 — Ouassim | 🟢 Running |
| 126 | 🔴 Stopped |

### Résumé

| Indicateur | Valeur |
|---|---:|
| Machines virtuelles détectées | 8 |
| Machines virtuelles actives | 7 |
| Machines virtuelles arrêtées | 1 |
| Processeurs logiques du serveur | 16 |
| RAM physique | 62,9 Gio |
| Utilisation RAM physique | Environ 31 % |

```mermaid
pie showData
    title État des machines virtuelles Proxmox
    "VM actives" : 7
    "VM arrêtées" : 1
```

La machine virtuelle personnelle correspond à la VM 125.

Le dashboard permet de surveiller individuellement les ressources des machines virtuelles.

---

## 44. 💾 Monitoring du stockage et du réseau

Le dashboard Proxmox permet également de surveiller les espaces de stockage et l'activité des machines virtuelles.

![Monitoring stockage et réseau](images/40-proxmox-dashboard-storage-network.png)

### Espaces de stockage détectés

| Stockage | Capacité affichée | Utilisation observée |
|---|---:|---:|
| local | 76,3 Gio | 14,4 % |
| nvme-storage | 954 Gio | 11,9 % |
| local-lvm | 167 Gio | 10,4 % |

```mermaid
xychart-beta
    title "Utilisation des espaces de stockage"
    x-axis ["local", "nvme-storage", "local-lvm"]
    y-axis "Utilisation (%)" 0 --> 100
    bar [14.4, 11.9, 10.4]
```

### Métriques disponibles

- Trafic réseau entrant.
- Trafic réseau sortant.
- Débit de lecture disque.
- Débit d'écriture disque.
- Activité individuelle des VM.
- Utilisation des espaces de stockage.

Le panneau consacré aux conteneurs LXC affiche No data, car aucun conteneur LXC n'apparaît dans les ressources observées.

Certains graphiques réseau et disque affichent des avertissements qui restent à examiner.

---

## 45. 🛡️ Sécurité du monitoring Proxmox

Plusieurs mesures de sécurité ont été mises en place.

| Mesure | État |
|---|---|
| Compte API dédié | ✅ |
| Rôle API en lecture seule | ✅ |
| Séparation des privilèges du token | ✅ |
| Validation du certificat SSL | ✅ |
| Compte système PVE Exporter | ✅ |
| Permissions du fichier YAML | ✅ |
| Ports de monitoring locaux | ✅ |
| Accès Grafana par tunnel SSH | ✅ |
| Secret API non publié | ✅ |

### Ports utilisés

| Service | Adresse d'écoute | Port |
|---|---|---:|
| Grafana | 127.0.0.1 | 3000 |
| Prometheus | 127.0.0.1 | 9090 |
| Node Exporter | 127.0.0.1 | 9100 |
| PVE Exporter | 127.0.0.1 | 9221 |

Les quatre interfaces de monitoring sont limitées à l'adresse locale.

Les opérations d'installation ont été réalisées avec root, tandis que PVE Exporter fonctionne avec un compte système non privilégié.

L'accès distant à Grafana utilise le compte personnel.

---

## 46. ✅ Validation finale des services Proxmox

### Vérification du serveur

```bash
hostname
```

### Vérification de l'état des services

```bash
systemctl is-active \
  prometheus-node-exporter \
  prometheus \
  pve-exporter \
  grafana-server
```

### Vérification du démarrage automatique

```bash
systemctl is-enabled \
  prometheus-node-exporter \
  prometheus \
  pve-exporter \
  grafana-server
```

### Vérification des ports

```bash
ss -lntp | grep -E ':(3000|9090|9100|9221)\b'
```

![Validation finale Proxmox](images/41-proxmox-validation-finale.png)

| Service | Port | État | Démarrage automatique |
|---|---:|---|---|
| Node Exporter | 9100 | 🟢 Active | Enabled |
| Prometheus | 9090 | 🟢 Active | Enabled |
| PVE Exporter | 9221 | 🟢 Active | Enabled |
| Grafana | 3000 | 🟢 Active | Enabled |

Les quatre services fonctionnent simultanément sur le serveur physique.

Le fonctionnement de PVE Exporter a également été confirmé après une interruption de la connexion SSH.

---

## 47. 🧩 Difficultés rencontrées

| Problème | Solution ou résultat |
|---|---|
| Connexion SSH intermittente | Diagnostics réseau et reconnexion |
| Erreurs DNS | Nouvelles tentatives et méthodes alternatives de téléchargement |
| Dépôts Proxmox Enterprise 401 | Actualisation ciblée du dépôt Grafana |
| Installation Python nécessitant des mises à jour | Utilisation d'un environnement Python dédié |
| Téléchargement de PVE Exporter interrompu | Reprise de l'installation |
| Certificat SSL non reconnu | Utilisation de l'autorité de certification Proxmox |
| Erreur API 401 | Régénération du token API |
| Erreur PVE Exporter 500 | Correction de l'authentification |
| Cible Prometheus Unknown | Attente du premier cycle de collecte |
| Grafana temporairement inaccessible | Diagnostic des journaux Systemd |
| Accès aux ports locaux | Configuration d'un tunnel SSH |
| Avertissements de certains graphiques | Analyse complémentaire nécessaire |

### Exemple de diagnostic Grafana

```bash
journalctl -u grafana-server -n 50 --no-pager
```

### Exemple de diagnostic PVE Exporter

```bash
journalctl -u pve-exporter -n 50 --no-pager
```

Ces difficultés m'ont permis de développer mes compétences en diagnostic Linux, en administration réseau et en sécurité.

La cause exacte des interruptions SSH et DNS n'a pas été confirmée.

---

# 📋 Partie 3 — Bilan général du projet

## 48. 📊 Comparaison des deux environnements

| Fonctionnalité | Projet Ubuntu | Projet Proxmox |
|---|---|---|
| Machine surveillée | VM Ubuntu | Serveur physique |
| Adresse IP | 10.7.236.165 | 10.7.236.197 |
| Système | Ubuntu 24.04.5 | Proxmox VE 9.2.2 |
| Node Exporter | ✅ | ✅ |
| Prometheus | ✅ | ✅ |
| Grafana | ✅ | ✅ |
| PVE Exporter | ❌ | ✅ |
| Monitoring des VM | ❌ | ✅ |
| Monitoring des stockages Proxmox | ❌ | ✅ |
| Processeurs logiques | 1 | 16 |
| RAM totale | 4 Gio | Environ 63 Gio |
| Protection réseau | UFW | Écoute locale |
| Accès Grafana | Réseau local | Tunnel SSH |
| Authentification API Proxmox | Non utilisée | Token en lecture seule |
| Services de monitoring | 3 | 4 |
| Captures d'écran | 22 | 21 |

---

## 49. 🏗️ Architecture globale

```mermaid
flowchart TB
    subgraph HOST["Serveur physique Proxmox — 10.7.236.197"]
        A["Node Exporter"]
        B["PVE Exporter"]
        C["Prometheus"]
        D["Grafana Proxmox"]

        A --> C
        B --> C
        C --> D

        subgraph VM["VM Ubuntu 125 — 10.7.236.165"]
            E["Node Exporter Ubuntu"]
            F["Prometheus Ubuntu"]
            G["Grafana Ubuntu"]

            E --> F
            F --> G
        end

        H["API Proxmox"]
        H --> B
    end

    D -->|"Tunnel SSH"| I["Poste Windows"]
    G -->|"Réseau local"| I
```

Les deux environnements disposent de leur propre infrastructure de monitoring.

Le premier supervise la VM Ubuntu.

Le deuxième supervise le serveur physique et les machines virtuelles hébergées à travers l'API Proxmox.

---

## 50. 📋 Validation générale

### Projet Ubuntu

- [x] Installation de Node Exporter.
- [x] Installation de Prometheus.
- [x] Installation de Grafana.
- [x] Configuration de la clé SSH du professeur.
- [x] Configuration du pare-feu UFW.
- [x] Importation du dashboard.
- [x] Test de charge CPU.
- [x] Validation des services.
- [x] Validation réseau.

### Projet Proxmox

- [x] Connexion au serveur physique.
- [x] Vérification des caractéristiques matérielles.
- [x] Installation de Node Exporter.
- [x] Installation de Prometheus.
- [x] Installation de PVE Exporter.
- [x] Création du compte API.
- [x] Configuration du rôle PVEAuditor.
- [x] Résolution du problème SSL.
- [x] Résolution du problème d'authentification.
- [x] Création du compte système dédié.
- [x] Configuration du service Systemd.
- [x] Validation des trois cibles Prometheus.
- [x] Installation de Grafana.
- [x] Configuration du tunnel SSH.
- [x] Monitoring du serveur physique.
- [x] Monitoring des huit machines virtuelles.
- [x] Monitoring des trois espaces de stockage.
- [x] Visualisation des métriques réseau.
- [x] Validation des quatre services.
- [x] Documentation avec captures d'écran.

### Vérifications complémentaires

- [ ] Confirmer la connexion SSH réelle du professeur à Ubuntu.
- [ ] Vérifier la persistance des services après un redémarrage autorisé.
- [ ] Examiner les avertissements de certains graphiques.
- [ ] Renforcer les mots de passe administratifs.
- [ ] Validation finale avec le professeur.

---

## 51. 🚀 Améliorations futures

Plusieurs améliorations peuvent être apportées à cette infrastructure :

- Configuration d'alertes Grafana.
- Alertes en cas de surcharge CPU.
- Alertes en cas de mémoire insuffisante.
- Alertes lorsque l'espace disque atteint un seuil critique.
- Détection des arrêts inattendus des machines virtuelles.
- Sauvegarde des configurations Prometheus.
- Sauvegarde des dashboards Grafana.
- Configuration de politiques de rétention des métriques.
- Renforcement de la sécurité des comptes administratifs.
- Surveillance de plusieurs serveurs Proxmox.
- Vérification des services lors d'une maintenance autorisée.

Aucun test de charge volontaire n'a été effectué sur le serveur physique partagé afin de ne pas perturber les autres machines virtuelles.

---

## 52. 📚 Références

### Linux

- [Ubuntu Server](https://ubuntu.com/server)
- [Debian](https://www.debian.org/)
- [Systemd](https://systemd.io/)

### Monitoring

- [Prometheus Documentation](https://prometheus.io/docs/)
- [Node Exporter](https://github.com/prometheus/node_exporter)
- [Grafana Documentation](https://grafana.com/docs/)
- [Grafana Dashboards](https://grafana.com/grafana/dashboards/)

### Proxmox

- [Proxmox VE](https://www.proxmox.com/en/)
- [Documentation Proxmox VE](https://pve.proxmox.com/pve-docs/)
- [API Proxmox VE](https://pve.proxmox.com/pve-docs/api-viewer/)
- [Prometheus PVE Exporter](https://github.com/prometheus-pve/prometheus-pve-exporter)

### Dashboards utilisés

- [Node Exporter Full — ID 1860](https://grafana.com/grafana/dashboards/1860-node-exporter-full/)
- [Proxmox via Prometheus — ID 10347](https://grafana.com/grafana/dashboards/10347/)

---

## 53. 📝 Conclusion générale

Ce projet m'a permis de mettre en place deux infrastructures de monitoring Linux.

Dans la première partie, j'ai installé Node Exporter, Prometheus et Grafana sur une machine virtuelle Ubuntu.

J'ai configuré les services, réalisé un test de charge CPU, sécurisé les accès réseau avec UFW et vérifié le fonctionnement des tableaux de bord.

Dans la deuxième partie, à la demande du professeur, j'ai étendu le monitoring directement au serveur physique Proxmox.

J'ai ajouté PVE Exporter afin de récupérer les informations spécifiques aux machines virtuelles et aux espaces de stockage.

J'ai également configuré un compte API en lecture seule, corrigé des problèmes de certificats SSL et d'authentification, créé un service Systemd permanent et sécurisé l'accès à Grafana avec un tunnel SSH.

L'infrastructure Proxmox permet désormais de surveiller :

- Le serveur physique server197.
- Les 16 processeurs logiques.
- Environ 63 Gio de mémoire vive.
- Les huit machines virtuelles.
- Les trois espaces de stockage.
- L'activité réseau et disque.

Les quatre services de monitoring sont actifs et configurés pour démarrer automatiquement.

Ce projet m'a permis d'améliorer mes compétences en administration Linux, en virtualisation, en sécurité, en diagnostic réseau et en supervision informatique.

Il constitue une base pratique pour les environnements Cloud, DevOps et l'administration des infrastructures informatiques.

---

## 🏁 Résultat final

| Projet | Statut |
|---|---|
| Monitoring Ubuntu | 🟢 Fonctionnel |
| Monitoring du serveur physique Proxmox | 🟢 Fonctionnel |
| Monitoring des machines virtuelles | 🟢 Fonctionnel |
| Monitoring des espaces de stockage | 🟢 Fonctionnel |
| Documentation | ✅ 43 captures d'écran |
| Validation après redémarrage | ⏳ À effectuer |
| Validation du professeur | ⏳ À confirmer |

---

**📊 Monitoring Linux & Proxmox VE**

**🎓 INF1085 — Administration Linux**

**🏫 Collège Boréal — Toronto**

**👨‍💻 Ouassim Ahmed Benamira**

**🆔 300150564**

**📅 Automne 2026**