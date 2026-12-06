# Installation de Proxmox VE 9 sur un HP ProLiant DL360 G6

**Étudiant :** yanis Nait idir 
**Matricule :** 300157374 
**Programme :** TSIQ – Techniques des systèmes informatiques

## Objectif du laboratoire

Installer Proxmox VE 9 sur un serveur HP ProLiant DL360 G6, adapter le démarrage à ce matériel et vérifier depuis la console que Linux reconnaît les processeurs, la mémoire, le stockage et les interfaces réseau.

## Partie 1 — Préparation du serveur

### Étape 1 — Mettre le serveur sous tension

Le HP ProLiant DL360 G6 est mis sous tension pour observer son démarrage et accéder aux options de configuration.

<img src="./images/IMG_2855.jpg" width="250">

<img src="./images/IMG_2856.jpg" width="250">

### Étape 2 — Contrôler le matériel au démarrage

Les informations affichées au démarrage sont consultées pour vérifier la configuration matérielle avant l’installation.

<img src="./images/IMG_2857.jpg" width="250">

### Étape 3 — Préparer le stockage

Les disques sont préparés dans l’utilitaire du contrôleur de stockage afin de fournir un volume à l’installateur de Proxmox.

<img src="./images/IMG_2860.jpg" width="250">

<img src="./images/IMG_2863.jpg" width="250">

## Partie 2 — Installation de Proxmox VE 9

### Étape 4 — Démarrer sur le support d’installation

Le serveur démarre à partir du support qui contient l’image d’installation de Proxmox VE 9.

<img src="./images/IMG_2868.jpg" width="250">

### Étape 5 — Ouvrir l’installateur

L’option d’installation est sélectionnée dans le menu de démarrage de Proxmox.

<img src="./images/IMG_2875.jpg" width="250">

### Étape 6 — Adapter les paramètres de démarrage

Les options suivantes sont utilisées sur ce serveur pour permettre le démarrage.

```text
nomodeset acpi=off
```

- `nomodeset` désactive la configuration du mode graphique par le noyau (KMS).
- `acpi=off` désactive la prise en charge de l’ACPI pour contourner un problème de compatibilité au démarrage.

<img src="./images/IMG_2876.jpg" width="250">

### Étape 7 — Choisir le disque cible

Le disque destiné à recevoir Proxmox VE est sélectionné dans l’installateur.

<img src="./images/IMG_2877.jpg" width="250">

### Étape 8 — Régler les paramètres régionaux

Le pays, le fuseau horaire et la disposition du clavier sont renseignés.

<img src="./images/IMG_2878.jpg" width="250">

### Étape 9 — Configurer le compte administrateur

Le compte `root` est configuré pour administrer le serveur. Son mot de passe reste confidentiel.

<img src="./images/IMG_2879.jpg" width="250">

### Étape 10 — Renseigner les paramètres réseau

Les paramètres réseau sont saisis pour permettre l’accès au serveur depuis le réseau.

<img src="./images/IMG_2880.jpg" width="250">

### Étape 11 — Relire le récapitulatif

L’écran récapitulatif permet de vérifier les paramètres choisis avant de les appliquer.

<img src="./images/IMG_2881.jpg" width="250">

### Étape 12 — Lancer l’installation

Après validation des paramètres, l’installation de Proxmox VE 9 commence sur le disque sélectionné.

<img src="./images/IMG_2882.jpg" width="250">

## Partie 3 — Incident de stockage

### Étape 13 — Examiner l’erreur d’initialisation

L’installateur affiche le message suivant.

```text
unable to initialize physical volume /dev/sda3
```

L’erreur concerne l’initialisation de `/dev/sda3` comme volume physique. Après vérification et correction du problème de stockage, l’installation a pu reprendre.

<img src="./images/IMG_2883.jpg" width="250">

## Partie 4 — Premier démarrage

### Étape 14 — Confirmer l’accès à la console

Après l’installation, le serveur démarre sous Proxmox VE et affiche l’invite de connexion.

<img src="./images/IMG_2884.jpg" width="250">

## Partie 5 — Vérification du système

### Étape 15 — Consulter les paramètres du noyau

Cette commande affiche les arguments effectivement transmis au noyau au démarrage. La sortie confirme la présence de `nomodeset acpi=off`.

```bash
cat /proc/cmdline
```

<img src="./images/IMG_2886.jpg" width="250">

### Étape 16 — Identifier les processeurs

La commande `lscpu` indique le modèle **Intel Xeon E5540 à 2,53 GHz** et recense **8 CPU logiques**.

```bash
lscpu
```

<img src="./images/IMG_2889.jpg" width="250">

### Étape 17 — Compter les CPU disponibles

La commande `nproc` renvoie `8`, le nombre d’unités de calcul disponibles pour le processus qui exécute la commande.

```bash
nproc
```

<img src="./images/IMG_2890.jpg" width="250">

### Étape 18 — Vérifier quels CPU sont en ligne

La commande renvoie `0-7`, ce qui confirme que les huit CPU logiques sont en ligne. Les options `noapic` et `nolapic` sont écartées dans ce laboratoire, car elles peuvent modifier la gestion des interruptions.

```bash
cat /sys/devices/system/cpu/online
```

<img src="./images/IMG_2894.jpg" width="250">

### Étape 19 — Contrôler la mémoire vive

La commande `lsmem` affiche les blocs de mémoire reconnus par le noyau et leur état. Le relevé du laboratoire indique environ **66 Go de mémoire en ligne**.

```bash
lsmem
```

<img src="./images/IMG_2888.jpg" width="250">

### Étape 20 — Identifier les disques et leurs volumes

La sortie de `lsblk` affiche le disque principal d’environ **273,4 Go**, les volumes `pve-root`, `pve-swap` et `pve-data`, ainsi qu’un disque NVMe d’environ **953,9 Go**.

```bash
lsblk
```

<img src="./images/IMG_2891.jpg" width="250">

### Étape 21 — Inventorier les périphériques PCI

La sortie de `lspci` permet de repérer les contrôleurs réseau, RAID, VGA et NVMe.

```bash
lspci
```

<img src="./images/IMG_2892.jpg" width="250">

### Étape 22 — Examiner les modules chargés

La commande `lsmod` permet de repérer les modules du noyau associés au stockage HP, au NVMe et aux interfaces réseau.

```bash
lsmod
```

<img src="./images/IMG_2893.jpg" width="250">

### Étape 23 — Observer les interruptions

La commande affiche les compteurs d’interruptions par CPU et permet d’observer leur répartition.

```bash
cat /proc/interrupts
```

<img src="./images/IMG_2895.jpg" width="250">

## Partie 6 — Vérification du réseau

### Étape 24 — Lister les interfaces et leurs adresses

La commande `ip a` affiche les interfaces physiques, leurs adresses et le pont réseau `vmbr0`.

```bash
ip a
```

<img src="./images/IMG_2896.jpg" width="250">

### Étape 25 — Repérer le pont de Proxmox

Le pont `vmbr0` permet de relier les interfaces réseau virtuelles des machines virtuelles au réseau de l’hôte, selon la configuration du serveur.

<img src="./images/IMG_2897.jpg" width="250">

### Étape 26 — Tester la connectivité

Les réponses au test `ping` confirment que l’adresse `10.7.237.28` est joignable depuis le serveur.

```bash
ping 10.7.237.28
```

<img src="./images/IMG_2898.jpg" width="250">

## Questions de réflexion

### 1. Quel est le rôle de `nomodeset` ?

Ce paramètre empêche le noyau d’activer le *Kernel Mode Setting* (KMS). Il peut aider à démarrer lorsque l’initialisation du pilote graphique provoque un écran noir ou un blocage.

### 2. Pourquoi utiliser `acpi=off` sur un serveur ancien ?

Le BIOS fournit des tables ACPI au noyau. Lorsqu’un problème lié à ces tables bloque le démarrage, `acpi=off` peut permettre de démarrer en désactivant la prise en charge de l’ACPI.

### 3. À quoi servent ACPI et APIC ?

L’ACPI fournit au système des informations pour configurer le matériel et gérer l’alimentation. L’APIC organise la distribution des interruptions matérielles aux processeurs.

### 4. Pourquoi `nolapic` peut-il réduire le nombre de CPU utilisables ?

Le contrôleur APIC local participe à la gestion des interruptions de chaque processeur. Sa désactivation peut empêcher le noyau d’activer ou d’utiliser certains CPU logiques.

### 5. Comment vérifier les paramètres reçus par le noyau ?

La commande suivante affiche la ligne de commande effectivement transmise au noyau.

```bash
cat /proc/cmdline
```

Dans ce laboratoire, la sortie contient `nomodeset acpi=off`.

## Conclusion

Proxmox VE 9 a démarré sur le HP ProLiant DL360 G6 après la résolution de l’erreur de stockage. Les contrôles depuis la console ont confirmé que huit CPU logiques étaient en ligne et que le système reconnaissait la mémoire et les volumes de stockage. Le test réseau a confirmé que l’adresse `10.7.237.28` était joignable depuis le serveur. L’installation est prête pour la prochaine étape du laboratoire, la création de machines virtuelles.
