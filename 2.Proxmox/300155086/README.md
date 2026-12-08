
# 🖥️ INF1085 — Proxmox VE 9

**Tarek Akli** · 🆔 300155086 · :octocat: [@ynsakliii](https://github.com/ynsakliii)

Collège Boréal — Toronto · Automne 2026

---

![Proxmox](https://img.shields.io/badge/Proxmox-VE%209-E57000?style=for-the-badge&logo=proxmox&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![HP](https://img.shields.io/badge/HP-ProLiant-0096D6?style=for-the-badge)
![Bash](https://img.shields.io/badge/Bash-121011?style=for-the-badge&logo=gnubash&logoColor=white)

## 📑 Table des matières

- [🎯 Objectif du laboratoire](#objectif)
- [🖥️ Matériel utilisé](#materiel)
- [🔧 Préparation du serveur](#preparation)
- [💿 Préparation de la clé USB](#usb)
- [⚙️ Paramètres de démarrage](#demarrage)
- [🚀 Installation de Proxmox](#installation)
- [⚠️ Diagnostic et résolution des problèmes](#diagnostic)
- [💾 Configuration RAID](#raid)
- [🌐 Configuration réseau](#reseau)
- [🔍 Vérification du système](#verification)
- [📚 Concepts importants](#concepts)
- [✅ Résultat attendu](#resultat)
- [💡 Ce que j'ai appris](#apprentissage)

---

<a id="objectif"></a>

## 🎯 Objectif du laboratoire

L'objectif de ce laboratoire est d'installer **Proxmox VE 9** sur un serveur physique HP ProLiant afin de préparer un environnement de virtualisation.

Ce laboratoire permet également de comprendre les problèmes de compatibilité entre les anciens serveurs et les noyaux Linux modernes, de configurer le stockage RAID et de vérifier le fonctionnement du matériel et du réseau.

---

<a id="materiel"></a>

## 🖥️ Matériel utilisé

| Composant | Description |
|---|---|
| Serveur | HP ProLiant DL360 G7 |
| Format | Rack 1U |
| Processeurs | Intel Xeon |
| Mémoire | DDR3 ECC |
| Contrôleur RAID | HP Smart Array P410i |
| Stockage | Disque logique RAID |
| Hyperviseur | Proxmox VE 9 |
| Logiciel USB | Rufus |
| Architecture | x86-64 |

---

<a id="preparation"></a>

## 🔧 Partie 1 — Préparation du serveur

### 🔌 Étape 1 — Démarrage du serveur

Au démarrage, le serveur effectue une calibration de l'alimentation et du système de refroidissement.

<p align="center">
  <img src="images/p1.jpg" width="750">
</p>

### 🔍 Étape 2 — Vérification du POST

Le POST (*Power-On Self-Test*) permet de vérifier les composants matériels avant le démarrage du système d'exploitation.

Il permet notamment de vérifier :

- Les processeurs.
- La mémoire vive.
- Les périphériques matériels.
- Les éventuelles erreurs du BIOS.

<p align="center">
  <img src="images/p2.jpg" width="750">
</p>

### 🧠 Étape 3 — Vérification de la mémoire

Le serveur vérifie les barrettes de mémoire installées dans les emplacements DIMM.

La mémoire DDR3 ECC permet de détecter et de corriger certaines erreurs de mémoire.

<p align="center">
  <img src="images/p3.jpg" width="750">
</p>

---

<a id="usb"></a>

## 💿 Partie 2 — Préparation de la clé USB

Pour installer Proxmox VE 9, il faut créer une clé USB bootable.

1. Télécharger l'image ISO de Proxmox VE 9.
2. Brancher une clé USB.
3. Ouvrir Rufus sous Windows.
4. Sélectionner l'image ISO.
5. Créer la clé USB bootable.
6. Brancher la clé USB sur le serveur.
7. Appuyer sur `F11` au démarrage.
8. Sélectionner le périphérique USB.

<p align="center">
  <img src="images/p4.jpg" width="750">
</p>

---

<a id="demarrage"></a>

## ⚙️ Partie 3 — Paramètres de démarrage

Les anciens serveurs HP peuvent rencontrer des problèmes de compatibilité avec les noyaux Linux récents.

Dans le menu GRUB, appuyer sur la touche `e` pour modifier temporairement les paramètres du noyau.

Ajouter les paramètres suivants à la ligne `linux` :

```text
nomodeset acpi=off
```

| Paramètre | Fonction |
|---|---|
| `nomodeset` | Désactive le changement du mode graphique par le noyau |
| `acpi=off` | Désactive la gestion ACPI |
| `Ctrl + X` | Démarre avec les paramètres modifiés |
| `F10` | Permet également de lancer le démarrage |

<p align="center">
  <img src="images/p5.jpg" width="750">
</p>

> [!NOTE]
> Le paramètre `acpi=off` doit être utilisé uniquement si nécessaire, car il peut limiter certaines fonctionnalités matérielles.

---

<a id="installation"></a>

## 🚀 Partie 4 — Installation de Proxmox VE 9

### Étapes d'installation

1. Sélectionner **Install Proxmox VE**.
2. Accepter les conditions d'utilisation.
3. Sélectionner le disque de destination.
4. Configurer le pays et le fuseau horaire.
5. Sélectionner la disposition du clavier.
6. Configurer le compte administrateur `root`.
7. Configurer les paramètres réseau.
8. Vérifier le résumé.
9. Lancer l'installation.

<p align="center">
  <img src="images/p6.jpg" width="750">
</p>

---

<a id="diagnostic"></a>

## ⚠️ Partie 5 — Diagnostic et résolution des problèmes

### ❌ Erreur d'installation

Une ancienne configuration du stockage peut provoquer une erreur pendant l'initialisation des volumes physiques LVM.

Exemple d'erreur étudiée durant le laboratoire :

```text
Installation failed!
unable to initialize physical volume /dev/sda3
```

<p align="center">
  <img src="images/p7.jpg" width="750">
</p>

Une cause possible est la présence d'anciennes données ou d'une configuration de stockage incompatible sur le disque logique.

---

<a id="raid"></a>

## 💾 Partie 6 — Configuration RAID

### 🗑️ Suppression de l'ancien volume RAID

Pour résoudre certains problèmes de stockage, il est possible de recréer le disque logique depuis le contrôleur HP Smart Array P410i.

1. Redémarrer le serveur.
2. Appuyer sur `F8`.
3. Accéder à l'utilitaire ORCA.
4. Sélectionner **Delete Logical Drive**.
5. Sélectionner le volume à supprimer.
6. Confirmer la suppression.

<p align="center">
  <img src="images/p8.jpg" width="750">
</p>

> [!WARNING]
> La suppression d'un disque logique RAID entraîne la perte des données présentes sur ce volume.

### ➕ Création d'un nouveau volume RAID

1. Sélectionner **Create Logical Drive**.
2. Sélectionner les disques physiques.
3. Choisir le niveau RAID.
4. Valider la configuration.
5. Appuyer sur `F8` pour sauvegarder.

<p align="center">
  <img src="images/p9.jpg" width="750">
</p>

### ✅ Confirmation de la configuration

Le message **Configuration saved** indique que la configuration du disque logique a été enregistrée.

<p align="center">
  <img src="images/p10.jpg" width="750">
</p>

### 📊 Comparaison des niveaux RAID

| Niveau | Disques min. | Principe | Avantage |
|---|---|---|---|
| RAID 0 | 2 | Répartition | Performance |
| RAID 1 | 2 | Miroir | Redondance |
| RAID 5 | 3 | Répartition et parité | Tolérance à une panne |
| RAID 10 | 4 | Miroir et répartition | Performance et redondance |

### 🚀 Finalisation de l'installation

Après la configuration du stockage, relancer l'installation de Proxmox.

Une fois l'installation terminée, retirer la clé USB et redémarrer le serveur.

<p align="center">
  <img src="images/p11.jpg" width="750">
</p>

---

<a id="reseau"></a>

## 🌐 Partie 7 — Configuration réseau

Proxmox utilise un pont réseau virtuel nommé `vmbr0`, permettant de connecter les machines virtuelles au réseau physique.

### 🔎 Vérification de l'adresse IP

```bash
ip addr
```

Cette commande permet d'afficher les interfaces réseau ainsi que leurs adresses IP.

<p align="center">
  <img src="images/p12.jpg" width="750">
</p>

### ⚙️ Paramètres réseau du laboratoire

| Paramètre | Valeur |
|---|---|
| Réseau | `10.7.236.0/23` |
| Masque | `255.255.254.0` |
| Passerelle | `10.7.237.1` |
| DNS | `8.8.8.8` |
| Pont réseau | `vmbr0` |
| Port HTTPS | `8006` |

<p align="center">
  <img src="images/p13.jpg" width="750">
</p>

### 🔧 Configuration de l'interface réseau

Pour ajouter temporairement une adresse IP à l'interface :

```bash
ip addr add ADRESSE_IP/23 dev vmbr0
```

Pour vérifier la configuration :

```bash
ip addr show vmbr0
```

La configuration permanente se trouve dans :

```text
/etc/network/interfaces
```

<p align="center">
  <img src="images/p14.jpg" width="750">
</p>

> [!NOTE]
> La commande `ip addr add` ajoute une adresse temporaire qui sera perdue au redémarrage.

### 📶 Test de connectivité

Pour vérifier la communication avec la passerelle :

```bash
ping -c 4 10.7.237.1
```

Pour vérifier la connectivité avec Internet :

```bash
ping -c 4 8.8.8.8
```

<p align="center">
  <img src="images/p15.jpg" width="750">
</p>

### 🖥️ Interface Web Proxmox

L'administration de Proxmox se fait depuis un navigateur Web à l'adresse :

```text
https://ADRESSE_IP_DU_SERVEUR:8006
```

Le compte `root` permet d'accéder à l'interface d'administration.

---

<a id="verification"></a>

## 🔍 Partie 8 — Vérification du système

Après l'installation, plusieurs commandes Linux permettent de vérifier le fonctionnement du serveur.

### Vérification des processeurs

```bash
lscpu
nproc
```

### Vérification de la mémoire

```bash
lsmem
free -h
```

### Vérification du stockage

```bash
lsblk
```

### Vérification des périphériques PCI

```bash
lspci
```

### Vérification des modules du noyau

```bash
lsmod
```

### Vérification des paramètres de démarrage

```bash
cat /proc/cmdline
```

### Vérification des processeurs actifs

```bash
cat /sys/devices/system/cpu/online
```

### Vérification de la version de Proxmox

```bash
pveversion
```

<p align="center">
  <img src="images/p16.jpg" width="750">
</p>

### 📋 Résumé des commandes

| Commande | Fonction |
|---|---|
| `lscpu` | Afficher les informations des processeurs |
| `nproc` | Afficher le nombre de CPU disponibles |
| `lsmem` | Afficher les informations de la mémoire |
| `free -h` | Afficher l'utilisation de la RAM |
| `lsblk` | Afficher les périphériques de stockage |
| `lspci` | Afficher les périphériques PCI |
| `lsmod` | Afficher les modules du noyau |
| `ip addr` | Afficher les interfaces réseau |
| `ping` | Tester la connectivité réseau |
| `pveversion` | Afficher la version de Proxmox |
| `cat /proc/cmdline` | Afficher les paramètres du noyau |

---

## 🛠️ Dépannage

| Problème | Cause possible | Solution |
|---|---|---|
| Écran noir | Incompatibilité graphique | Tester `nomodeset` |
| Blocage au démarrage | Incompatibilité ACPI | Tester `acpi=off` |
| Un seul CPU détecté | Paramètres APIC | Vérifier `nolapic` et `noapic` |
| Erreur LVM | Problème de stockage | Vérifier la configuration RAID |
| Interface Web inaccessible | Configuration réseau incorrecte | Vérifier l'adresse IP |
| Passerelle inaccessible | Problème de connectivité | Vérifier les branchements et le réseau |

> [!IMPORTANT]
> Les paramètres `nolapic`, `noapic`, `nomodeset` et `acpi=off` sont des paramètres du noyau Linux et non des commandes du terminal.

---

<a id="concepts"></a>

## 📚 Concepts importants

| Concept | Signification | Fonction |
|---|---|---|
| ACPI | Advanced Configuration and Power Interface | Gestion de l'énergie et du matériel |
| APIC | Advanced Programmable Interrupt Controller | Gestion des interruptions |
| LAPIC | Local APIC | Gestion locale des interruptions |
| SMP | Symmetric Multiprocessing | Utilisation de plusieurs processeurs |
| KVM | Kernel-based Virtual Machine | Virtualisation matérielle |
| QEMU | Quick Emulator | Exécution de machines virtuelles |
| LVM | Logical Volume Manager | Gestion des volumes logiques |
| GRUB | GRand Unified Bootloader | Chargement du système |
| RAID | Redundant Array of Independent Disks | Gestion de plusieurs disques physiques |
| POST | Power-On Self-Test | Vérification du matériel au démarrage |

---

## 📝 Questions de réflexion

### 1. À quoi sert le paramètre `nomodeset` ?

Il permet d'éviter certains problèmes graphiques pendant le démarrage du noyau Linux.

### 2. Pourquoi utiliser `acpi=off` ?

Pour contourner certains problèmes de compatibilité entre un ancien BIOS et un noyau Linux récent.

### 3. Quelle est la différence entre ACPI et APIC ?

ACPI gère notamment l'énergie et la configuration matérielle, tandis qu'APIC gère les interruptions des processeurs.

### 4. Pourquoi `nolapic` peut-il réduire le nombre de CPU disponibles ?

Parce qu'il désactive le contrôleur local d'interruptions, ce qui peut empêcher l'utilisation de plusieurs processeurs.

### 5. Quelle commande affiche les paramètres du noyau ?

```bash
cat /proc/cmdline
```

---

<a id="resultat"></a>

## ✅ Résultat attendu

- [ ] Installation de Proxmox VE 9.
- [ ] Configuration du stockage RAID.
- [ ] Détection des processeurs.
- [ ] Détection de la mémoire vive.
- [ ] Configuration du réseau.
- [ ] Test de connectivité.
- [ ] Accès à l'interface Web.
- [ ] Serveur prêt pour la virtualisation.

---

<a id="apprentissage"></a>

## 💡 Ce que j'ai appris

Grâce à ce laboratoire, j'ai appris à :

- Installer Proxmox VE sur un serveur physique.
- Préparer une clé USB bootable avec Rufus.
- Modifier les paramètres de démarrage GRUB.
- Comprendre les concepts ACPI, APIC et SMP.
- Diagnostiquer les problèmes de compatibilité matérielle.
- Configurer un contrôleur RAID matériel.
- Comprendre le fonctionnement de LVM.
- Configurer les interfaces réseau.
- Tester la connectivité avec la commande `ping`.
- Vérifier les composants matériels avec Linux.
- Comprendre les bases de la virtualisation QEMU/KVM.
- Administrer un serveur Proxmox.

---

## 🔗 Références

- [Documentation officielle de Proxmox](https://pve.proxmox.com/pve-docs/)
- [Site officiel de Proxmox](https://www.proxmox.com/)
- [Rufus](https://rufus.ie/)
- [INF1085 — Laboratoire Proxmox](https://github.com/CollegeBoreal/INF1085-201-26A-05/tree/main/2.Proxmox)

---

<p align="center">
  <strong>Tarek Akli — 300155086</strong><br>
  Techniques des systèmes informatiques<br>
  Collège Boréal — Toronto<br>
  INF1085 — Administration Linux · Automne 2026
</p>
