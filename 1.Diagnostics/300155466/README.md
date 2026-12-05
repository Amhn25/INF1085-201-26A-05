# Diagnostic matériel d'un serveur HP ProLiant

**Numéro étudiant :** 300155466  
**Cours :** INF1085 – Administration Linux

## 1. Introduction

L'objectif de ce laboratoire est de découvrir les composants
matériels d'un serveur HP ProLiant, de comprendre leur
fonctionnement et d'étudier la configuration du BIOS
et du stockage RAID.

## 2. Identification des composants matériels

### Étape 1 : Vue d'ensemble du serveur

Nous avons observé les différents composants internes
du serveur pour comprendre son architecture matérielle.

![Vue ensemble](images/01-vue-ensemble.png)

### Étape 2 : Installation de la mémoire RAM

Nous avons étudié l'installation des barrettes de mémoire
RAM. La mémoire RAM permet de stocker temporairement
les données utilisées par le système.

![Installation RAM](images/02-ram-installation.png)

### Étape 3 : Installation du processeur

Nous avons étudié l'installation du processeur.
Le processeur permet d'exécuter les instructions
et de traiter les données.

![Installation CPU](images/03-cpu-installation.png)

### Étape 4 : Configuration du BIOS

Nous avons accédé au BIOS RBSU pour examiner
les paramètres matériels du serveur.

![BIOS RBSU](images/04-bios-rbsu.png)

### Étape 5 : Identification des disques

Nous avons observé le châssis et les emplacements
des disques physiques du serveur.

![Chassis et disques](images/05-chassis-disques.png)

## 3. Configuration du RAID

### Étape 6 : Configuration du stockage RAID

Nous avons étudié la configuration RAID qui permet
de regrouper plusieurs disques physiques en un
volume logique.

![Configuration RAID](images/07-raid-config.png)

### Étape 7 : Problème rencontré

Un message d'erreur est apparu pendant
la configuration du RAID.

Cette étape montre l'importance de vérifier
les disques et les paramètres du contrôleur RAID.

![Erreur RAID](images/08-raid-error.png)

### Étape 8 : Sauvegarde de la configuration

Nous avons abordé l'étape de sauvegarde
des paramètres de configuration du RAID.

![Sauvegarde RAID](images/09-raid-save.png)

## 4. Commandes Linux de diagnostic

| Commande | Description |
|---|---|
| lscpu | Afficher les informations du processeur |
| lsblk | Afficher les disques et les partitions |
| lspci | Identifier les périphériques PCI |
| free -h | Vérifier la mémoire RAM |
| df -h | Vérifier l'espace disque |
| ip a | Afficher les interfaces réseau |
| uname -a | Afficher les informations du noyau Linux |

## 5. Conclusion

Ce laboratoire nous a permis de mieux comprendre
les composants matériels d'un serveur HP ProLiant,
le rôle du processeur, de la mémoire RAM, des disques,
du BIOS et du stockage RAID.

Nous avons également découvert l'importance du
diagnostic matériel avant l'installation
d'un système de virtualisation comme Proxmox.
