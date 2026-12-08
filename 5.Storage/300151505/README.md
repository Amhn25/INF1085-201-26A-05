# 💾 Labo 5 : Déplacer ma VM vers le stockage NVMe

| | |
|---|---|
| 👤 **Étudiant** | Arezki Aidene |
| 🆔 **Numéro** | 300151505 |
| 📚 **Cours** | INF1085-201 – Administration Linux |
| 🖥️ **Serveur Proxmox** | [10.7.236.198](https://10.7.236.198:8006) (server198) |
| 🖥️ **Ma VM** | VMID `103` – `arezki-300151505` – ubuntu@10.7.236.169 |
| 🗓️ **Date** | 8 décembre 2026 |

## 🎯 Objectif

Déplacer le disque de ma VM 103 de `local-lvm` (disque SAS `sda`) vers `nvme-storage` (SSD NVMe `nvme0n1`, en LVM-Thin) pour de meilleures performances.

Je me suis connecté en SSH avec mon compte `B300151505` (clé SSH, voir le labo 4), puis je suis passé root avec `su -` pour les commandes `qm` et `pvesm`.

## 📋 Étapes réalisées

### 1️⃣ Les disques du serveur

```bash
lsblk
```

- `sda` (273,4 Go) : disque système. La partition `sda3` est le PV du VG `pve`, qui contient `pve-root`, le swap et le thin pool `pve-data` (`local-lvm`). Mon disque `pve-vm--103--disk--0` (32 Go) s'y trouvait au départ.
- `nvme0n1` (953,9 Go) : SSD NVMe avec une partition `nvme0n1p1`. Elle est le PV du VG `nvme-vg`, qui contient le thin pool `nvme--vg-data`, où sont déjà les VM 100, 101, 104, 175 et 197.

![lsblk : disque sda](images/01-lsblk.png)
![lsblk : disque NVMe](images/01b-lsblk-nvme.png)

### 2️⃣ Les stockages Proxmox

```bash
pvesm status
```

| Stockage | Type | État | Utilisation |
|---|---|---|---|
| `local` | dir | active | 11,29 % |
| `local-lvm` | lvmthin | active | 5,96 % |
| `nvme-storage` | lvmthin | active | 11,32 % |

![pvesm status](images/02-pvesm-status.png)

### 3️⃣ Configuration avant le déplacement

```bash
qm config 103
```

Avant : `scsi0: local-lvm:vm-103-disk-0,iothread=1,size=32G`

![qm config avant](images/03-qm-config-avant.png)

### 4️⃣ Déplacer le disque

```bash
qm move_disk 103 scsi0 nvme-storage --delete 1
```

- La copie s'est faite **à chaud**, pendant que la VM tournait (`mirror-scsi0`).
- Les 32 Go ont été copiés en **1 min 34 s** : « Completed successfully ».
- Avec `--delete 1`, l'ancien volume `local-lvm:vm-103-disk-0` a été supprimé après la copie.

![move_disk](images/04-move-disk.png)

### 5️⃣ Vérification

```bash
qm config 103
pvesm list nvme-storage
```

Après : `scsi0: nvme-storage:vm-103-disk-0,iothread=1,size=32G`

Le volume `nvme-storage:vm-103-disk-0` (VMID 103, 32 Go, raw) apparaît dans le stockage NVMe.

![qm config après](images/05-qm-config-apres.png)
![pvesm list nvme-storage](images/06-pvesm-list.png)

## 🧠 Résumé

```text
Avant :  local-lvm (sda, SAS)      └── VM 103
Après :  nvme-storage (nvme0n1)    └── VM 103
```

## 🧪 Questions de réflexion

1. **HDD, SSD SATA, NVMe ?** Le HDD est mécanique (plateaux, tête de lecture) : grande capacité, faible coût, mais lent. Le SSD SATA est en mémoire flash, sans pièce mobile, mais limité par le bus SATA (environ 550 Mo/s). Le NVMe est aussi en flash, mais branché sur PCI Express : plusieurs Go/s et une latence beaucoup plus faible.
2. **Rôle d'une partition ?** Diviser un disque en zones indépendantes pour organiser l'espace (par exemple `sda1`, `sda2` et `sda3` sur le serveur).
3. **À quoi sert un système de fichiers ?** Il organise les données d'une partition en fichiers et en répertoires (ext4, xfs…), avec les permissions et les métadonnées.
4. **PV, VG, LV ?** *Physical Volume* : disque ou partition préparé pour LVM (`nvme0n1p1`). *Volume Group* : regroupement de PV (`nvme-vg`). *Logical Volume* : volume découpé dans le VG (`vm-103-disk-0`).
5. **Pourquoi LVM-Thin ?** L'espace n'est réellement occupé qu'au moment où il est écrit (thin provisioning). On peut donc créer plus de disques de VM que la taille physique, et LVM-Thin permet les snapshots.
6. **Commande pour afficher les stockages ?** `pvesm status`
7. **Avantage du NVMe pour les VM ?** Débit et IOPS très élevés et faible latence : les VM démarrent et répondent plus vite, surtout quand plusieurs tournent en même temps sur le même serveur.

## ✅ Résultat

- ✅ VM 103 identifiée
- ✅ Disque déplacé à chaud de `local-lvm` vers `nvme-storage`
- ✅ Ancien volume supprimé et configuration mise à jour
- ✅ Disque visible dans `pvesm list nvme-storage`
