# Mise en place d’une machine virtuelle Ubuntu sur Proxmox VE

## Présentation du laboratoire

Ce laboratoire porte sur la création d’une machine virtuelle Ubuntu à partir d’une image ISO. Le travail commence par la préparation du support d’installation dans Proxmox VE, puis se poursuit avec l’attribution des ressources et le premier essai de démarrage.

Lors de cet essai, QEMU signale un problème de compatibilité lié au processeur. Le message affiché dans Proxmox sert de point de départ au diagnostic.

## Objectifs

- Préparer une image ISO d’Ubuntu pour l’installer dans une machine virtuelle.
- Définir les ressources de la VM en matière de processeur, de mémoire, de stockage et de réseau.
- Lancer la VM depuis Proxmox et consulter le résultat de l’opération.
- Interpréter le message d’erreur reçu au premier démarrage.
- Vérifier le fonctionnement de la VM après l’installation du système.

## Configuration du laboratoire

| Paramètre | Valeur |
|---|---|
| Plateforme de virtualisation | Proxmox VE |
| Nœud Proxmox | `server56` |
| Identifiant de la VM | `106` |
| Nom de la VM | `anta` |
| Système prévu | Ubuntu Linux |
| Processeur virtuel | 1 socket et 1 cœur |
| Mémoire vive | 2 048 MiB (2 GiB) |
| Capacité du disque virtuel | 32 Go |
| Micrologiciel de la VM | SeaBIOS |
| Modèle de carte réseau | VirtIO |

## 1. Télécharger l’image d’installation d’Ubuntu

Ubuntu a été choisi comme système invité. Son image ISO contient les fichiers nécessaires pour amorcer la VM et lancer le programme d’installation.

![Image ISO d’Ubuntu](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/4e964b2f4fc040ac666e81d7606b81adc0ba7e08/3.VMs/300157184/images/Capture%20d%E2%80%99%C3%A9cran%202026-10-01%20212003.png)

## 2. Transférer l’image ISO vers Proxmox

Une fois téléchargée, l’image ISO est importée dans un espace de stockage accessible depuis Proxmox. Elle devient ainsi disponible dans l’assistant de création de la VM pour servir de support d’installation.

![Importation de l’image ISO dans Proxmox](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/4766830eace9b1b16822fadd5fc4ad4f8f878376/3.VMs/300157184/images/Capture%20d%E2%80%99%C3%A9cran%202026-10-01%20214048.png)

## 3. Créer la machine virtuelle sur le nœud `server56`

L’assistant de création est lancé sur le nœud `server56`. La nouvelle machine reçoit l’identifiant `106` et le nom `anta`. Ces deux valeurs permettent de la retrouver dans l’interface de gestion.

## 4. Définir les ressources du processeur

La configuration du processeur est réglée sur **un socket et un cœur**. La machine virtuelle dispose donc d’un seul processeur virtuel (**1 vCPU**).

![Configuration du processeur virtuel](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/414de648c2316e36ba258e366a6593aa237b716c/3.VMs/300157184/images/Capture%20d%E2%80%99%C3%A9cran%202026-10-01%20215545.png)

## 5. Attribuer la mémoire vive

Dans les paramètres de mémoire, la valeur **2 048 MiB** est saisie. Cette quantité correspond à **2 GiB** de RAM attribués à la VM.

![Allocation de la mémoire vive de la VM](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/0c8232d0e5feb14daec8b3a0eb9cece629c6597f/3.VMs/300157184/images/Capture%20d%E2%80%99%C3%A9cran%202026-10-01%20220055.png)

## 6. Préparer le disque du système invité

Un disque virtuel de **32 Go** est ajouté à la configuration. Il servira à recevoir Ubuntu ainsi que les fichiers enregistrés dans la machine virtuelle.

## 7. Ajouter la carte réseau virtuelle

Le modèle **VirtIO** est sélectionné pour l’interface réseau de la VM. Cette interface permettra au système invité de communiquer sur le réseau auquel elle sera reliée dans Proxmox.

![Carte réseau virtuelle VirtIO](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/3b387013d9189a2851542135c618afca74971eaa/3.VMs/300157184/images/Capture%20d%E2%80%99%C3%A9cran%202026-10-01%20220809.png)

## 8. Effectuer le premier essai de démarrage

Une fois la configuration enregistrée, la VM `106` est sélectionnée dans l’interface de Proxmox. Le bouton **Start** lance le premier essai de démarrage avec l’image ISO d’Ubuntu.

![Premier essai de démarrage de la VM](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/138b9037cc256bb83bc2e92d969d278a24ba161d/3.VMs/300157184/images/Capture%20d%E2%80%99%C3%A9cran%202026-10-01%20221046.png)

## 9. Analyser l’erreur de démarrage

Lors du premier essai, Proxmox signale que QEMU a interrompu le démarrage de la VM. Le journal de la tâche contient les lignes suivantes.

```text
host doesn't support requested feature: CPUID[...].AES
TASK ERROR: start failed: QEMU exited with code 1
```

La mention `CPUID[...].AES` indique que la configuration du processeur virtuel demande une fonctionnalité AES indisponible dans l’environnement hôte. Le démarrage échoue donc avant que l’installateur d’Ubuntu puisse se lancer. Le modèle de processeur choisi dans les paramètres de la VM est le premier élément à vérifier pour poursuivre le diagnostic.
