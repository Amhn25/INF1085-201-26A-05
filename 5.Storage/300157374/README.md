# Migration du disque de la VM 104 vers le NVMe

**Yanis Nait Idir** · **300157374** · INF1085

## Configuration de départ

La VM `104` (`VM-300157374`) sur `server56` possédait un disque SCSI de 20 Gio. Dans **Hardware**, son volume actif était `local-lvm:vm-104-disk-0`.

![Disque sur local-lvm](./images/VM104-avant-NVMe.jpg)

## Migration et vérification

Dans Proxmox, sélectionner `Hard Disk (scsi0)`, puis **Disk Action → Move Storage**. Choisir `nvme-storage` comme destination. La tâche **VM 104 - Move disk** a terminé avec `TASK OK`.

![Journal de migration](./images/VM104-migration-NVMe.jpg)

Après la migration, le disque actif `scsi0` pointe vers `nvme-storage:vm-104-disk-0`. La copie source est conservée et apparaît sous **Unused Disk 0**. Elle occupe encore de l’espace sur `local-lvm`.

![Disque actif sur nvme-storage](./images/VM104-apres-NVMe.jpg)
