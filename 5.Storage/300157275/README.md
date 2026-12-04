# 5.Storage — Stockage Proxmox

**Nom :** Yahia Benkara  
**Matricule :** 300157275  
**Cours :** INF1085 — Administration Linux

## Objectif

Identifier les stockages Linux et Proxmox, comprendre LVM et déplacer le disque de ma VM vers le stockage NVMe.

## Environnement

- Serveur : `server56` (`10.7.236.200`)
- VM : `101 — yahiabenkara`, 2 cœurs, 4096 Mio de RAM, disque de 32 Gio
- Stockage initial : `local-lvm`
- Destination : `nvme-storage`

## 1. Vérification des stockages

```bash
pvesm status
```

Les stockages `local`, `local-lvm` et `nvme-storage` sont actifs. Le stockage NVMe est de type LVM-Thin et était utilisé à 3,36 % avant la migration.

<img src="images/01-stockages.png" width="700">

## 2. Identification et configuration initiale

```bash
qm list
qm config 101
```

La VM 101 était en fonctionnement. Son disque principal était `scsi0: local-lvm:vm-101-disk-0,iothread=1,size=32G`.

<img src="images/02-vm-avant.png" width="700">

## 3. Arrêt et migration

```bash
qm shutdown 101
qm status 101
qm move_disk 101 scsi0 nvme-storage
```

Après avoir confirmé `status: stopped`, j'ai lancé la migration. La copie a atteint 100 % (32 Gio). La tâche Proxmox s'est terminée avec succès en environ 55 secondes.

<img src="images/03-migration.png" width="700">

## 4. Configuration après migration

```bash
qm config 101
```

Le disque actif est désormais `scsi0: nvme-storage:vm-101-disk-0,iothread=1,size=32G`. L'ancien disque apparaît comme `unused0` sur `local-lvm`. Je l'ai conservé par précaution, sans le supprimer.

<img src="images/04-vm-apres.png" width="700">

## 5. Vérification du stockage NVMe

```bash
pvesm list nvme-storage
```

Le volume `nvme-storage:vm-101-disk-0` apparaît avec une taille de 34359738368 octets (32 Gio).

<img src="images/05-stockage-nvme.png" width="700">

## 6. Redémarrage et test SSH

```bash
qm start 101
qm status 101
ssh ubuntu@10.7.236.188
```

La VM est passée à `status: running`. La connexion SSH depuis le serveur Proxmox a réussi et Ubuntu a conservé son adresse IP statique. Le système est donc accessible après la migration.

<img src="images/06-connexion-ssh.png" width="700">

## 7. Vérification LVM

```bash
pvs; vgs; lvs
```

| Élément | Résultat |
|---|---|
| PV | `/dev/nvme0n1p1` |
| VG | `nvme-vg`, environ 953,87 Gio |
| Thin Pool | `data`, 953,63 Gio |
| LV de la VM | `vm-101-disk-0`, 32 Gio, dans `nvme-vg` |

Le stockage NVMe était déjà configuré sur le serveur partagé. Je n'ai pas recréé les partitions ni les volumes physiques.

<img src="images/07-lvm.png" width="700">

## 8. Vérification physique

```bash
lsblk
```

Le disque `nvme0n1` et sa partition `nvme0n1p1` affichent environ 953,9 Gio. Le volume de la VM 101 apparaît dans l'arborescence du stockage NVMe.

<img src="images/08-lsblk.png" width="700">

## Questions de réflexion

### 1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?
Un HDD utilise des plateaux mécaniques. Un SSD SATA utilise de la mémoire flash avec une interface SATA. Un SSD NVMe utilise le protocole NVMe sur PCI Express, généralement plus rapide et moins latent.

### 2. Quel est le rôle d'une partition ?
Elle divise un disque en zones logiques pour organiser son utilisation.

### 3. À quoi sert un système de fichiers ?
Il organise les fichiers, les répertoires et leurs métadonnées sur un support de stockage.

### 4. Que signifient PV, VG et LV ?
PV : Physical Volume (volume physique). VG : Volume Group (groupe de volumes). LV : Logical Volume (volume logique).

### 5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?
Il permet d'allouer progressivement l'espace physique selon les écritures réelles des VM, sans réserver immédiatement toute leur capacité virtuelle. Il faut surveiller l'espace du pool.

### 6. Quelle commande permet d'afficher les stockages configurés dans Proxmox ?
`pvesm status`.

### 7. Quel est l'avantage d'utiliser un NVMe pour les machines virtuelles ?
Une latence plus faible et des débits généralement supérieurs améliorent les accès disque. Aucun test comparatif de performance n'a été effectué dans ce laboratoire.

## Conclusion

Le disque principal de ma VM 101 a été déplacé de `local-lvm` vers `nvme-storage`. Les vérifications de configuration, de stockage et de connexion SSH confirment le succès de la migration. L'ancienne copie inutilisée est conservée par sécurité.

## Références

- [Consignes du professeur](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/5.Storage/README.md)
- [Structure de référence du laboratoire](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/5.Storage/300150564/README.md)
