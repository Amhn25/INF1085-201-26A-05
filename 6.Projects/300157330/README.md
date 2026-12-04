# 🐧 Vigie Linux

- **Cours** · INF1085-201 — Administration Linux
- **Matricule** · 300157330
- **Groupe** · 4
- **Machine virtuelle** · Ubuntu Server 24.04.5 LTS, VM 102

## 🎯 Objectif

Vigie Linux est un script Bash qui produit un rapport de surveillance de ma VM Ubuntu. Il affiche l’utilisation du disque et de la mémoire, ainsi que la charge moyenne du système. Un minuteur `systemd` lance le rapport automatiquement.

## 🔍 Mesures et alertes

| Mesure | Vérification |
|---|---|
| Disque `/` | Le script utilise `df` et affiche `ALERTE` à partir de 80 % d’utilisation. |
| Mémoire | Le script utilise `free` et affiche `ALERTE` à partir de 85 % d’utilisation, d’après la mémoire disponible. |
| Charge du système | Le script lit `/proc/loadavg` et affiche les moyennes sur 1, 5 et 15 minutes. |

## 📁 Fichiers du projet

- `vigie-linux.sh` génère le rapport.
- `vigie-linux.service` exécute le script sous le compte `ubuntu`.
- `vigie-linux.timer` lance le service une minute après le démarrage de la VM, puis toutes les cinq minutes.

## 🧪 Tests sur la VM

### Exécution manuelle

J’ai lancé `bash vigie-linux.sh` depuis une session SSH ouverte dans PowerShell. Le rapport affichait **34 % d’utilisation du disque** et **18 % d’utilisation de la mémoire**. Les deux mesures étaient sous leur seuil d’alerte.

![Rapport Vigie Linux lancé manuellement](images/01-rapport-manuel.png)

### Vérification du minuteur

La commande `systemctl list-timers --all --full vigie-linux.timer --no-pager` a affiché un déclenchement à **22:33:39 UTC**, puis une prochaine exécution prévue à **22:38:39 UTC**.

![Dernière et prochaine exécutions du minuteur](images/02-minuteur.png)

### Vérification du rapport automatique

La commande `sudo journalctl -u vigie-linux.service -n 20 --no-pager` a confirmé que le service a produit un rapport complet à **22:33:39 UTC** et s’est terminé avec succès.

![Rapport automatique enregistré dans le journal systemd](images/03-rapport-automatique.png)

## ⚙️ Reproduire l’installation

Depuis le dossier contenant les trois fichiers, sur une VM Ubuntu avec le compte `ubuntu` :

```bash
install -D -m 0644 vigie-linux.sh /home/ubuntu/vigie-linux/vigie-linux.sh
sudo install -m 0644 vigie-linux.service vigie-linux.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now vigie-linux.timer
systemctl list-timers --all vigie-linux.timer --no-pager
```