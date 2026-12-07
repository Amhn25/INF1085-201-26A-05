# 5.Storage — Migration vers le NVMe

Le disque système `scsi0` de 32 Gio était initialement sur `local-lvm`. J’ai lancé la migration vers `nvme-storage` depuis Proxmox. Le journal de la tâche a affiché `TASK OK`.

Après la migration, la configuration de la VM montrait le disque actif sur `nvme-storage`. Ubuntu Server a ensuite démarré depuis ce disque et la connexion locale a réussi.

Le disque source est encore conservé sur `local-lvm`. La libération de cet espace et l’ajout des captures avant et après restent à faire.
