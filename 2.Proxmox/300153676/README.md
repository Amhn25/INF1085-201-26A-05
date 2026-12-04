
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

## Vérifications sur le serveur

### Paramètres de démarrage et processeurs

```bash
cat /proc/cmdline
lscpu
nproc
```

Résultats :

- Paramètres nomodeset et acpi=off présents.
- Deux processeurs Intel Xeon E5540 à 2,53 GHz.
- Quatre cœurs par processeur.
- Un thread par cœur.
- Huit CPU disponibles.

![Vérification CPU et GRUB](images/verification-cpu-grub.png)

### Mémoire

```bash
lsmem
```

La commande affiche 66G de mémoire en ligne et 0B hors ligne.

![Vérification de la mémoire](images/verification-memoire.png)

### Disques

```bash
lsblk
```

Le stockage LVM et le disque NVMe de 953,9G sont détectés.

![Vérification des disques](images/verification-disques.png)

### Périphériques PCI

```bash
lspci
```

Les cartes réseau Broadcom, le contrôleur RAID HP Smart Array G6 et le SSD NVMe SK hynix sont détectés.

![Vérification PCI](images/verification-pci.png)

### Modules du noyau

```bash
lsmod
```

Les modules nvme, hpsa, bnx2 et dm_thin_pool sont chargés.

![Vérification des modules](images/verification-modules.png)

### Configuration réseau

```bash
ip a show vmbr0
ip route show default
```

- Interface : vmbr0
- Adresse IP : 10.7.236.198/23
- Passerelle : 10.7.237.1

![Vérification du réseau](images/verification-reseau.png)

### Configuration DNS

```bash
cat /etc/resolv.conf
```

Serveur DNS : 8.8.8.8

![Vérification DNS](images/verification-dns.png)

## Résultat final

- [x] Proxmox VE 9 installé
- [x] Paramètres de démarrage vérifiés
- [x] Deux processeurs détectés
- [x] Huit cœurs disponibles
- [x] Mémoire vérifiée
- [x] Disques détectés
- [x] Périphériques PCI vérifiés
- [x] Modules du noyau vérifiés
- [x] Adresse IP et passerelle vérifiées
- [x] DNS vérifié

Serveur : server198

Interface Web : https://10.7.236.198:8006

Proxmox est opérationnel et héberge des machines virtuelles Linux.
