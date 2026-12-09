# 🗄️ Projet : Service de sauvegarde automatique avec tableau de bord web

| | |
|---|---|
| 👤 **Étudiant** | Arezki Aidene |
| 🆔 **Numéro** | 300151505 |
| 📚 **Cours** | INF1085-201 – Administration Linux |
| 🖥️ **VM** | VM 103 `arezki-300151505`, Ubuntu Server 24.04.3, ubuntu@10.7.236.169 (Proxmox 10.7.236.198) |
| 🗓️ **Dates** | 8 et 9 décembre 2026 |

## 🎯 Objectif

Mettre en place sur ma VM un **service de sauvegarde automatique** complet :

1. un script Bash qui archive un répertoire (`.tar.gz` daté) et ne garde que les 7 archives les plus récentes ;
2. un **minuteur systemd** qui le lance toutes les heures, sans intervention ;
3. un **serveur web Nginx** qui publie un **tableau de bord** HTML, régénéré à chaque sauvegarde, pour suivre l'état des sauvegardes depuis un navigateur.

## 🧱 Architecture

```text
                 toutes les heures
sauvegarde.timer ─────────────────► sauvegarde.service (oneshot)
                                            │
                                            ▼
                               /usr/local/bin/sauvegarde.sh
                                 │                      │
             tar -czf (rotation 7)│                      │ génère index.html
                                 ▼                      ▼
       /var/backups/sauvegarde/*.tar.gz      /var/www/html/index.html
                                                        │
                                                    Nginx :80
                                                        │
                                          navigateur (tableau de bord)
```

## 📁 Fichiers du projet

| Fichier | Rôle |
|---|---|
| [`sauvegarde.sh`](sauvegarde.sh) | Archive `/home/ubuntu/documents` dans `/var/backups/sauvegarde`, supprime les archives au-delà de 7, puis écrit le tableau de bord HTML |
| [`sauvegarde.service`](sauvegarde.service) | Service systemd (`Type=oneshot`) qui exécute le script |
| [`sauvegarde.timer`](sauvegarde.timer) | Lance le service 2 min après le démarrage, puis toutes les heures (`Persistent=true`) |

Les variables `SOURCE`, `DESTINATION`, `CONSERVER` et `PAGE_WEB` peuvent être changées sans modifier le script. Si Nginx n'est pas installé, le script fait quand même la sauvegarde et ignore simplement la page web.

Le tableau de bord affiche :
- la date de la dernière sauvegarde réussie ;
- le nombre d'archives (sur 7) ;
- la taille et le nombre de fichiers de la source ;
- l'espace libre ;
- la prochaine exécution du minuteur ;
- la liste des archives, avec leur taille et leur date.

La page se rafraîchit toute seule toutes les 60 s.

## ⚙️ Installation sur la VM

Copie des fichiers depuis mon poste Windows, en passant par le serveur Proxmox (`-J`, voir le conflit d'IP expliqué dans le labo 3) :

```powershell
scp -J B300151505@10.7.236.198 sauvegarde.sh sauvegarde.service sauvegarde.timer ubuntu@10.7.236.169:~
ssh -J B300151505@10.7.236.198 ubuntu@10.7.236.169
```

Sur la VM :

```bash
# serveur web
sudo apt update
sudo apt install -y nginx

# service de sauvegarde
mkdir -p ~/documents && echo "Mon premier fichier" > ~/documents/notes.txt
sudo install -m 0755 sauvegarde.sh /usr/local/bin/sauvegarde.sh
sudo install -m 0644 sauvegarde.service sauvegarde.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now sauvegarde.timer
```

## 🧪 Tests

### 1️⃣ Exécution manuelle (8 déc.)

```bash
sudo /usr/local/bin/sauvegarde.sh
ls -lh /var/backups/sauvegarde
```

L'archive `sauvegarde_2026-12-08_18-58-17.tar.gz` est créée (`1 / 7`, 8,2 Go libres).

![Exécution manuelle](images/01-execution-manuelle.png)

### 2️⃣ Minuteur actif

```bash
systemctl list-timers sauvegarde.timer --no-pager
```

Le minuteur s'est déclenché dès l'activation. La prochaine exécution est prévue dans 59 min.

![Minuteur](images/02-minuteur.png)

### 3️⃣ Exécution automatique dans le journal

```bash
sudo journalctl -u sauvegarde.service -n 20 --no-pager
```

À 18:59:02, systemd a lancé le service tout seul (`2 / 7`), puis `Finished … Deactivated successfully`.

![Journal systemd](images/03-journal.png)

### 4️⃣ Restauration d'une archive

```bash
mkdir -p /tmp/restauration
sudo tar -xzf /var/backups/sauvegarde/sauvegarde_2026-12-08_18-59-02.tar.gz -C /tmp/restauration
cat /tmp/restauration/documents/notes.txt
```

Résultat : `Mon premier fichier`. Le contenu restauré est identique à l'original.

![Restauration](images/04-restauration.png)

### 5️⃣ Serveur web Nginx (9 déc.)

```bash
systemctl status nginx --no-pager
```

Nginx est **active (running)** et **enabled** (il démarre avec la VM).

![Nginx actif](images/05-nginx-actif.png)

### 6️⃣ Sauvegarde avec génération du tableau de bord

```bash
sudo install -m 0755 sauvegarde.sh /usr/local/bin/sauvegarde.sh
sudo /usr/local/bin/sauvegarde.sh
```

L'archive `16-14-32` est créée. La plus ancienne est **supprimée par la rotation** (7 / 7), puis `Tableau de bord mis à jour : /var/www/html/index.html`.

![Script avec tableau de bord](images/06-script-tableau-de-bord.png)

### 7️⃣ Tableau de bord dans le navigateur

À cause du conflit d'adresse IP sur 10.7.236.169 (voir le labo 3), j'ai consulté la page par un **tunnel SSH**, qui garantit d'atteindre ma VM :

```powershell
ssh -J B300151505@10.7.236.198 -L 8080:localhost:80 ubuntu@10.7.236.169
```

Puis, dans le navigateur : `http://localhost:8080`. Sans conflit, la page est directement à `http://10.7.236.169`.

La liste montre une archive **par heure** depuis 11:06, créée automatiquement par le minuteur, et seulement les 7 plus récentes sont gardées. Les heures sont en UTC, l'horloge de la VM.

![Tableau de bord web](images/07-tableau-de-bord-web.png)

## 🧠 Notions utilisées

- Script Bash : `set -euo pipefail`, variables avec valeur par défaut, fonction, conditions, boucles, *here-document* pour générer le HTML
- Archivage avec `tar` (gzip) et rotation des sauvegardes (`ls -t`, `tail`, `rm`)
- Service `oneshot` et minuteur `systemd`, journal avec `journalctl`
- Installation et vérification d'un service serveur (**Nginx**)
- Copie de fichiers avec `scp`, hôte de rebond (`-J`) et **tunnel SSH** (`-L`)

## ✅ Résultat

- ✅ Sauvegarde fonctionnelle, testée et restaurée
- ✅ Rotation : 7 archives au maximum (vérifiée)
- ✅ Exécution automatique toutes les heures (journal + une archive par heure)
- ✅ Serveur web Nginx installé et actif
- ✅ Tableau de bord web mis à jour à chaque sauvegarde
