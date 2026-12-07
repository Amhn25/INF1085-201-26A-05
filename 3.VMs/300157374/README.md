# Mise en place d’une machine virtuelle Ubuntu sur Proxmox VE

**Étudiant :** Yanis Nait Idir
**Matricule :** 300157374

## Présentation du laboratoire

Ce laboratoire porte sur la création d’une machine virtuelle Ubuntu à partir d’une image ISO. Le travail commence par l’importation du support d’installation dans Proxmox VE, puis se poursuit avec la configuration des ressources et le premier essai de démarrage.

Lors de cet essai, QEMU signale un problème de compatibilité lié au processeur. Le message affiché dans Proxmox sert de point de départ au diagnostic.

## Objectifs

- Préparer une image ISO d’Ubuntu pour l’installation dans une machine virtuelle.
- Configurer le processeur, la mémoire, le stockage et le réseau de la VM.
- Lancer la VM dans Proxmox et consulter le résultat de l’opération.
- Interpréter l’erreur reçue au premier démarrage.
- Vérifier le fonctionnement de la VM après l’installation du système.

## Configuration du laboratoire

| Paramètre | Valeur |
|---|---|
| Hyperviseur | Proxmox VE |
| Nœud | `server56` |
| Identifiant de la VM | `106` |
| Nom de la VM | `anta` |
| Système prévu | Ubuntu Linux |
| Processeur virtuel | 1 socket et 1 cœur |
| Mémoire vive | 2 048 MiB (2 GiB) |
| Disque virtuel | 32 Go |
| BIOS | SeaBIOS |
| Carte réseau virtuelle | VirtIO |

## 1. Télécharger l’image ISO d’Ubuntu

L’image ISO d’Ubuntu contient les fichiers nécessaires pour amorcer la machine virtuelle et lancer l’installation du système.

![Image ISO d’Ubuntu](./images/1.png)

## 2. Importer l’image ISO dans Proxmox

L’image téléchargée est transférée vers un espace de stockage accessible depuis Proxmox. Elle peut ensuite être sélectionnée comme support d’installation dans l’assistant de création de la VM.

![Importation de l’image ISO dans Proxmox](./images/2.png)

## 3. Créer la machine virtuelle

L’assistant de création est lancé sur le nœud `server56`. La machine reçoit l’identifiant `106` et le nom `anta` pour être facilement retrouvée dans l’interface de gestion.

## 4. Configurer le processeur virtuel

Le processeur est configuré avec **un socket et un cœur**. Cela donne à la machine virtuelle **1 vCPU**.

![Configuration du processeur virtuel](./images/3.png)

## 5. Attribuer la mémoire vive

Une quantité de **2 048 MiB**, soit **2 GiB**, est attribuée à la machine virtuelle.

![Allocation de la mémoire vive de la VM](./images/4.png)

## 6. Préparer le disque virtuel

Un disque virtuel de **32 Go** est ajouté pour accueillir Ubuntu et les fichiers du système invité.

## 7. Configurer la carte réseau

Le modèle **VirtIO** est sélectionné pour l’interface réseau virtuelle. Cette interface permettra à Ubuntu de communiquer sur le réseau auquel la VM sera reliée dans Proxmox.

![Carte réseau virtuelle VirtIO](./images/5.png)

## 8. Effectuer le premier essai de démarrage

Une fois la configuration enregistrée, la VM `106` est sélectionnée dans Proxmox. Le bouton **Start** lance le premier essai de démarrage.

![Premier essai de démarrage de la VM](./images/6.png)

## 9. Analyser l’erreur de démarrage

Au premier essai, QEMU interrompt le démarrage de la machine virtuelle. Le journal de la tâche affiche le message suivant.

```text
host doesn't support requested feature: CPUID[...].AES
TASK ERROR: start failed: QEMU exited with code 1
```

La mention `CPUID[...].AES` indique que la configuration du processeur virtuel demande la fonctionnalité AES, qui est indisponible dans l’environnement hôte. L’échec survient avant le lancement de l’installateur d’Ubuntu. Le modèle de processeur sélectionné dans les paramètres de la VM est le premier élément à vérifier pour poursuivre le diagnostic.


## Reprise du laboratoire — VM 104

Le 7 décembre 2026, la VM `104` (`VM-300157374`) a été créée sur `server56` avec 1 vCPU (`x86-64-v2`), 2 Gio de RAM et un disque de 20 Gio. Ubuntu Server 24.04.5 LTS a été installé. Après éjection de l’ISO, la VM a démarré depuis son disque NVMe et affiché l’invite de connexion `vm-300157374 login:`.

[Rapport et captures de la migration NVMe](../../5.Storage/300157374/README.md)
