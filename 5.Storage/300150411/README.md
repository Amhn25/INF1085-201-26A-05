# Laboratoire 5 — Stockage Proxmox

**Étudiant :** Bourhane Kessouri  
**Matricule :** 300150411  
**Cours :** INF1085 — Administration Linux

## Objectif

Ce laboratoire porte sur les stockages Linux et Proxmox VE : disques, partitions, systèmes de fichiers, LVM, LVM-Thin et stockage NVMe. La partie pratique consiste à déplacer le disque principal de ma VM vers le stockage nvme-storage et à vérifier le résultat sans supprimer l’ancienne copie.

## Résultat pratique vérifié

Vérifications effectuées dans Proxmox le **10 décembre 2026** :

| Élément | Résultat observé |
| --- | --- |
| VM personnelle | **104 — bourhane** |
| État de la VM | **En marche** dans Proxmox après le déplacement |
| Disque principal | **scsi0**, nvme-storage:vm-104-disk-0, **32 Gio** |
| Stockage cible | nvme-storage, actif, de type **LVM-Thin** |
| Volume dans le contenu du stockage | vm-104-disk-0, format raw, **32 Gio** |
| Historique des tâches | Déplacement du disque et démarrage de la VM : **OK** |
| Ancienne copie | Conservée comme disque inutilisé sur local-lvm; elle n’a pas été supprimée |

La console noVNC de la VM a été ouverte après son démarrage. L’état **running** et la console sont confirmés dans Proxmox; la connexion à la session Ubuntu n’a pas été vérifiée ici.

> **Important :** garder l’ancien disque inutilisé jusqu’à ce que le professeur confirme qu’il peut être supprimé. Ne supprimer aucun disque de l’hôte.

## Vérifications reproductibles

Les commandes suivantes permettent de refaire les vérifications dans le Shell du nœud Proxmox :

    pvesm status
    qm list
    qm config 104
    pvesm list nvme-storage
    qm status 104

Après la migration, la configuration doit montrer le disque scsi0 sur nvme-storage, et la liste du stockage doit contenir vm-104-disk-0. La commande qm status 104 doit indiquer status: running lorsque la VM est démarrée.

Pour examiner l’organisation LVM du nœud, on peut aussi consulter :

    pvs
    vgs
    lvs
    lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
    blkid

Ces commandes sont proposées pour l’analyse du nœud; aucun résultat de commande n’est présenté ici comme ayant été exécuté. Les contrôles décrits dans la section précédente ont été faits dans l’interface Proxmox.

## Notions étudiées

- **HDD :** disque à plateaux mécaniques; généralement plus lent qu’un SSD.
- **SSD SATA :** stockage flash connecté par l’interface SATA.
- **SSD NVMe :** stockage flash qui utilise PCIe et offre généralement une faible latence et un débit élevé.
- **Partition :** division logique d’un disque physique en espaces séparés.
- **Système de fichiers :** structure qui organise les fichiers et dossiers sur un volume.
- **PV, VG et LV :** un Physical Volume est utilisé par LVM; un Volume Group rassemble des PV; un Logical Volume est créé dans l’espace du VG.
- **LVM-Thin :** permet l’allocation dynamique de l’espace et prend en charge les snapshots. Il faut surveiller l’espace du thin pool afin d’éviter sa saturation.
- **Intérêt du NVMe pour une VM :** débit élevé et latence réduite, ce qui peut améliorer les opérations de lecture et d’écriture.

## Résumé

Le disque principal de la VM 104 a été déplacé de local-lvm vers nvme-storage. Proxmox confirme le nouveau volume de 32 Gio, la réussite de la tâche de déplacement et le redémarrage de la VM. L’ancienne copie reste conservée sur local-lvm comme disque inutilisé.


## Capture de la migration

![Le disque vm-104-disk-0 apparaît sur nvme-storage, au format raw et avec une taille de 32 Gio.](images/Capture%20d%27%C3%A9cran%202026-12-10%20142526.png)
