# 3.VMs — Compte rendu

Ubuntu Server 24.04.5 LTS a été installé dans Proxmox avec 2 vCPU, 2 Gio de mémoire et un disque de 32 Gio sur stockage NVMe.

Après le retrait de l’ISO, la machine a démarré sur son disque et la connexion locale a réussi. `hostnamectl`, `ip -br address` et `lsblk` ont confirmé le système, la configuration DHCP et les partitions.

## Capture de la console Ubuntu

![Nom d’hôte, processeurs, mémoire et volumes](images/ubuntu-console.png)

## Configuration matérielle dans Proxmox

![Deux vCPU, 2 Gio de RAM et disque NVMe de 32 Gio](images/vm108-materiel-proxmox.png)
