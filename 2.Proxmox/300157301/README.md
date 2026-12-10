# Laboratoire 2 – Installation de Proxmox VE 9

**Cours :** INF1085 – Administration Linux  
**Étudiant :** Abdenour Mehani 300157301  
**Établissement :** Collège Boréal

---

## 1. Introduction

Ce laboratoire porte sur l'installation et la configuration de Proxmox VE 9 sur un serveur HP ProLiant DL360 G6.

Proxmox VE est une plateforme de virtualisation basée sur Linux qui permet de créer et de gérer des machines virtuelles et des conteneurs. Elle offre une interface Web permettant d'administrer les ressources du serveur, les machines virtuelles, le stockage et le réseau.

L'objectif principal de ce laboratoire est de comprendre les étapes nécessaires à l'installation de Proxmox VE 9 sur un serveur physique plus ancien et de connaître les paramètres permettant de résoudre certains problèmes de compatibilité matérielle.

## 2. Objectifs du laboratoire

Les objectifs de ce laboratoire sont les suivants :

- Préparer une clé USB d'installation de Proxmox VE 9.
- Démarrer un serveur HP ProLiant DL360 G6 à partir de la clé USB.
- Comprendre les paramètres de démarrage du noyau Linux.
- Identifier les problèmes possibles de compatibilité avec les anciens composants matériels.
- Installer et configurer Proxmox VE 9.
- Comprendre la configuration réseau du serveur.
- Utiliser les commandes Linux pour vérifier les ressources matérielles.
- Comprendre les notions ACPI, APIC, LAPIC et SMP.

## 3. Présentation du matériel

Le serveur utilisé dans le cadre du laboratoire est un HP ProLiant DL360 G6.

La configuration matérielle prévue comprend :

| Composant | Configuration |
|---|---|
| Serveur | HP ProLiant DL360 G6 |
| Processeurs | 2 × Intel Xeon E5540 |
| Mémoire vive | 64 Go de RAM |
| Stockage | Disque destiné à l'installation de Proxmox |
| Support d'installation | Clé USB de 8 Go ou plus |
| Système | Proxmox VE 9 |

Le serveur utilise une architecture matérielle plus ancienne. Il est donc important de vérifier la compatibilité entre le matériel, le noyau Linux et la version de Proxmox VE.

## 4. Préparation de la clé USB

La première étape consiste à préparer une clé USB amorçable contenant l'image ISO de Proxmox VE 9.

Les étapes de préparation sont :

1. Télécharger l'image ISO officielle de Proxmox VE 9.
2. Brancher une clé USB d'au moins 8 Go à l'ordinateur.
3. Ouvrir Rufus ou balenaEtcher.
4. Sélectionner l'image ISO de Proxmox VE 9.
5. Sélectionner la clé USB comme périphérique de destination.
6. Lancer la création du support d'installation.
7. Attendre la fin de l'opération.

La clé USB permettra ensuite de démarrer le serveur et de lancer le programme d'installation.

## 5. Démarrage du serveur

Après avoir préparé la clé USB, il faut la connecter au serveur HP ProLiant DL360 G6.

Les étapes sont les suivantes :

1. Démarrer ou redémarrer le serveur.
2. Appuyer sur la touche F11 pour accéder au menu de démarrage.
3. Sélectionner la clé USB.
4. Attendre l'affichage du menu de démarrage de Proxmox VE 9.
5. Sélectionner l'option d'installation.

Dans le cadre de ce laboratoire, des paramètres de démarrage particuliers peuvent être nécessaires pour contourner certains problèmes de compatibilité avec le matériel ancien.

## 6. Paramètres de démarrage du noyau Linux

Sur l'écran de démarrage de l'installation, il est possible de modifier les paramètres du noyau Linux.

La procédure demandée dans le laboratoire est :

1. Sélectionner l'entrée d'installation Proxmox VE.
2. Appuyer sur la touche `e` pour modifier les paramètres de démarrage.
3. Repérer la ligne qui commence par `linux`.
4. Ajouter les paramètres suivants à cette ligne :

```bash
nomodeset acpi=off
```

5. Démarrer avec les paramètres modifiés en utilisant `Ctrl + X` ou `F10`, selon l'écran affiché.

### 6.1 Paramètre nomodeset

Le paramètre `nomodeset` empêche le noyau Linux d'utiliser le réglage avancé du mode graphique au démarrage.

Il peut être utile lorsque le matériel graphique ancien rencontre des problèmes avec les pilotes ou le système d'affichage.

### 6.2 Paramètre acpi=off

Le paramètre `acpi=off` désactive la gestion ACPI par le noyau Linux.

ACPI permet normalement au système d'exploitation de gérer certaines fonctions matérielles, comme l'alimentation, les interruptions et la gestion des périphériques.

Sur certains anciens serveurs, sa désactivation peut permettre de contourner un problème de compatibilité. Cependant, elle peut aussi limiter certaines fonctionnalités matérielles. Elle doit donc être utilisée seulement si elle est nécessaire au démarrage.

## 7. Installation de Proxmox VE 9

Une fois le démarrage effectué, le programme d'installation de Proxmox VE 9 s'affiche.

Les principales étapes de l'installation sont :

1. Accepter les conditions d'utilisation.
2. Sélectionner le disque destiné à recevoir Proxmox VE.
3. Choisir le système de fichiers demandé.
4. Configurer le pays, le fuseau horaire et le clavier.
5. Définir le mot de passe du compte administrateur `root`.
6. Ajouter une adresse courriel valide.
7. Configurer les paramètres réseau.
8. Vérifier le résumé de l'installation.
9. Lancer l'installation et attendre sa fin.
10. Redémarrer le serveur et retirer la clé USB.

**Important :** le disque sélectionné pour l'installation peut être formaté. Il faut donc vérifier qu'il ne contient aucune donnée à conserver.

## 8. Configuration réseau

La configuration réseau doit respecter les informations fournies dans les consignes du laboratoire.

| Paramètre | Valeur |
|---|---|
| Réseau | 10.7.236.0/23 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |
| Port de l'interface Web | 8006 |

L'adresse IP du serveur doit être choisie parmi celles attribuées dans les consignes du laboratoire.

L'interface Web de Proxmox est accessible à partir d'un navigateur avec une adresse de ce type :

```text
https://ADRESSE_IP_DU_SERVEUR:8006
```

Le port 8006 est utilisé par l'interface d'administration Web de Proxmox VE.

## 9. Vérification du matériel sous Linux

Après l'installation, plusieurs commandes Linux permettent de vérifier que le système reconnaît correctement les composants du serveur.

### 9.1 Vérification des processeurs

```bash
lscpu
```

Cette commande affiche les informations concernant les processeurs, notamment le nombre de sockets, de cœurs et de processeurs logiques.

```bash
nproc
```

Cette commande affiche le nombre de processeurs disponibles pour le système.

### 9.2 Vérification de la mémoire vive

```bash
lsmem
```

Cette commande affiche les informations concernant la mémoire physique reconnue par Linux.

### 9.3 Vérification des disques

```bash
lsblk
```

Cette commande permet de visualiser les disques, les partitions et les périphériques de stockage.

### 9.4 Vérification des composants PCI

```bash
lspci
```

Cette commande permet d'identifier les composants matériels connectés au bus PCI, comme les contrôleurs réseau et les contrôleurs de stockage.

### 9.5 Vérification des modules du noyau

```bash
lsmod
```

Cette commande affiche les modules actuellement chargés par le noyau Linux.

### 9.6 Vérification des processeurs actifs

```bash
cat /sys/devices/system/cpu/online
```

Cette commande indique les processeurs logiques actifs.

### 9.7 Vérification des interruptions

```bash
cat /proc/interrupts
```

Cette commande affiche les interruptions matérielles utilisées par le système.

### 9.8 Vérification de la configuration réseau

```bash
ip a
```

Cette commande affiche les interfaces réseau et leurs adresses IP.

## 10. Comprendre ACPI, APIC, LAPIC et SMP

Ces notions sont importantes pour comprendre le fonctionnement du matériel et les problèmes de compatibilité possibles avec les anciens serveurs.

**ACPI :** Advanced Configuration and Power Interface. Cette technologie permet au système d'exploitation de gérer l'alimentation et certaines fonctions matérielles.

**APIC :** Advanced Programmable Interrupt Controller. Il permet de gérer et de distribuer les interruptions matérielles.

**LAPIC :** Local Advanced Programmable Interrupt Controller. Il s'agit du contrôleur d'interruptions local associé à chaque processeur.

**SMP :** Symmetric Multiprocessing. Cette architecture permet à plusieurs processeurs ou cœurs de travailler simultanément.

Il faut faire attention aux paramètres `noapic` et `nolapic`. Ils peuvent modifier la gestion des interruptions et avoir des conséquences sur le fonctionnement multiprocesseur. Il ne faut pas les ajouter sans raison précise.

## 11. Dépannage et compatibilité matérielle

L'installation d'un système récent sur un serveur ancien peut présenter certains problèmes.

Les difficultés possibles comprennent :

- Un écran noir pendant le démarrage.
- Un problème de reconnaissance de certains composants.
- Une incompatibilité avec la gestion de l'alimentation.
- Un problème lié aux interruptions matérielles.
- Une mauvaise détection des processeurs.

Pour diagnostiquer ces problèmes, il est important de modifier les paramètres de démarrage progressivement et de vérifier les résultats.

Le paramètre `nomodeset` peut aider en cas de problème graphique. Le paramètre `acpi=off` peut être essayé lorsqu'un problème ACPI empêche le démarrage, mais il peut réduire les fonctionnalités disponibles.

Les paramètres `noapic` et `nolapic` doivent être utilisés avec prudence, particulièrement sur un serveur multiprocesseur.

## 12. Vérification du fonctionnement de Proxmox

Après le redémarrage, il faut vérifier que le serveur démarre correctement et que l'interface Web est accessible.

Les vérifications à effectuer sont :

- Confirmer que le serveur démarre sans erreur bloquante.
- Vérifier que les processeurs sont détectés.
- Vérifier la mémoire disponible.
- Vérifier les disques.
- Vérifier l'adresse IP du serveur.
- Tester la connexion réseau.
- Accéder à l'interface Web sur le port 8006.
- Se connecter avec le compte administrateur `root`.

Ces vérifications permettent de confirmer que le système est prêt à être utilisé pour la virtualisation.

## 13. Réflexion sur le laboratoire

### 1. Pourquoi utiliser nomodeset ?

Le paramètre `nomodeset` permet d'éviter certains problèmes liés au mode graphique avancé et aux pilotes graphiques. Il peut être utile lorsque le matériel graphique est ancien ou mal reconnu pendant le démarrage.

### 2. Pourquoi utiliser acpi=off ?

Ce paramètre désactive ACPI. Il peut être utilisé pour contourner certains problèmes de compatibilité avec la gestion de l'alimentation ou du matériel. Toutefois, il peut aussi désactiver certaines fonctionnalités importantes du serveur.

### 3. Pourquoi faut-il éviter noapic et nolapic sans raison ?

Ces paramètres peuvent modifier la gestion des interruptions matérielles. Sur un serveur équipé de plusieurs processeurs, une mauvaise configuration peut empêcher l'utilisation correcte des ressources multiprocesseurs.

### 4. Pourquoi vérifier les processeurs et la mémoire après l'installation ?

Il faut vérifier que Linux reconnaît correctement les ressources physiques du serveur. Cela permet de s'assurer que Proxmox pourra utiliser les processeurs et la mémoire disponibles pour les machines virtuelles.

### 5. Pourquoi utiliser Proxmox VE ?

Proxmox VE permet de centraliser la gestion des machines virtuelles et des conteneurs. Il facilite l'administration des ressources matérielles, du stockage et du réseau à partir d'une interface Web.

## 14. Conclusion

Ce laboratoire permet de comprendre les principales étapes de préparation, de démarrage et d'installation de Proxmox VE 9 sur un serveur HP ProLiant DL360 G6.

Il met également en évidence l'importance des paramètres de démarrage Linux lorsqu'on travaille avec du matériel ancien. Les commandes de diagnostic permettent de vérifier les ressources matérielles et de mieux comprendre le fonctionnement du système.

La maîtrise de ces notions est utile en administration Linux, particulièrement dans un environnement de virtualisation où la stabilité et la bonne reconnaissance du matériel sont essentielles.

## 15. Images du laboratoire

Les images ci-dessous sont regroupées dans le dossier `images` et servent à illustrer le travail réalisé ou les éléments étudiés pendant le laboratoire.

![Image 1](images/img1.png)

![Image 2](images/img2.png)

![Image 3](images/img3.png)

![Image 4](images/img4.png)

![Image 5](images/img5.png)

![Image 6](images/img6.png)

![Image 7](images/img7.png)

![Image 8](images/img8.png)

![Image 9](images/img9.png)

![Image 10](images/img10.png)
