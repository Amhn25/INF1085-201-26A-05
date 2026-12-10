# Laboratoire 5 — Stockage Proxmox

**Étudiant :** Bourhane Kessouri  
**Matricule :** 300150411  
**Cours :** INF1085 — Administration Linux

## Objectif

Déplacer le disque principal de ma VM vers le stockage `nvme-storage`, vérifier le résultat dans Proxmox et conserver l’ancienne copie tant que son retrait n’est pas confirmé.

## Résultat pratique vérifié

Vérifications effectuées dans Proxmox le 10 décembre 2026 :

| Élément | Résultat observé |
| --- | --- |
| VM | 104 — bourhane |
| État | En marche après le déplacement |
| Disque principal | `scsi0`, `nvme-storage:vm-104-disk-0`, 32 Gio |
| Stockage cible | `nvme-storage`, actif, LVM-Thin |
| Volume observé | `vm-104-disk-0`, format `raw`, 32 Gio |
| Tâches | Déplacement du disque et démarrage : OK |
| Ancienne copie | Conservée comme disque inutilisé sur `local-lvm` |

La console noVNC a été ouverte après le démarrage. Proxmox indiquait la VM en marche; la connexion à la session Ubuntu n’a pas été vérifiée. Ne supprime pas l’ancien disque inutilisé sans confirmation du professeur.

## Vérifications reproductibles

Dans le Shell du nœud Proxmox :

```bash
pvesm status
qm list
qm config 104
pvesm list nvme-storage
qm status 104
```

La configuration doit montrer `scsi0` sur `nvme-storage`; la liste du stockage doit contenir `vm-104-disk-0`. `qm status 104` doit indiquer `status: running` lorsque la VM est démarrée.

Pour examiner l’organisation LVM du nœud :

```bash
pvs
vgs
lvs
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
blkid
```

Ces commandes sont proposées pour refaire l’analyse. Les résultats de commandes ne sont pas présentés comme ayant été exécutés; les contrôles ci-dessus ont été faits dans l’interface Proxmox.

## Notions étudiées

- **HDD :** disque à plateaux mécaniques, généralement plus lent qu’un SSD.
- **SSD SATA :** stockage flash relié par l’interface SATA.
- **SSD NVMe :** stockage flash utilisant PCIe, à faible latence et débit élevé.
- **Partition :** division logique d’un disque physique.
- **Système de fichiers :** organisation des fichiers et dossiers sur un volume.
- **PV, VG et LV :** volume physique, groupe de volumes et volume logique de LVM.
- **LVM-Thin :** allocation dynamique de l’espace; il faut surveiller le thin pool.
- **NVMe pour une VM :** peut réduire la latence et accélérer les lectures et écritures.

## Capture de la migration

![Dans Proxmox, le volume vm-104-disk-0 apparaît sur nvme-storage au format raw et avec une taille de 32 Gio.](images/Screenshot%202026-12-10%20144140.png) 
