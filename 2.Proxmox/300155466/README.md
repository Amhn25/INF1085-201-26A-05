# Installation de Proxmox VE 9.2

**Numéro étudiant :** 300155466  
**Cours :** INF1085 – Administration Linux

## 1. Introduction

Dans ce laboratoire, nous avons installé Proxmox VE 9.2 sur un serveur HP ProLiant à partir d'une clé USB.

L'objectif est de préparer un serveur de virtualisation pour créer et gérer des machines virtuelles.

## 2. Informations du serveur

| Élément | Valeur |
|---|---|
| Système | Proxmox VE 9.2 |
| Nom du serveur | server25 |
| Adresse IP | 192.168.100.2/24 |
| Passerelle | 192.168.100.1 |
| DNS | 192.168.100.1 |
| Interface réseau | nic0 |
| Disque | /dev/sda |
| Système de fichiers | ext4 |
| Pays | Canada |
| Fuseau horaire | America/Toronto |

## 3. Étapes de l'installation

### Étape 1 : Démarrage de Proxmox

Nous avons démarré le serveur avec la clé USB et sélectionné Install Proxmox VE (Graphical).

![Menu de démarrage](images/01-menu.jpeg)

### Étape 2 : Acceptation de la licence

Nous avons accepté les conditions d'utilisation en cliquant sur I agree.

![Licence EULA](images/02-eula.jpeg)

### Étape 3 : Configuration du réseau

Nous avons configuré le nom du serveur, l'adresse IP, la passerelle et le serveur DNS.

![Configuration réseau](images/03-reseau-defaut.jpeg)

### Étape 4 : Vérification de la configuration

Avant de lancer l'installation, nous avons vérifié les paramètres du serveur et du disque.

![Résumé de la configuration](images/05-resume.jpeg)

### Étape 5 : Installation de Proxmox

Nous avons lancé l'installation. Le système a commencé à créer les partitions et à installer les fichiers nécessaires.

![Installation de Proxmox](images/06-installation.jpeg)

### Étape 6 : Connexion au serveur

Après le redémarrage, nous avons essayé de nous connecter avec le courriel étudiant, mais la connexion a échoué.

Nous avons ensuite utilisé le compte root avec le mot de passe défini pendant l'installation.

![Connexion au serveur](images/07-connexion.jpeg)

L'interface web est accessible depuis le réseau du serveur à l'adresse :

https://192.168.100.2:8006

## 4. Questions de réflexion

### À quoi sert nomodeset ?

Il permet d'éviter certains problèmes d'affichage pendant le démarrage de Linux.

### Pourquoi utiliser acpi=off ?

Cette option peut résoudre certains problèmes de compatibilité entre un ancien BIOS et Linux.

### Quelle est la différence entre ACPI et APIC ?

ACPI gère principalement l'énergie et la configuration matérielle, tandis que APIC gère les interruptions des processeurs.

### Pourquoi nolapic réduit-il le nombre de processeurs visibles ?

Cette option désactive le contrôleur local d'interruptions et peut limiter l'utilisation des processeurs.

### Quelle commande permet de vérifier les paramètres du noyau ?

    cat /proc/cmdline

## 5. Conclusion

Ce laboratoire nous a permis de comprendre les différentes étapes de l'installation de Proxmox VE 9.2, de configurer le réseau et de nous connecter au serveur avec le compte root.
