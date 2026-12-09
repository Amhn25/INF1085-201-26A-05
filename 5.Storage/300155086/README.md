# 💾 INF1085 — Laboratoire 5 : Storage

**Tarek Akli** · 🆔 300155086 · :octocat: [@ynsakliii](https://github.com/ynsakliii)  
Collège Boréal — Toronto · Automne 2026 · Groupe 2

![Proxmox](https://img.shields.io/badge/Proxmox_VE-9.2.2-E57000?style=for-the-badge&logo=proxmox&logoColor=white)
![LVM](https://img.shields.io/badge/LVM-Thin-0078D4?style=for-the-badge)
![NVMe](https://img.shields.io/badge/NVMe-953.9_GiB-16803C?style=for-the-badge)

## 📑 Table des matières

- [Objectif](#objectif)
- [Configuration](#configuration)
- [Identification des disques](#disques)
- [Architecture LVM](#lvm)
- [Stockages Proxmox](#stockages)
- [Vérification de ma VM](#vm)
- [Questions de réflexion](#questions)
- [Bilan](#bilan)

<a id="objectif"></a>
## 🎯 Objectif

Comprendre le stockage sous Linux et Proxmox VE, identifier les disques et les volumes LVM, puis vérifier que le disque de ma machine virtuelle est hébergé sur le stockage NVMe et qu'aucun volume de ma VM ne reste sur `local-lvm`.

> [!NOTE]
> Le stockage NVMe était déjà configuré sur le serveur partagé. Ma VM 105 a été créée directement sur `nvme-storage` lors du laboratoire 3.VMs. Je n'ai donc ni recréé le stockage ni effectué une migration de disque. Les résultats ci-dessous sont ceux de mes vérifications réelles.

<a id="configuration"></a>
## ⚙️ Configuration

| Élément | Valeur |
|---|---|
| Serveur | `server198` |
| Adresse du serveur | `10.7.236.198` |
| Proxmox VE | 9.2.2 |
| Compte personnel | `B300155086@pam` |
| VM | `105 (tarek)` |
| Système invité | Ubuntu Server 24.04.3 LTS |
| Adresse IP de la VM | `10.7.236.176` |
| CPU / RAM | 2 cœurs / 4096 MiB |
| Disque virtuel | 32 Gio |

<a id="disques"></a>
## 🔍 1. Identification des disques

Depuis PowerShell, je me suis connecté au serveur avec ma clé SSH personnelle créée au laboratoire 4.Root.

```powershell
ssh -i "$env:USERPROFILE\.ssh\id_ed25519_boreal" B300155086@10.7.236.198
```

J'ai ensuite affiché les périphériques de stockage :

```bash
lsblk
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT
```

| Périphérique | Taille | Rôle |
|---|---:|---|
| `sda` | 273,4 Gio | Disque principal |
| `sda3` | 272,4 Gio | Partition LVM du système |
| `pve-root` | 78,1 Gio | Système Proxmox (ext4) |
| `pve-swap` | 8 Gio | Mémoire d'échange |
| `pve-data` | 166,9 Gio | Thin pool de local-lvm |
| `nvme0n1` | 953,9 Gio | SSD NVMe |
| `nvme0n1p1` | 953,9 Gio | Partition LVM2_member |

![Identification des disques avec lsblk](images/01-lsblk.png)

![Détails des partitions et systèmes de fichiers](images/02-stockage-details.png)

Le volume `nvme--vg-vm--105--disk--0` apparaît dans l'arborescence du NVMe. Il correspond au disque de ma VM de 32 Gio.

![Volumes logiques du NVMe](images/03-volumes-nvme.png)

<a id="lvm"></a>
## 🧱 2. Architecture LVM et Thin Provisioning

```mermaid
flowchart TD
    A[SSD NVMe : nvme0n1 — 953,9 Gio] --> B[Partition nvme0n1p1]
    B --> C[PV : /dev/nvme0n1p1]
    C --> D[VG : nvme-vg]
    D --> E[Thin Pool : data — 953,63 Gio]
    E --> F[Stockage Proxmox : nvme-storage]
    F --> G[VM 105 : vm-105-disk-0 — 32 Gio]
    H[Disque sda — 273,4 Gio] --> I[VG : pve]
    I --> J[local-lvm : data — 166,9 Gio]
```

Pour consulter les informations administratives, j'ai utilisé le Shell Web Proxmox avec le compte autorisé du laboratoire. La commande `sudo` n'était pas disponible dans ma session SSH personnelle ; je n'ai pas modifié les permissions ni installé de paquet sur le serveur partagé.

```bash
pvs
vgs
lvs
```

| Couche | Résultat observé |
|---|---|
| PV | `/dev/nvme0n1p1` |
| VG | `nvme-vg` — environ 953,87 Gio |
| Thin pool | `data` — 953,63 Gio |
| LV de ma VM | `vm-105-disk-0` — 32 Gio |
| Data% du LV | 14,91 % |
| Data% du thin pool | 19,84 % |
| Meta% du thin pool | 15,74 % |

Le VG NVMe affiche zéro espace non attribué au niveau du VG, car le thin pool occupe l'espace disponible. Cela ne signifie pas que le thin pool est plein : son taux d'utilisation des données est de 19,84 %.

![Vérification des PV, VG et LV](images/04-lvm-stockage.png)

<a id="stockages"></a>
## 📊 3. Vérification des stockages Proxmox

```bash
pvesm status
pvesm list nvme-storage --vmid 105
```

| Stockage | Type | Statut | Utilisé | Libre |
|---|---|---|---:|---:|
| `local` | Directory | active | 11,30 % | 88,70 % |
| `local-lvm` | LVM-Thin | active | 3,12 % | 96,88 % |
| `nvme-storage` | LVM-Thin | active | 19,84 % | 80,16 % |

Ces pourcentages concernent le serveur partagé au moment de la capture, et non uniquement ma VM.

```mermaid
pie showData
    title Utilisation du thin pool NVMe (%)
    "Utilisé" : 19.84
    "Libre" : 80.16
```

La commande de vérification retourne le volume `nvme-storage:vm-105-disk-0`, au format `raw`, de 34 359 738 368 octets (32 Gio), associé à la VM 105.

![Stockages actifs et volume NVMe de la VM](images/05-verification-nvme.png)

<a id="vm"></a>
## ✅ 4. Vérification finale de ma VM

```bash
qm config 105
pvesm list local-lvm --vmid 105
qm status 105
```

La configuration de ma VM contient la ligne suivante :

```text
scsi0: nvme-storage:vm-105-disk-0,discard=on,iothread=1,size=32G
```

La liste des volumes sur `local-lvm` filtrée sur la VM 105 ne contient aucune entrée. La commande `qm status 105` retourne `status: running`.

| Critère | Résultat |
|---|---|
| Stockage NVMe existant | Actif et vérifié |
| Disque de la VM sur NVMe | Confirmé |
| Ancien volume de la VM sur local-lvm | Aucun trouvé |
| État de la VM | running |
| Migration effectuée dans ce laboratoire | Non nécessaire : VM créée directement sur NVMe |

![Configuration finale, absence de volume local-lvm et état de la VM](images/06-verification-finale.png)

> [!CAUTION]
> Le NVMe contient les volumes de plusieurs étudiants. Les commandes de partitionnement, de création LVM et d'effacement ne doivent pas être exécutées sur ce disque déjà utilisé. Je n'ai supprimé aucun volume ni modifié les VM des autres étudiants.

<a id="questions"></a>
## 🧠 5. Questions de réflexion

### 1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?

| HDD | SSD SATA | SSD NVMe |
|---|---|---|
| Plateaux mécaniques | Mémoire flash | Mémoire flash |
| Interfaces SATA ou SAS | Interface SATA | Protocole NVMe sur PCIe |
| Généralement plus lent | Plus rapide qu'un HDD | Débits élevés et faible latence |

### 2. Quel est le rôle d'une partition ?

Une partition divise un disque en zones utilisables séparément. Elle peut contenir un système de fichiers ou servir de volume physique LVM.

### 3. À quoi sert un système de fichiers ?

Il organise les données en fichiers et dossiers et gère notamment leurs noms, leur emplacement et leurs permissions. Exemples : ext4, XFS et NTFS.

### 4. Que signifient les acronymes PV, VG et LV ?

- **PV (Physical Volume)** : disque ou partition préparé pour LVM.
- **VG (Volume Group)** : ensemble de volumes physiques formant un espace de stockage.
- **LV (Logical Volume)** : volume logique alloué dans un VG.

### 5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?

LVM-Thin alloue les blocs physiques à mesure qu'ils sont utilisés. Cela optimise l'espace de stockage et permet notamment les snapshots. Il faut surveiller la capacité du pool pour éviter sa saturation.

### 6. Quelle commande permet d'afficher les stockages configurés dans Proxmox ?

```bash
pvesm status
```

### 7. Quel est l'avantage d'utiliser un NVMe pour les machines virtuelles ?

Le NVMe offre généralement une faible latence et de meilleurs débits, ce qui peut améliorer les démarrages et les accès disque simultanés de plusieurs VM. Aucun benchmark de performance n'a été effectué dans ce laboratoire.

<a id="bilan"></a>
## 💡 6. Bilan et apprentissages

- [x] Identifier les disques et partitions avec `lsblk`.
- [x] Comprendre les couches PV, VG, LV et LVM-Thin.
- [x] Vérifier les stockages Proxmox avec `pvesm status`.
- [x] Confirmer que ma VM utilise le SSD NVMe.
- [x] Vérifier l'absence de volume de ma VM sur `local-lvm`.
- [x] Confirmer que ma VM est démarrée.

J'ai compris comment Proxmox organise le stockage physique et les disques virtuels. La VM 105 utilise déjà le stockage cible ; aucune migration ni libération d'un ancien volume n'a donc été nécessaire. L'évaluation finale des critères du laboratoire reste au professeur.

## 📚 Références

- [Consignes INF1085 — 5.Storage](https://github.com/CollegeBoreal/INF1085-201-26A-05/tree/main/5.Storage)
- [Proxmox VE — Storage](https://pve.proxmox.com/wiki/Storage)
- [Proxmox VE — LVM-Thin](https://pve.proxmox.com/wiki/Storage:_LVM_Thin)

---

**Tarek Akli — 300155086 — Groupe 2 — INF1085**
