# 💾 5.Storage — Déplacer ma VM vers le stockage NVMe

| | |
|---|---|
| **Étudiant** | Madjid Bouamara |
| **Matricule** | 300157424 |
| **Cours** | INF1085 — Administration Linux |
| **Serveur** | `server56` — [10.7.236.200](https://10.7.236.200:8006) |
| **VM** | **105 — `VM-300157424`** (`10.7.236.193`) |

---

## 🎯 Objectif

Comprendre l'organisation du stockage sous Linux et Proxmox (disque → PV → VG → LV / thin pool → stockage Proxmox), puis **déplacer le disque de ma VM** de `local-lvm` (disque système) vers **`nvme-storage`** (SSD NVMe), afin d'améliorer ses performances.

> ⚠️ Le stockage `nvme-storage` était **déjà créé** sur `server56` par mon groupe (`pvcreate` → `vgcreate` → `lvcreate -T` → `pvesm add`). Je ne l'ai pas recréé : refaire `pvcreate` / `vgcreate` sur `/dev/nvme0n1p1` aurait **effacé les disques des VM de mes camarades**. J'ai seulement vérifié la configuration, puis déplacé **mon** disque.

---

## 1️⃣ État du stockage avant le déplacement

Connexion au serveur depuis PowerShell :

```powershell
ssh root@10.7.236.200
```

```bash
lsblk
pvs
vgs
lvs | grep -E "LV|105|data"
pvesm status
qm list
qm config 105 | grep scsi0
```

![Avant](images/01-etat-avant.png)

### Organisation LVM de server56

| Niveau | Disque système | Disque NVMe |
|---|---|---|
| **Disque physique** | `/dev/sda` (SAS) | `/dev/nvme0n1` (SSD NVMe 1 To) |
| **PV** (Physical Volume) | `/dev/sda3` — 272 Go | `/dev/nvme0n1p1` — 953 Go |
| **VG** (Volume Group) | `pve` | `nvme-vg` |
| **Thin pool** (LV) | `pve/data` — 167 Go | `nvme-vg/data` — 953 Go |
| **Stockage Proxmox** | `local-lvm` (lvmthin) | `nvme-storage` (lvmthin) |

```text
/dev/sda3 ──► PV ──► VG pve ──────► thin pool data ──► local-lvm
                              │
                              └──► vm-105-disk-0  (AVANT)

/dev/nvme0n1p1 ──► PV ──► VG nvme-vg ──► thin pool data ──► nvme-storage
                                    │
                                    └──► vm-105-disk-0  (APRÈS)
```

**Avant :**

```text
scsi0: local-lvm:vm-105-disk-0,iothread=1,size=32G
```

| Stockage | Type | Utilisé |
|---|---|---|
| `local` | dir | 30,47 % |
| `local-lvm` | lvmthin | 15,82 % |
| `nvme-storage` | lvmthin | 13,46 % |

---

## 2️⃣ Déplacement du disque

```bash
qm move_disk 105 scsi0 nvme-storage --delete 1
```

| Option | Rôle |
|---|---|
| `105` | Ma VM |
| `scsi0` | Le disque à déplacer |
| `nvme-storage` | Le stockage de destination |
| `--delete 1` | Supprime l'ancienne copie sur `local-lvm` après une copie réussie (sinon elle resterait en `unused0` et occuperait 32 Go) |

La copie se fait **à chaud** (*mirror job*) : la VM continue de fonctionner pendant le déplacement.

```text
mirror-scsi0: transferred 32.0 GiB of 32.0 GiB (100.00%) in 1m 9s, ready
mirror-scsi0: Completed successfully.
removing source volume 'local-lvm:vm-105-disk-0' after successful copy
  Logical volume "vm-105-disk-0" successfully removed.
```

![move_disk](images/02-move-disk.png)

---

## 3️⃣ Vérification après le déplacement

```bash
qm config 105 | grep -E "scsi0|boot"
pvesm list nvme-storage | grep -E "Volid|105"
lvs | grep -E "LV|105"
pvesm status
qm status 105
qm set 105 --boot order=scsi0
ping -c 3 10.7.236.193
```

![Après](images/03-etat-apres.png)

| Vérification | Résultat |
|---|---|
| Configuration | `scsi0: nvme-storage:vm-105-disk-0,iothread=1,size=32G` ✅ |
| `pvesm list nvme-storage` | `nvme-storage:vm-105-disk-0  raw  images  105` ✅ |
| `lvs` | `vm-105-disk-0` uniquement dans `nvme-vg` ✅ |
| `local-lvm` | 15,82 % → **12,89 %** (32 Go libérés) |
| `nvme-storage` | 13,46 % → **16,82 %** |
| État de la VM | `status: running` ✅ |
| Réseau | `ping 10.7.236.193` → 3 réponses, environ 0,4 ms ✅ |

J'ai aussi remis l'ordre de démarrage sur le disque seul (`boot: order=scsi0`) : le CD d'installation ne sert plus.

### Résumé

```text
AVANT                         APRÈS
local-lvm (sda)               nvme-storage (NVMe)
   └── VM 105                    └── VM 105
```

---

## 🧪 Questions de réflexion

**1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?**
Un **HDD** est un disque mécanique (plateaux qui tournent, tête de lecture) : il est lent (environ 100-200 Mo/s) mais peu cher. Un **SSD SATA** utilise de la mémoire flash, sans pièces mobiles, mais reste limité par l'interface SATA (environ 550 Mo/s). Un **SSD NVMe** est branché directement sur le bus **PCIe** : il atteint plusieurs Go/s, avec une latence très faible et beaucoup d'opérations en parallèle.

**2. Quel est le rôle d'une partition ?**
Elle découpe un disque physique en zones indépendantes (par exemple `/boot`, la racine, un PV LVM), décrites dans une table **GPT** ou MBR. Chaque partition peut avoir son propre usage ou son propre système de fichiers.

**3. À quoi sert un système de fichiers ?**
Il organise les données dans une partition (ou un LV) en **fichiers et répertoires**, avec leurs noms, leurs droits et leurs dates. Exemples : `ext4`, `xfs`, `zfs`. Ma VM utilise `ext4` pour `/` et `/boot`.

**4. Que signifient PV, VG et LV ?**
- **PV** (*Physical Volume*) : un disque ou une partition préparé pour LVM (`/dev/nvme0n1p1`) ;
- **VG** (*Volume Group*) : un regroupement d'un ou plusieurs PV qui forme un réservoir d'espace (`nvme-vg`) ;
- **LV** (*Logical Volume*) : un « disque virtuel » découpé dans le VG (`vm-105-disk-0`).

**5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?**
Grâce au **thin provisioning**, un disque de VM n'occupe que l'espace **réellement écrit**, et non toute sa taille annoncée. Par exemple, `vm-101-disk-0` fait 32 Go mais n'utilise que 23 % du pool. On peut donc héberger plus de VM sur le même disque. LVM-Thin permet aussi les **snapshots** rapides.

**6. Quelle commande affiche les stockages configurés dans Proxmox ?**
`pvesm status`. Pour le contenu d'un stockage : `pvesm list <stockage>`.

**7. Quel est l'avantage d'un NVMe pour les machines virtuelles ?**
Plusieurs VM lisent et écrivent sur le disque **en même temps**. Le NVMe offre des débits et un nombre d'opérations par seconde (IOPS) bien plus élevés, avec une latence beaucoup plus faible : les VM démarrent et répondent plus vite. Ici, la copie de 32 Go vers le NVMe n'a pris qu'environ 1 minute.

---

## ✅ Résultat

- ✅ VM identifiée (`qm list` → 105 `VM-300157424`)
- ✅ Disque déplacé vers `nvme-storage`
- ✅ Configuration mise à jour (`scsi0: nvme-storage:vm-105-disk-0`)
- ✅ VM opérationnelle pendant et après le déplacement (`running`, ping OK)
- ✅ Stockage NVMe utilisé, ancien disque supprimé de `local-lvm`
