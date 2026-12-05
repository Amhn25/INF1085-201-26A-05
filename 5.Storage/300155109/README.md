# Gestion du stockage NVMe dans Proxmox VE

## 1. Informations générales

- **Étudiante :** Alexia Kabore
- **Numéro de dossier :** 300155109
- **Cours :** INF1085-201-26A-05
- **Serveur Proxmox :** server46
- **Stockage ajouté :** `nvme-storage`
- **Type de stockage :** LVM-Thin
- **Machine virtuelle :** 105 – `ubuntu-Alexia`

## 2. Objectifs du laboratoire

L'objectif de ce laboratoire est de comprendre l'organisation du stockage dans un système Linux et dans Proxmox VE, puis d'ajouter un disque NVMe comme stockage destiné aux machines virtuelles.

Ce laboratoire permet notamment de :

- Identifier les disques présents dans un système Linux.
- Comprendre les partitions et les systèmes de fichiers.
- Comprendre les notions de LVM : PV, VG et LV.
- Comprendre le fonctionnement de LVM-Thin.
- Ajouter un stockage NVMe dans Proxmox VE.
- Déplacer le disque d'une machine virtuelle vers le nouveau stockage.

## 3. Importance du stockage

Le stockage permet de conserver les données de manière permanente. Dans un environnement Proxmox, il est notamment utilisé pour conserver :

- Les systèmes d'exploitation.
- Les données des machines virtuelles.
- Les sauvegardes.
- Les images ISO.
- Les conteneurs.

Le stockage est donc essentiel au fonctionnement des machines virtuelles et à la conservation de leurs données.

## 4. Les différents types de stockage

Il existe plusieurs types de disques utilisés dans les systèmes informatiques.

| Type | Caractéristiques |
|---|---|
| HDD | Grande capacité, coût généralement faible, vitesse plus limitée |
| SSD SATA | Plus rapide qu'un HDD et sans pièces mécaniques |
| SSD NVMe | Très rapide, utilise l'interface PCI Express |

Le NVMe est particulièrement intéressant pour Proxmox, car il permet d'obtenir de bonnes performances lors de l'utilisation des machines virtuelles.

## 5. Identification des disques sous Linux

Pour afficher les périphériques de stockage présents dans le système, la commande suivante est utilisée :

```bash
lsblk
```

Elle permet d'identifier les disques, leurs partitions et leur organisation.

Pour obtenir davantage d'informations sur les disques et les partitions :

```bash
fdisk -l
```

Pour identifier les systèmes de fichiers :

```bash
blkid
```

**Capture 1 – Identification des disques avec `lsblk`**

![Identification des disques](images/01-lsblk.png)

**Capture 2 – Informations détaillées avec `fdisk -l`**

![Informations des disques](images/02-fdisk.png)

## 6. Partitions et systèmes de fichiers

Un disque physique peut être divisé en plusieurs partitions. Une partition permet d'organiser l'espace disponible sur le disque.

Exemple d'organisation :

```text
nvme0n1
└── nvme0n1p1
```

Un système de fichiers permet d'organiser les données à l'intérieur d'une partition.

Quelques exemples de systèmes de fichiers :

- ext4
- xfs
- NTFS
- FAT32

La commande `blkid` permet d'identifier le type de système de fichiers utilisé.

## 7. Introduction à LVM

LVM signifie **Logical Volume Manager**. Il permet de gérer l'espace de stockage de manière flexible sous Linux.

LVM repose sur trois éléments principaux :

| Élément | Signification | Fonction |
|---|---|---|
| PV | Physical Volume | Disque ou partition utilisé par LVM |
| VG | Volume Group | Groupe qui rassemble un ou plusieurs PV |
| LV | Logical Volume | Volume logique créé à partir d'un VG |

Architecture générale :

```text
Disque ou partition
        │
        ▼
       PV
        │
        ▼
       VG
        │
        ▼
       LV
```

Cette organisation permet de gérer les ressources de stockage de manière plus souple.

## 8. LVM-Thin dans Proxmox

Proxmox VE utilise notamment LVM-Thin pour stocker les disques des machines virtuelles.

Le Thin Provisioning permet d'allouer virtuellement de l'espace aux machines virtuelles sans réserver immédiatement toute la capacité annoncée.

Architecture :

```text
Disque NVMe
     │
     ▼
     PV
     │
     ▼
     VG
     │
     ▼
  Thin Pool
     │
     ▼
Disques des VM
```

LVM-Thin permet ainsi une gestion plus flexible de l'espace disponible.

## 9. Les stockages dans Proxmox VE

Proxmox propose différents types de stockage selon leur utilisation.

| Stockage | Type | Utilisation |
|---|---|---|
| `local` | Directory | Images ISO, sauvegardes et templates |
| `local-lvm` | LVM-Thin | Disques des machines virtuelles et conteneurs |
| `nvme-storage` | LVM-Thin | Disques des machines virtuelles sur le NVMe |

Pour afficher les stockages configurés dans Proxmox, la commande suivante est utilisée :

```bash
pvesm status
```

Cette commande permet notamment de vérifier le type de stockage, sa capacité, l'espace utilisé et l'espace disponible.

**Capture 3 – Vérification des stockages avec `pvesm status`**

![Stockages Proxmox](images/03-pvesm-status.png)

## 10. Ajout du disque NVMe comme stockage Proxmox

Un disque NVMe a été configuré afin de créer un nouveau stockage destiné aux machines virtuelles.

L'organisation du stockage repose sur LVM et LVM-Thin :

```text
NVMe
 │
 ▼
Partition
 │
 ▼
Physical Volume (PV)
 │
 ▼
Volume Group (VG)
 │
 ▼
Thin Pool
 │
 ▼
nvme-storage
```

Le stockage `nvme-storage` a été ajouté dans Proxmox avec le type `LVM-Thin`.

Il est ensuite devenu disponible pour accueillir les disques des machines virtuelles.

**Capture 4 – Stockage NVMe disponible dans Proxmox**

![Stockage NVMe](images/04-nvme-storage.png)

## 11. Déplacement d'une machine virtuelle vers le stockage NVMe

### 11.1 Identification de la machine virtuelle

La première étape consiste à afficher les machines virtuelles présentes sur le serveur :

```bash
qm list
```

La machine virtuelle utilisée pour ce laboratoire est :

- **VM ID :** 105
- **Nom :** ubuntu-Alexia

### 11.2 Vérification du stockage initial

La configuration de la machine virtuelle est consultée avec :

```bash
qm config 105
```

Avant le déplacement, le disque principal était situé sur le stockage `local-lvm`.

Exemple de configuration initiale :

```text
scsi0: local-lvm:vm-105-disk-0,size=32G
```

**Capture 5 – Configuration de la VM avant le déplacement**

![Configuration avant déplacement](images/05-vm-avant.png)

### 11.3 Déplacement du disque vers NVMe

La commande suivante a été exécutée sur le serveur Proxmox :

```bash
qm move_disk 105 scsi0 nvme-storage --delete 1
```

Cette commande permet de déplacer le disque `scsi0` de la machine virtuelle 105 vers le stockage `nvme-storage`.

L'option `--delete 1` demande la suppression du disque source après la réussite de la copie.

Le transfert du disque de 32 Go s'est terminé avec succès.

**Capture 6 – Déplacement du disque vers nvme-storage**

![Déplacement du disque](images/06-deplacement-disque.png)

### 11.4 Vérification après le déplacement

Après le transfert, la configuration de la machine virtuelle est vérifiée à nouveau :

```bash
qm config 105
```

La configuration confirme que le disque principal utilise maintenant `nvme-storage`.

Exemple de résultat attendu :

```text
scsi0: nvme-storage:vm-105-disk-0,size=32G
```

Pour vérifier la présence du disque dans le stockage NVMe :

```bash
pvesm list nvme-storage
```

**Capture 7 – Configuration de la VM après le déplacement**

![Configuration après déplacement](images/07-vm-apres.png)

**Capture 8 – Disque de la VM présent dans le stockage NVMe**

![Disque dans le stockage NVMe](images/08-pvesm-list.png)

## 12. Vérification du fonctionnement de la machine virtuelle

Après le déplacement du disque, la machine virtuelle `ubuntu-Alexia` a été démarrée afin de vérifier que son système d'exploitation fonctionnait toujours correctement.

La machine virtuelle a démarré avec succès après le transfert vers le stockage NVMe.

**Capture 9 – Machine virtuelle Ubuntu démarrée après le déplacement**

![VM Ubuntu démarrée](images/09-vm-demarree.png)

## 13. Résumé du déplacement

Avant le déplacement :

```text
local-lvm
    │
    └── VM 105 – ubuntu-Alexia
             │
             └── Disque scsi0 (32 Go)
```

Après le déplacement :

```text
nvme-storage
    │
    └── VM 105 – ubuntu-Alexia
             │
             └── Disque scsi0 (32 Go)
```

Le disque de la machine virtuelle utilise maintenant le stockage NVMe au lieu de `local-lvm`.

## 14. Conclusion

Ce laboratoire m'a permis de mieux comprendre l'organisation du stockage sous Linux et dans Proxmox VE.

J'ai appris à identifier les disques et les partitions, à comprendre les concepts de LVM et de LVM-Thin, ainsi qu'à vérifier les stockages configurés dans Proxmox.

J'ai également ajouté un stockage NVMe nommé `nvme-storage`, puis déplacé le disque principal de ma machine virtuelle `ubuntu-Alexia` vers ce nouveau stockage.

La vérification de la configuration et le démarrage de la machine virtuelle ont confirmé que le déplacement s'est déroulé correctement.

**Résultat final :** le disque de la VM 105 est maintenant hébergé sur `nvme-storage`.
