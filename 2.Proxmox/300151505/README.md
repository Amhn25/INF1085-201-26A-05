
# Installation de Proxmox VE — Serveur server25

**Nom et prénom :** Arezqi Aiden  
**Numéro étudiant :** 300151505  
**Date :** 24 septembre 2026  
**Lieu :** Laboratoire du Collège Boréal  
**Logiciel :** Proxmox VE 9.2  

---

## 1. Introduction

Proxmox VE est une plateforme de virtualisation open source permettant de créer et de gérer plusieurs machines virtuelles (KVM) et conteneurs (LXC) sur un même serveur physique.

L'objectif de ce laboratoire est d'installer Proxmox VE à partir d'une clé USB, de configurer les paramètres réseau et de vérifier le bon fonctionnement du serveur après son installation.

## 2. Étapes de l'installation

### Étape 1 — Démarrage à partir de la clé USB

![Menu de démarrage](images/etape-01-menu-demarrage.jpg)

J'ai démarré le serveur à partir de la clé USB contenant l'image ISO de Proxmox VE.

Dans le menu de démarrage, j'ai sélectionné **Install Proxmox VE (Graphical)** afin de procéder à l'installation avec une interface graphique.

### Étape 2 — Acceptation de la licence

![Licence EULA](images/etape-02-licence-eula.jpg)

L'installateur affiche le contrat de licence de Proxmox VE.

J'ai accepté les conditions d'utilisation en cliquant sur **I agree** pour poursuivre l'installation.

### Étape 3 — Configuration du mot de passe administrateur

![Mot de passe](images/etape-03-mot-de-passe.jpg)

J'ai configuré un mot de passe sécurisé pour le compte administrateur `root`.

Ce compte permet d'administrer le serveur, de modifier sa configuration et de gérer les machines virtuelles.

### Étape 4 — Configuration de l'adresse courriel

![Mot de passe et courriel](images/etape-04-mot-de-passe-email.jpg)

J'ai renseigné une adresse courriel afin de recevoir les notifications et les alertes concernant le fonctionnement du serveur Proxmox.

### Étape 5 — Configuration réseau initiale

![Configuration réseau initiale](images/etape-05-reseau-defaut.jpg)

L'installateur propose une configuration réseau par défaut.

Cette configuration comprend :

- L'interface réseau de gestion.
- Le nom d'hôte du serveur.
- L'adresse IP.
- La passerelle par défaut.
- Le serveur DNS.

### Étape 6 — Configuration réseau finale

![Configuration réseau finale](images/etape-06-reseau-configure.jpg)

J'ai modifié les paramètres réseau afin de permettre l'accès au serveur depuis le réseau du laboratoire.

| Paramètre | Valeur |
|---|---|
| Interface réseau | nic0 |
| Nom d'hôte (FQDN) | server25.labinfo.local |
| Adresse IP | 192.168.100.2/24 |
| Masque de sous-réseau | 255.255.255.0 |
| Passerelle | 192.168.100.1 |
| Serveur DNS | 192.168.100.1 |

Cette configuration permet d'accéder à l'interface d'administration de Proxmox depuis un navigateur Web.

### Étape 7 — Vérification des paramètres

![Résumé de l'installation](images/etape-07-resume-installation.jpg)

Avant de lancer l'installation, j'ai vérifié les paramètres affichés dans le résumé.

| Paramètre | Valeur |
|---|---|
| Disque d'installation | /dev/sda |
| Système de fichiers | ext4 |
| Pays | Canada |
| Fuseau horaire | America/Toronto |
| Clavier | en-us |
| Nom du serveur | server25 |
| Adresse IP | 192.168.100.2/24 |
| Passerelle | 192.168.100.1 |

Après avoir vérifié les informations, j'ai cliqué sur **Install** pour lancer l'installation.

L'option de redémarrage automatique après l'installation est activée.

### Étape 8 — Installation de Proxmox VE

![Installation en cours](images/etape-08-installation-en-cours.jpg)

Pendant cette étape, l'installateur effectue automatiquement plusieurs opérations :

- Création des partitions du disque.
- Formatage du système de fichiers.
- Copie des fichiers système.
- Installation des composants de Proxmox VE.
- Configuration du système et du réseau.

Une fois l'installation terminée, le serveur redémarre automatiquement.

### Étape 9 — Premier démarrage du serveur

![Premier démarrage](images/etape-09-premier-demarrage.jpg)

Après le redémarrage, le serveur affiche l'adresse permettant d'accéder à l'interface Web de Proxmox :

**https://192.168.100.2:8006/**

Pour me connecter directement à la console du serveur, j'ai utilisé le compte administrateur suivant :

- Utilisateur : `root`
- Mot de passe : celui défini pendant l'installation.

Une tentative de connexion avec une adresse courriel peut provoquer une erreur `Login incorrect`, car la console attend le nom d'utilisateur `root`.

Une fois la connexion réussie, l'invite de commande apparaît :

```bash
root@server25:~#
```

### Étape 10 — Vérification des disques et des partitions

![Vérification des disques](images/etape-10-verification-lsblk.jpg)

Pour vérifier les disques et les partitions créées pendant l'installation, j'ai utilisé la commande suivante :

```bash
lsblk
```

Cette commande permet d'afficher les périphériques de stockage, leurs partitions, leurs tailles et leurs points de montage.

| Périphérique | Taille | Description |
|---|---|---|
| sda | 273,4 Go | Disque principal |
| sda1 | 1007 Ko | Partition de démarrage BIOS |
| sda2 | 1 Go | Partition système EFI |
| sda3 | 272,4 Go | Volume physique LVM |
| pve-swap | 8 Go | Mémoire d'échange |
| pve-root | 78,1 Go | Système d'exploitation |
| pve-data | 166,9 Go | Stockage des machines virtuelles |
| sr0 | 1024 Mo | Lecteur DVD |

Le partitionnement permet de séparer le système d'exploitation de l'espace réservé aux machines virtuelles et aux conteneurs.

## 3. Commandes de vérification

### Vérifier la version de Proxmox

```bash
pveversion
```

### Vérifier le nom du serveur

```bash
hostname
```

### Vérifier les adresses IP

```bash
ip a
```

### Vérifier les disques

```bash
lsblk
```

### Vérifier l'espace disque disponible

```bash
df -h
```

### Vérifier les espaces de stockage Proxmox

```bash
pvesm status
```

### Vérifier la connectivité avec la passerelle

```bash
ping -c 4 192.168.100.1
```

## 4. Configuration finale du serveur

| Paramètre | Valeur |
|---|---|
| Nom du serveur | server25 |
| Nom de domaine | server25.labinfo.local |
| Adresse IP | 192.168.100.2/24 |
| Passerelle | 192.168.100.1 |
| DNS | 192.168.100.1 |
| Port d'administration | 8006 |
| Utilisateur administrateur | root |
| Disque principal | 273,4 Go |
| Stockage des VM | 166,9 Go |
| Interface Web | https://192.168.100.2:8006/ |

## 5. Structure du dépôt GitHub

```text
300151505/
├── README.md
└── images/
    ├── etape-01-menu-demarrage.jpg
    ├── etape-02-licence-eula.jpg
    ├── etape-03-mot-de-passe.jpg
    ├── etape-04-mot-de-passe-email.jpg
    ├── etape-05-reseau-defaut.jpg
    ├── etape-06-reseau-configure.jpg
    ├── etape-07-resume-installation.jpg
    ├── etape-08-installation-en-cours.jpg
    ├── etape-09-premier-demarrage.jpg
    └── etape-10-verification-lsblk.jpg
```

## 6. Conclusion

Ce laboratoire m'a permis de comprendre les différentes étapes nécessaires à l'installation et à la configuration d'un serveur Proxmox VE.

J'ai appris à installer un système de virtualisation, à configurer les paramètres réseau, à utiliser le compte administrateur et à vérifier les disques et les partitions à l'aide des commandes Linux.

Ce serveur constitue une base pour la création et la gestion des machines virtuelles et des conteneurs dans les prochains laboratoires.

---

**Réalisé par :** Arezqi Aiden  
**Numéro étudiant :** 300151505  
**Cours :** INF1085  
**Établissement :** Collège Boréal
