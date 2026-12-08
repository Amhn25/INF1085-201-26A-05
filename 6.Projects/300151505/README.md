# 🗄️ Projet : Sauvegarde automatique sur ma VM Ubuntu

| | |
|---|---|
| 👤 **Étudiant** | Arezki Aidene |
| 🆔 **Numéro** | 300151505 |
| 📚 **Cours** | INF1085-201 – Administration Linux |
| 🖥️ **VM** | VM 103 `arezki-300151505`, Ubuntu Server 24.04.3, ubuntu@10.7.236.169 (Proxmox 10.7.236.198) |
| 🗓️ **Date** | 8 décembre 2026 |

## 🎯 Objectif

Automatiser la sauvegarde d'un répertoire de ma VM. Un script Bash crée une archive `.tar.gz` datée et ne garde que les 7 plus récentes. Un minuteur `systemd` le lance toutes les heures.

## 📁 Fichiers du projet

| Fichier | Rôle |
|---|---|
| [`sauvegarde.sh`](sauvegarde.sh) | Crée l'archive de `/home/ubuntu/documents` dans `/var/backups/sauvegarde`, supprime les plus anciennes au-delà de 7 et affiche l'espace libre |
| [`sauvegarde.service`](sauvegarde.service) | Service systemd (`Type=oneshot`) qui exécute le script |
| [`sauvegarde.timer`](sauvegarde.timer) | Lance le service 2 min après le démarrage, puis toutes les heures (`Persistent=true`) |

Les variables `SOURCE`, `DESTINATION` et `CONSERVER` peuvent être changées sans modifier le script.

## ⚙️ Installation sur la VM

Copie des fichiers depuis mon poste Windows, en passant par le serveur Proxmox (`-J`), puis installation :

```powershell
scp -J B300151505@10.7.236.198 sauvegarde.sh sauvegarde.service sauvegarde.timer ubuntu@10.7.236.169:~
ssh -J B300151505@10.7.236.198 ubuntu@10.7.236.169
```

```bash
mkdir -p ~/documents && echo "Mon premier fichier" > ~/documents/notes.txt
sudo install -m 0755 sauvegarde.sh /usr/local/bin/sauvegarde.sh
sudo install -m 0644 sauvegarde.service sauvegarde.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now sauvegarde.timer
```

## 🧪 Tests

### 1️⃣ Exécution manuelle

```bash
sudo /usr/local/bin/sauvegarde.sh
ls -lh /var/backups/sauvegarde
```

Résultat : l'archive `sauvegarde_2026-12-08_18-58-17.tar.gz` (4 Ko) est créée. Le script affiche `1 / 7` archives et 8,2 Go libres.

![Exécution manuelle](images/01-execution-manuelle.png)

### 2️⃣ Minuteur actif

```bash
systemctl list-timers sauvegarde.timer --no-pager
```

Résultat : le minuteur s'est déclenché dès l'activation (LAST : il y a 4 s). La prochaine exécution est prévue dans 59 min.

![Minuteur](images/02-minuteur.png)

### 3️⃣ Exécution automatique dans le journal

```bash
sudo journalctl -u sauvegarde.service -n 20 --no-pager
```

Résultat : à 18:59:02, systemd a lancé `sauvegarde.service` tout seul. L'archive `sauvegarde_2026-12-08_18-59-02.tar.gz` a été créée (`2 / 7`), puis `Finished … Deactivated successfully`.

![Journal systemd](images/03-journal.png)

### 4️⃣ Restauration d'une archive

```bash
mkdir -p /tmp/restauration
sudo tar -xzf /var/backups/sauvegarde/sauvegarde_2026-12-08_18-59-02.tar.gz -C /tmp/restauration
cat /tmp/restauration/documents/notes.txt
```

Résultat : `Mon premier fichier`. Le contenu restauré est identique à l'original.

![Restauration](images/04-restauration.png)

## 🧠 Notions utilisées

- Script Bash : `set -euo pipefail`, variables avec valeur par défaut, conditions, boucle `while read`
- Archivage avec `tar` (gzip)
- Rotation des sauvegardes (`ls -t`, `tail`, `rm`)
- Service `oneshot` et minuteur `systemd`, journal avec `journalctl`
- Copie de fichiers avec `scp` et un hôte de rebond (`-J`)

## ✅ Résultat

- ✅ Sauvegarde fonctionnelle et testée
- ✅ Rotation : 7 archives au maximum
- ✅ Exécution automatique toutes les heures (vérifiée dans le journal)
- ✅ Restauration vérifiée
