# 5.Storage — Migration vers le NVMe

Le disque `scsi0` de 32 Gio était sur `local-lvm`. La migration vers `nvme-storage` s’est terminée avec le statut `TASK OK`. Après la migration, le disque actif apparaît sur `nvme-storage` et Ubuntu Server démarre depuis ce disque.

## Vérification après migration

![Disque actif scsi0 sur le stockage NVMe](nvme-proxmox.jpeg)

La copie source est conservée sur `local-lvm`. Une capture du disque avant migration reste à joindre.
