# Installation de Proxmox VE — Serveur server25

**Étudiant :** Arezqi Aiden

**Numéro étudiant :** 300151505

**Date :** 24 septembre 2026

**Lieu :** Laboratoire du Collège Boréal

**Cours :** INF1085

**Logiciel :** Proxmox VE 9.2

---

## 1. Contexte

Proxmox VE est une plateforme de virtualisation open source
qui permet de gérer plusieurs machines virtuelles (KVM)
et conteneurs (LXC) sur un même serveur physique.

L'objectif de ce laboratoire est d'installer Proxmox VE
à partir d'une clé USB et de configurer le serveur.

## 2. Déroulement de l'installation

### Étape 1 — Menu de démarrage

![Menu de démarrage](images/etape-01-menu-demarrage.jpg)

Le serveur démarre à partir de la clé USB contenant
l'image ISO de Proxmox VE.

Je sélectionne **Install Proxmox VE (Graphical)**
pour commencer l'installation.

### Étape 2 — Licence d'utilisation

![Licence EULA](images/etape-02-licence-eula.jpg)

J'accepte les conditions d'utilisation de Proxmox VE
en cliquant sur **I agree**.

### Étape 3 — Configuration du mot de passe

![Mot de passe](images/etape-03-mot-de-passe.jpg)

Je configure le mot de passe du compte administrateur
`root`, qui permettra de gérer le serveur.

### Étape 4 — Configuration du courriel

![Configuration du courriel](images/etape-04-mot-de-passe-email.jpg)

Je renseigne une adresse courriel pour recevoir
les notifications et les alertes du serveur.

### Étape 5 — Configuration réseau par défaut

![Réseau par défaut](images/etape-05-reseau-defaut.jpg)

L'installateur affiche les paramètres réseau proposés
par défaut avant leur modification.

### Étape 6 — Configuration réseau finale

![Réseau configuré](images/etape-06-reseau-configure.jpg)

Je configure les paramètres réseau du serveur
afin de permettre son administration à distance.

| Paramètre | Valeur |
|---|---|
| Interface réseau | nic0 |
| Nom d'hôte | server25.labinfo.local |
| Adresse IP | 192.168.100.2/24 |
| Passerelle | 192.168.100.1 |
| DNS | 192.168.100.1 |

### Étape 7 — Résumé de l'installation

![Résumé](images/etape-07-resume-installation.jpg)

Avant de lancer l'installation, je vérifie
les différents paramètres sélectionnés.

- **Disque :** /dev/sda
- **Système de fichiers :** ext4
- **Pays :** Canada
- **Fuseau horaire :** America/Toronto
- **Clavier :** en-us
- **Nom du serveur :** server25

Je clique ensuite sur **Install**.

### Étape 8 — Installation en cours

![Installation en cours](images/etape-08-installation-en-cours.jpg)

L'installateur crée les partitions du disque
et installe les fichiers nécessaires au fonctionnement
de Proxmox VE.

Le serveur redémarre automatiquement après l'installation.

### Étape 9 — Premier démarrage

![Premier démarrage](images/etape-09-premier-demarrage.jpg)

Après le redémarrage, Proxmox affiche l'adresse
de son interface d'administration Web :

https://192.168.100.2:8006/

La connexion à la console se fait avec le compte `root`
et le mot de passe configuré pendant l'installation.

```bash
root@server25:~#
```

### Étape 10 — Vérification des disques

![Vérification des disques](images/etape-10-verification-lsblk.jpg)

J'utilise la commande suivante pour afficher
les disques et leurs partitions :

```bash
lsblk
```

| Périphérique | Taille | Description |
|---|---|---|
| sda | 273,4 Go | Disque principal |
| sda1 | 1007 Ko | Partition BIOS |
| sda2 | 1 Go | Partition EFI |
| sda3 | 272,4 Go | Volume LVM |
| pve-swap | 8 Go | Mémoire d'échange |
| pve-root | 78,1 Go | Système d'exploitation |
| pve-data | 166,9 Go | Stockage des VM |
| sr0 | 1024 Mo | Lecteur DVD |

## 3. Configuration finale

| Paramètre | Valeur |
|---|---|
| Nom du serveur | server25 |
| Adresse IP | 192.168.100.2/24 |
| Passerelle | 192.168.100.1 |
| DNS | 192.168.100.1 |
| Utilisateur | root |
| Interface Web | https://192.168.100.2:8006/ |
| Disque | 273,4 Go |

## 4. Structure du dépôt

```text
300151505/
├── README.md
└── images/
```

## 5. Conclusion

Ce laboratoire m'a permis de comprendre les différentes
étapes d'installation et de configuration de Proxmox VE,
notamment la configuration réseau, la gestion du stockage
et la connexion au serveur.

---

**Réalisé par :** Arezqi Aiden

**Numéro étudiant :** 300151505
