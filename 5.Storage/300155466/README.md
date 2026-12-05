# 💾 Labo 5 — Gestion du stockage sous Linux et Proxmox VE

- **Numéro étudiant :** 300155466
- **Cours :** INF1085 — Administration Linux

## 1. Objectif du laboratoire

L'objectif de ce laboratoire est de comprendre la gestion du stockage sous Linux et Proxmox VE, d'identifier les disques et de déplacer une machine virtuelle vers un stockage NVMe.

## 2. Les types de stockage

| Type | Description |
|---|---|
| HDD | Disque mécanique, moins rapide |
| SSD SATA | Disque rapide sans pièces mécaniques |
| SSD NVMe | Disque très rapide utilisant PCI Express |

## 3. Identification des disques

La commande suivante permet d'afficher les disques et les partitions du serveur.

```bash
lsblk
```

## 4. Gestion des volumes LVM

LVM permet de gérer les espaces de stockage sous Linux.

- PV : volume physique.
- VG : groupe de volumes.
- LV : volume logique.

Les commandes de vérification sont :

```bash
sudo pvdisplay
sudo vgdisplay
sudo lvdisplay
```

## 5. Les stockages Proxmox

La commande suivante permet de vérifier les stockages disponibles.

```bash
sudo pvesm status
```

| Stockage | Utilisation |
|---|---|
| local | Images ISO et sauvegardes |
| local-lvm | Disques des machines virtuelles |
| nvme-storage | Stockage rapide des machines virtuelles |

## 6. Configuration du stockage NVMe

Les commandes étudiées pour créer un stockage NVMe sont :

```bash
sudo fdisk /dev/nvme0n1
sudo pvcreate /dev/nvme0n1p1
sudo vgcreate nvme-vg /dev/nvme0n1p1
sudo lvcreate -l 100%FREE -T nvme-vg/data
```

Ajout du stockage dans Proxmox :

```bash
sudo pvesm add lvmthin nvme-storage --vgname nvme-vg --thinpool data --content images,rootdir
```

Ces commandes sont à utiliser uniquement si le disque est disponible et non configuré.

## 7. Déplacement du disque de la VM

Afficher les machines virtuelles :

```bash
sudo qm list
```

Vérifier la configuration de la VM :

```bash
sudo qm config <VMID>
```

Déplacer son disque vers le stockage NVMe :

```bash
sudo qm move_disk <VMID> scsi0 nvme-storage
```

## 8. Vérification

```bash
sudo pvesm status
sudo pvesm list nvme-storage
sudo qm status <VMID>
```

Ces commandes permettent de vérifier le stockage et l'état de la machine virtuelle.

## 9. Difficulté rencontrée

La connexion SSH au serveur Proxmox a échoué avec le message « Connection timed out ».

La validation pratique et les captures du serveur restent à compléter.

## 10. Conclusion

Ce laboratoire permet de comprendre les différents types de stockage, le fonctionnement de LVM et la migration des disques des machines virtuelles vers un stockage NVMe.
## 11. Captures du laboratoire

### Identification des disques

La commande lsblk permet de visualiser les disques,
les partitions et les volumes LVM du serveur.

![Identification des disques](images/01-lsblk.png)

### Configuration du stockage NVMe

Le stockage nvme-storage est configuré avec LVM-Thin
et apparaît comme actif dans Proxmox.

![Stockage NVMe](images/02-storage.png)

### Migration de la machine virtuelle

La migration du disque de la VM 103 vers le stockage
NVMe est terminée. La VM reste en fonctionnement.

![Migration](images/03-migration.png)

Les captures proviennent du laboratoire réalisé
en groupe sur server46.

## Conclusion

Ce laboratoire m'a permis de comprendre la gestion
du stockage sous Linux, les volumes LVM et le
déplacement des disques des machines virtuelles
vers un stockage NVMe.
