# Installation de Proxmox VE 9.2

**Numéro étudiant :** 300155466  
**Cours :** INF1085 – Administration Linux

## 1. Introduction

Dans ce laboratoire, nous avons installé Proxmox VE 9.2 sur un serveur HP ProLiant à partir d'une clé USB.

L'objectif est de préparer un serveur de virtualisation et de configurer les paramètres nécessaires à son fonctionnement.

## 2. Informations du serveur

| Élément | Valeur |
|---|---|
| Système | Proxmox VE 9.2 |
| Nom du serveur | server25 |
| Adresse IP | 192.168.100.2/24 |
| Passerelle | 192.168.100.1 |
| DNS | 192.168.100.1 |
| Interface réseau | nic0 |
| Disque système | /dev/sda |
| Système de fichiers | ext4 |
| Fuseau horaire | America/Toronto |

## 3. Étapes de l'installation

### Étape 1 : Démarrage du serveur

Nous avons démarré le serveur avec une clé USB contenant Proxmox VE 9.2 et sélectionné l'installation graphique.

![Menu de démarrage](images/01-menu.webp)

### Étape 2 : Acceptation de la licence

Nous avons accepté les conditions d'utilisation en cliquant sur I agree.

![Licence](images/02-eula.webp)

### Étape 3 : Configuration du réseau

Nous avons configuré l'adresse IP, la passerelle, le DNS et le nom du serveur.

![Configuration réseau](images/03-reseau-defaut.webp)

### Étape 4 : Vérification des paramètres

Avant de lancer l'installation, nous avons vérifié les informations du serveur et le disque sélectionné.

![Résumé](images/05-resume.webp)

### Étape 5 : Installation de Proxmox

Nous avons lancé l'installation du système. Proxmox commence par créer les partitions et installer les fichiers nécessaires.

![Installation](images/06-installation.webp)

### Étape 6 : Connexion au serveur

Après le redémarrage du serveur, nous avons utilisé le compte root pour accéder au terminal.

L'interface web est accessible à l'adresse suivante :

https://192.168.100.2:8006

![Connexion](images/07-connexion.webp)

## 4. Problème rencontré

La première tentative de connexion avec le courriel étudiant a échoué.

Nous avons ensuite utilisé le compte root avec le mot de passe défini pendant l'installation. La connexion a fonctionné.

## 5. Questions de réflexion

### 1. À quoi sert nomodeset ?

Il permet d'éviter certains problèmes graphiques pendant le démarrage du système.

### 2. Pourquoi un ancien BIOS peut-il nécessiter acpi=off ?

Certains anciens BIOS ne sont pas compatibles avec les noyaux Linux récents. Cette option permet de désactiver ACPI.

### 3. Quelle est la différence entre ACPI et APIC ?

ACPI permet de gérer l'énergie et les informations matérielles.

APIC permet de gérer les interruptions des processeurs.

### 4. Pourquoi nolapic réduit-il le nombre de processeurs visibles ?

La désactivation du contrôleur local d'interruptions peut empêcher le système d'utiliser plusieurs processeurs logiques.

### 5. Quelle commande permet de vérifier les paramètres du noyau ?

    cat /proc/cmdline

## 6. Conclusion

Ce laboratoire nous a permis de comprendre les différentes étapes de l'installation de Proxmox VE 9.2.

Nous avons appris à configurer le réseau, à installer le système sur un serveur physique et à nous connecter avec le compte root.
