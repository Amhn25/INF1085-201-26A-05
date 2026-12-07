
# 🖥️ Déploiement et validation de Proxmox VE 9 sur un serveur HP ProLiant DL360 G6

| Informations | Détails |
|---|---|
| 👤 Étudiante | Malika Haddadi |
| 🆔 Matricule | 300156967 |
| 🎓 Programme | TSIQ – Techniques des systèmes informatiques |
| 📚 Cours | INF1085 – Administration Linux |
| 📌 Laboratoire | 2.Proxmox |

## 🎯 Objectifs du laboratoire

Cette activité pratique consiste à installer et à configurer l'environnement de virtualisation Proxmox VE 9 sur un serveur HP ProLiant DL360 G6.

Les principaux objectifs sont :

- Préparer les composants matériels du serveur.
- Adapter les paramètres de démarrage aux caractéristiques du matériel.
- Installer Proxmox VE 9.
- Vérifier la reconnaissance des processeurs et de la mémoire vive.
- Examiner les périphériques de stockage.
- Contrôler la configuration et la connectivité réseau.

---

## 🔧 Partie 1 — Préparation de l'environnement matériel

### Étape 1 : Mise en marche du serveur

Le serveur HP ProLiant DL360 G6 est démarré afin d'observer la phase d'initialisation et d'accéder aux différents paramètres de configuration.

<img src="./images/IMG_2855.jpg" width="250">

<img src="./images/IMG_2856.jpg" width="250">

*Initialisation du serveur HP ProLiant.*

### Étape 2 : Vérification des composants

Les informations présentées pendant le démarrage permettent de contrôler les caractéristiques matérielles du serveur avant de procéder à l'installation.

<img src="./images/IMG_2857.jpg" width="250">

*Contrôle de la configuration matérielle.*

### Étape 3 : Configuration des unités de stockage

L'utilitaire du contrôleur de stockage est utilisé pour préparer les disques et mettre à disposition un volume destiné à recevoir Proxmox VE 9.

<img src="./images/IMG_2860.jpg" width="250">

<img src="./images/IMG_2863.jpg" width="250">

*Préparation du volume de stockage.*

---

## 💿 Partie 2 — Déploiement de Proxmox VE 9

### Étape 4 : Utilisation du support d'installation

Le serveur est démarré à partir du support contenant l'image d'installation de Proxmox VE 9.

<img src="./images/IMG_2868.jpg" width="250">

*Démarrage depuis le support d'installation.*

### Étape 5 : Accès au programme d'installation

Dans le menu de démarrage, l'option permettant de lancer l'installation de Proxmox est sélectionnée.

<img src="./images/IMG_2875.jpg" width="250">

*Menu principal de l'installateur.*

### Étape 6 : Modification des options du noyau

Afin de contourner certains problèmes de compatibilité avec le matériel du serveur, les paramètres suivants sont utilisés :

```text
nomodeset acpi=off
```

- `nomodeset` empêche l'activation du mode graphique KMS par le noyau.
- `acpi=off` désactive la gestion ACPI afin de contourner certains problèmes liés au matériel ou au BIOS.

<img src="./images/IMG_2876.jpg" width="250">

*Adaptation des paramètres de démarrage.*

### Étape 7 : Sélection du support de stockage

Le volume destiné à accueillir le système Proxmox VE est sélectionné dans l'interface d'installation.

<img src="./images/IMG_2877.jpg" width="250">

*Choix du disque d'installation.*

### Étape 8 : Configuration de la localisation

Les paramètres régionaux sont définis en renseignant le pays, le fuseau horaire et la disposition du clavier.

<img src="./images/IMG_2878.jpg" width="250">

*Configuration des paramètres régionaux.*

### Étape 9 : Création des accès administratifs

Le compte administrateur `root` est configuré afin de permettre la gestion du serveur.

Le mot de passe associé à ce compte doit rester confidentiel.

<img src="./images/IMG_2879.jpg" width="250">

*Configuration du compte administrateur.*

### Étape 10 : Configuration de l'accès réseau

Les informations réseau nécessaires au fonctionnement et à l'administration du serveur sont renseignées dans l'installateur.

<img src="./images/IMG_2880.jpg" width="250">

*Configuration des paramètres réseau.*

### Étape 11 : Validation des informations

Avant de commencer l'installation, un écran récapitulatif permet de contrôler l'ensemble des paramètres sélectionnés.

<img src="./images/IMG_2881.jpg" width="250">

*Vérification des paramètres d'installation.*

### Étape 12 : Exécution de l'installation

Après confirmation des informations, l'installation de Proxmox VE 9 est lancée sur le volume de stockage sélectionné.

<img src="./images/IMG_2882.jpg" width="250">

*Progression de l'installation du système.*

---

## ⚠️ Partie 3 — Analyse d'un problème de stockage

### Étape 13 : Identification de l'erreur

Pendant l'installation, le message d'erreur suivant apparaît :

```text
unable to initialize physical volume /dev/sda3
```

Ce message indique que l'installateur rencontre une difficulté lors de l'initialisation de la partition `/dev/sda3` en tant que volume physique.

Une vérification de la configuration du stockage est nécessaire. Après correction du problème, le processus d'installation peut reprendre.

<img src="./images/IMG_2883.jpg" width="250">

*Message d'erreur rencontré pendant l'installation.*

---

## 🚀 Partie 4 — Démarrage de Proxmox VE

### Étape 14 : Vérification de l'accès au système

Une fois l'installation terminée, le serveur redémarre sous Proxmox VE.

L'apparition de l'invite de connexion confirme que le système a atteint la console.

<img src="./images/IMG_2884.jpg" width="250">

*Premier accès à la console Proxmox.*

---

## 🧪 Partie 5 — Contrôle des ressources système

### Étape 15 : Vérification des arguments du noyau

La commande suivante permet de consulter les paramètres utilisés par le noyau Linux lors du démarrage :

```bash
cat /proc/cmdline
```

Le résultat confirme la présence des options `nomodeset` et `acpi=off`.

<img src="./images/IMG_2886.jpg" width="250">

*Affichage des paramètres du noyau.*

### Étape 16 : Analyse des caractéristiques du processeur

La commande `lscpu` fournit des informations détaillées sur l'architecture et les caractéristiques des processeurs.

```bash
lscpu
```

Les résultats indiquent :

- Modèle : Intel Xeon E5540.
- Fréquence : 2,53 GHz.
- Nombre de CPU logiques recensés : 8.

<img src="./images/IMG_2889.jpg" width="250">

*Informations relatives aux processeurs.*

### Étape 17 : Vérification du nombre de CPU disponibles

La commande suivante permet de connaître le nombre d'unités de calcul disponibles pour le processus en cours :

```bash
nproc
```

Résultat obtenu :

```text
8
```

<img src="./images/IMG_2890.jpg" width="250">

*Nombre de CPU disponibles.*

### Étape 18 : Contrôle des CPU actifs

Pour identifier les processeurs logiques actuellement en ligne, la commande suivante est exécutée :

```bash
cat /sys/devices/system/cpu/online
```

Résultat :

```text
0-7
```

Cette sortie confirme que les huit CPU logiques sont actifs.

Les paramètres `noapic` et `nolapic` ne sont pas retenus dans ce laboratoire, car ils peuvent modifier le fonctionnement des interruptions matérielles.

<img src="./images/IMG_2894.jpg" width="250">

*Vérification des CPU en ligne.*

### Étape 19 : Analyse de la mémoire vive

La commande `lsmem` permet de consulter les blocs de mémoire détectés par le noyau Linux ainsi que leur état.

```bash
lsmem
```

Le relevé du laboratoire indique environ 66 Go de mémoire en ligne.

<img src="./images/IMG_2888.jpg" width="250">

*Informations concernant la mémoire vive.*

### Étape 20 : Inventaire des périphériques de stockage

La commande suivante affiche les disques, les partitions et les volumes logiques :

```bash
lsblk
```

Les principaux éléments identifiés sont :

| Périphérique | Description |
|---|---|
| Disque principal | Environ 273,4 Go |
| pve-root | Volume du système |
| pve-swap | Espace d'échange |
| pve-data | Volume destiné aux données |
| Disque NVMe | Environ 953,9 Go |

<img src="./images/IMG_2891.jpg" width="250">

*Organisation des disques et des volumes.*

### Étape 21 : Identification des périphériques PCI

La commande `lspci` permet d'obtenir la liste des périphériques connectés aux bus PCI du serveur.

```bash
lspci
```

Elle permet notamment de repérer :

- Les contrôleurs réseau.
- Le contrôleur RAID.
- Le contrôleur graphique VGA.
- Le contrôleur NVMe.

<img src="./images/IMG_2892.jpg" width="250">

*Inventaire des périphériques PCI.*

### Étape 22 : Consultation des modules du noyau

La commande suivante affiche les modules actuellement chargés dans le noyau Linux :

```bash
lsmod
```

Elle permet de repérer les modules associés aux interfaces réseau, au stockage HP et aux périphériques NVMe.

<img src="./images/IMG_2893.jpg" width="250">

*Liste des modules chargés.*

### Étape 23 : Analyse des interruptions matérielles

La commande suivante permet d'examiner les compteurs d'interruptions et leur répartition entre les différents CPU :

```bash
cat /proc/interrupts
```

Cette vérification permet de mieux comprendre la gestion des interruptions matérielles par le système Linux.

<img src="./images/IMG_2895.jpg" width="250">

*Observation des interruptions système.*

---

## 🌐 Partie 6 — Validation de la configuration réseau

### Étape 24 : Identification des interfaces réseau

La commande suivante affiche les interfaces réseau disponibles ainsi que leurs adresses :

```bash
ip a
```

Elle permet également d'identifier le pont réseau `vmbr0` utilisé par Proxmox.

<img src="./images/IMG_2896.jpg" width="250">

*Affichage des interfaces réseau.*

### Étape 25 : Compréhension du pont réseau

Le pont virtuel `vmbr0` assure la liaison entre les interfaces réseau virtuelles des machines virtuelles et le réseau physique de l'hôte, selon la configuration définie.

Il constitue un élément important de l'environnement de virtualisation Proxmox.

<img src="./images/IMG_2897.jpg" width="250">

*Identification du pont réseau vmbr0.*

### Étape 26 : Vérification de la communication réseau

Un test de connectivité est effectué vers l'adresse IP suivante :

```bash
ping 10.7.237.28
```

Les réponses obtenues confirment que cette adresse est accessible depuis le serveur Proxmox.

<img src="./images/IMG_2898.jpg" width="250">

*Résultat du test de connectivité.*

---

## 📝 Questions de réflexion

### 1. Quelle est l'utilité du paramètre nomodeset ?

Le paramètre `nomodeset` désactive le Kernel Mode Setting (KMS), qui permet au noyau Linux de gérer les modes d'affichage graphique.

Cette option peut faciliter le démarrage lorsque le pilote graphique provoque un écran noir ou un blocage du système.

### 2. Pour quelle raison utiliser acpi=off sur un ancien serveur ?

Certains équipements anciens peuvent présenter des incompatibilités entre les informations ACPI fournies par le BIOS et le noyau Linux.

L'option `acpi=off` désactive cette fonctionnalité afin de contourner certains problèmes de démarrage.

Cependant, cette désactivation peut limiter certaines fonctionnalités de gestion du matériel et de l'alimentation.

### 3. Quelle est la différence entre ACPI et APIC ?

| Technologie | Fonction |
|---|---|
| ACPI | Fournit des informations sur le matériel et participe à la gestion de l'alimentation. |
| APIC | Assure la gestion et la distribution des interruptions matérielles aux processeurs. |

Ces deux technologies contribuent au fonctionnement du matériel, mais remplissent des rôles différents.

### 4. Pourquoi nolapic peut-il limiter le nombre de CPU disponibles ?

Le contrôleur APIC local intervient dans la gestion des interruptions propres à chaque processeur.

Sa désactivation peut perturber l'initialisation ou l'utilisation de certains CPU logiques par le noyau Linux.

### 5. Comment consulter les arguments transmis au noyau ?

Il suffit d'exécuter la commande suivante dans le terminal :

```bash
cat /proc/cmdline
```

Cette commande affiche les paramètres réellement transmis au noyau lors du démarrage.

Dans le cadre de ce laboratoire, les options suivantes sont présentes :

```text
nomodeset acpi=off
```

---

## 📊 Synthèse des résultats

| Élément contrôlé | Résultat |
|---|---|
| Serveur | HP ProLiant DL360 G6 |
| Hyperviseur | Proxmox VE 9 |
| Processeur | Intel Xeon E5540 |
| Fréquence | 2,53 GHz |
| CPU logiques disponibles | 8 |
| CPU en ligne | 0-7 |
| Mémoire en ligne relevée | Environ 66 Go |
| Stockage principal | Environ 273,4 Go |
| Stockage NVMe | Environ 953,9 Go |
| Pont réseau | vmbr0 |
| Test de connectivité | Réussi |
| Incident de stockage | Résolu selon le relevé du laboratoire |
| État de l'installation | Démarrage et accès à la console confirmés |

---

## ✅ Conclusion

Cette activité pratique permet de découvrir les différentes étapes nécessaires au déploiement d'un hyperviseur Proxmox VE 9 sur un serveur physique.

L'adaptation des paramètres du noyau a permis de contourner certaines difficultés de compatibilité matérielle. Le problème rencontré pendant l'initialisation du stockage a également été résolu.

Les vérifications effectuées depuis la console Linux confirment la disponibilité des huit CPU logiques ainsi que la reconnaissance de la mémoire vive et des différents volumes de stockage.

Le contrôle des interfaces réseau et le test de connectivité démontrent que le serveur peut communiquer avec l'adresse IP testée.

L'environnement Proxmox est ainsi préparé pour la prochaine activité, consacrée à la création et à la gestion des machines virtuelles.

---

**Malika Haddadi — 300156967**

*Collège Boréal | INF1085 – Administration Linux*

