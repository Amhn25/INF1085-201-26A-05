
# Installation de Proxmox VE sur le DL360 G6

Lyes Medjahed · 300153676 · Groupe 2

## Installation de Proxmox

La fiche du cours prévoit un démarrage sur la clé USB Proxmox, puis une installation sur le volume RAID.

![Menu d'installation de Proxmox](images/installation-proxmox.jpeg)

## Configuration de GRUB

Configuration des paramètres de démarrage nomodeset et acpi=off pour la compatibilité avec le serveur HP ProLiant DL360 G6.

![Configuration de GRUB](images/configuration-grub.jpeg)

## Questions de réflexion

1. `nomodeset` désactive le réglage du mode vidéo par le noyau. Il peut permettre à l’installateur de rester visible sur une ancienne carte graphique.
2. Un ancien BIOS peut fournir des tables ACPI incompatibles avec Linux. `acpi=off` désactive leur utilisation pour le dépannage.
3. ACPI décrit le matériel et gère notamment l’énergie. APIC sert à distribuer les interruptions aux processeurs.
4. `nolapic` désactive le contrôleur local d’interruptions. Sur ce matériel, cela peut empêcher Linux de démarrer les autres processeurs logiques.
5. `cat /proc/cmdline` affiche les paramètres utilisés pour le démarrage actuel.

## Vérification sur le serveur

- `lscpu` : affiche les processeurs et les cœurs détectés.
- `free -h` : affiche la mémoire.
- `lsblk` : affiche les disques.
- `lspci` : affiche les périphériques PCI.

## Résultat

L’interface Proxmox du groupe est accessible depuis le réseau du laboratoire.

- Serveur : server198
- Adresse IP : 10.7.236.198
- Interface Web : https://10.7.236.198:8006

Proxmox est opérationnel.
