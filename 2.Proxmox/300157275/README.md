# TP2 — Proxmox VE 9

**Yahia Benkara — 300157275**  
Techniques des systèmes informatiques

## Objectif

Comprendre l’installation de Proxmox sur un serveur HP ProLiant DL360 G6 et vérifier le fonctionnement du système. Les vérifications pratiques ont été réalisées sur le serveur existant `server46` (10.7.236.199), avec autorisation. Je n’ai pas réinstallé le serveur partagé.

## Procédure d’installation étudiée

Selon les consignes du laboratoire, préparer une clé USB avec l’ISO Proxmox VE 9 et Rufus, démarrer le serveur sur USB avec F11, puis modifier la ligne de démarrage avec `e` pour ajouter `nomodeset acpi=off`. Démarrer avec Ctrl+X ou F10, sélectionner le disque système et configurer le compte administrateur, le nom d’hôte et le réseau. Cette procédure est décrite à titre théorique.

## Vérifications pratiques

### Paramètres du noyau

`cat /proc/cmdline` confirme la présence de `nomodeset acpi=off` sur le noyau 7.0.2-6-pve. L’interface affiche Proxmox VE 9.2.2.

![Paramètres du noyau](images/02-parametres-noyau.png)

### Processeurs

`lscpu | head -n 15` indique deux sockets Intel Xeon E5540 à 2,53 GHz, quatre cœurs par socket et un thread par cœur.

![Processeurs](images/03-verification-processeurs.png)

`nproc` retourne 8. La commande `cat /sys/devices/system/cpu/online` retourne `0-7`.

![CPU disponibles](images/04-nombre-processeurs.png)

![CPU actifs](images/05-processeurs-actifs.png)

### Mémoire

`lsmem` indique 66 G de mémoire en ligne et 0 B hors ligne, avec des blocs de 2 G.

![Mémoire](images/06-verification-memoire.png)

### Stockage

`lsblk` et `lsblk -d` montrent un disque `sda` de 273,4 G et un NVMe `nvme0n1` de 953,9 G. Le volume LVM NVMe observé fait 953,6 G.

![Disques](images/07-verification-stockage.png)

### Périphériques et modules

`lspci` identifie notamment le contrôleur RAID HP Smart Array G6, les interfaces Broadcom BCM5709, le contrôleur graphique ATI ES1000 et le NVMe SK hynix PC811. `lsmod` confirme notamment les modules `nvme`, `nvme_core`, `hpsa` et `bnx2`.

![PCI](images/08-peripheriques-pci.png)

### Réseau

`ip a` affiche des interfaces virtuelles associées au bridge `vmbr0`. La capture ne montre pas l’adresse IP du bridge. L’accès Web au serveur a été vérifié depuis Windows sur le port 8006.

![Réseau](images/09-reseau.png)

## Questions de réflexion

1. **À quoi sert `nomodeset` ?** Il désactive l’initialisation graphique avancée KMS au démarrage afin de limiter les problèmes d’affichage sur du matériel ancien.
2. **Pourquoi un ancien BIOS peut-il nécessiter `acpi=off` ?** Ses tables ACPI peuvent être incompatibles avec un noyau récent. Désactiver ACPI peut permettre le démarrage, au prix de certaines fonctionnalités de gestion matérielle et énergétique.
3. **Différence entre ACPI et APIC ?** ACPI concerne la configuration matérielle et la gestion de l’énergie; APIC concerne la distribution des interruptions aux processeurs.
4. **Pourquoi `nolapic` peut-il réduire le nombre de processeurs visibles ?** Il désactive le contrôleur d’interruptions local, ce qui peut empêcher le fonctionnement multiprocesseur.
5. **Quelle commande vérifie les paramètres du noyau ?** `cat /proc/cmdline`.

## Conclusion

Les vérifications confirment que Proxmox est accessible et que les huit CPU logiques, la mémoire et les disques sont détectés. Le serveur partagé n’a subi aucune réinstallation ni modification de configuration. La vérification des interruptions n’a pas été réalisée.

## Références

- [Consignes du professeur](../README.md)
- [Rapport de référence — 300150564](../300150564/README.md)
