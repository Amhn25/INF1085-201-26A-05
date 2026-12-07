
# 🖥️ Exploration et diagnostic matériel du HP ProLiant DL360 G6

| Informations | Détails |
|---|---|
| 👤 Étudiante | Malika Haddadi |
| 🆔 Matricule | 300156967 |
| 🎓 Programme | TSIQ – Techniques des systèmes informatiques |
| 📚 Cours | Administration Linux |

## 🎯 Présentation du laboratoire

Cette activité pratique vise à découvrir l'architecture interne d'un serveur HP ProLiant DL360 G6 en identifiant ses différents composants matériels.

Le laboratoire comprend des opérations de démontage, de réassemblage et de vérification du fonctionnement des processeurs et de la mémoire vive.

Une configuration RAID 5 est également réalisée afin de regrouper trois disques SAS dans un volume logique.

## 📋 Caractéristiques du matériel

| Équipement | Description |
|---|---|
| Serveur | HP ProLiant DL360 G6 |
| Stockage | 3 disques SAS de 146 Go |
| Alimentations | 2 blocs d'alimentation HP |
| Mémoire RAM | 2 barrettes de 16 Go et 8 barrettes de 4 Go |
| Processeurs | 2 Intel Xeon E5540 à 2,53 GHz |
| Contrôleur de stockage | Contrôleur RAID HP avec mémoire cache |

---

## 🔧 Partie 1 — Identification des composants matériels

### Étape 1 : Extraction des alimentations

Les deux unités d'alimentation électrique sont retirées de leurs emplacements afin d'observer leurs caractéristiques et de poursuivre le démontage du serveur.

<img src="./images/IMG_2702.jpg" width="250">

*Présentation des deux unités d'alimentation HP.*

### Étape 2 : Inspection des unités de stockage

Les trois disques SAS sont extraits des compartiments hot-swap situés sur la façade avant du serveur.

<img src="./images/IMG_2705.jpg" width="250">

*Observation des trois disques après leur extraction.*

Les informations inscrites sur l'étiquette permettent d'identifier un disque SAS d'une capacité de 146 Go et d'une vitesse de rotation de 15 000 tours par minute.

<img src="./images/IMG_2706.jpg" width="250">

*Caractéristiques techniques du disque SAS.*

### Étape 3 : Observation de la mémoire vive

Les modules de mémoire sont retirés afin d'examiner leurs références et leurs capacités respectives.

La photographie présente une barrette PC3-8500R de 16 Go ainsi que quatre barrettes de 4 Go.

<img src="./images/IMG_2707.jpg" width="250">

*Identification des modules de mémoire RAM.*

### Étape 4 : Extraction d'un processeur

Le dissipateur thermique est démonté pour accéder au socket de la carte mère.

Le processeur Intel Xeon est ensuite retiré afin d'identifier ses caractéristiques, notamment sa fréquence de 2,53 GHz.

<img src="./images/IMG_2711.jpg" width="250">

*Observation du processeur après son extraction.*

### Étape 5 : Identification du module cache

Le module de mémoire cache associé au contrôleur RAID HP est localisé pendant le démontage.

Ce composant contribue à l'amélioration des performances des opérations de stockage.

<img src="./images/IMG_2714.jpg" width="250">

*Module cache du contrôleur de stockage HP.*

---

## 🧪 Partie 2 — Tests de reconnaissance du matériel

### Étape 6 : Démarrage avec une configuration minimale

Un premier démarrage est effectué avec un seul processeur Intel Xeon E5540 et une barrette de mémoire de 16 Go.

Les informations affichées sont les suivantes :

- `16 GB Installed`
- `1 Processor`
- Fréquence du processeur : 2,53 GHz.

<img src="./images/IMG_2717.jpg" width="250">

*Résultat du premier test de démarrage.*

La touche **F9** permet d'accéder au ROM-Based Setup Utility, l'interface de configuration matérielle du serveur.

<img src="./images/IMG_2718.jpg" width="250">

*Accès aux paramètres de configuration.*

La mention `Proc 2 Not Installed` indique que le deuxième emplacement de processeur est vide.

<img src="./images/IMG_2719.jpg" width="250">

*Contrôle de l'état du deuxième socket.*

### Étape 7 : Validation des deux processeurs

Le second processeur est remis en place tout en conservant la barrette de mémoire de 16 Go.

Après le redémarrage, le système reconnaît les deux processeurs et affiche :

- Processor 1
- Processor 2
- `16384 MB Memory Configured`

<img src="./images/IMG_2720.jpg" width="250">

*Confirmation de la reconnaissance des deux processeurs.*

---

## 💽 Partie 3 — Mise en place du RAID 5

### Étape 8 : Accès à l'interface de gestion du stockage

L'utilitaire HP Array Configuration Utility est utilisé pour consulter les paramètres du contrôleur et gérer les volumes logiques.

<img src="./images/IMG_2722.jpg" width="250">

*Interface de gestion du stockage RAID.*

### Étape 9 : Suppression de l'ancienne configuration

Un ancien volume RAID 5 d'une capacité approximative de 273,4 Go est présent sur le contrôleur.

Cette configuration est supprimée dans le cadre du laboratoire afin de préparer un nouveau volume logique.

<img src="./images/IMG_2723.jpg" width="250">

*Consultation de l'ancien volume RAID.*

> La suppression d'un volume RAID peut entraîner la perte des données qu'il contient.

### Étape 10 : Création du nouveau volume RAID 5

Les trois disques SAS de 146 Go sont sélectionnés pour constituer un volume RAID 5.

Cette configuration permet :

- La répartition des données entre les disques.
- L'utilisation d'informations de parité.
- La tolérance à la panne d'un seul disque.
- Une utilisation efficace de la capacité de stockage.

<img src="./images/IMG_2724.jpg" width="250">

*Sélection des disques et du niveau RAID 5.*

### Étape 11 : Sauvegarde des paramètres

Les paramètres sélectionnés sont contrôlés avant la validation de la configuration.

La touche **F8** permet d'enregistrer les modifications apportées au contrôleur RAID.

<img src="./images/IMG_2725.jpg" width="250">

*Validation de la nouvelle configuration.*

### Étape 12 : Contrôle du volume logique

Après l'enregistrement, le contrôleur affiche les caractéristiques suivantes :

| Paramètre | Valeur |
|---|---|
| Volume logique | Logical Drive #1 |
| Niveau RAID | RAID 5 |
| Capacité | Environ 273,4 Go |
| État | OK |

L'état OK confirme que le volume logique est reconnu comme opérationnel par le contrôleur.

<img src="./images/IMG_2726.jpg" width="250">

*Vérification du volume RAID créé.*

---

## 🔩 Partie 4 — Réassemblage et contrôle final

### Étape 13 : Réinstallation de la mémoire vive

Les différentes barrettes de mémoire sont replacées dans leurs emplacements respectifs.

La capacité nominale totale est calculée comme suit :

- 2 × 16 Go = 32 Go.
- 8 × 4 Go = 32 Go.
- Total = 64 Go.

Au démarrage, le BIOS Memory Diagnostic affiche :

`61440 MB Available`

Cette valeur représente environ 60 Go de mémoire disponible. Un écart de 4 Go est constaté par rapport à la capacité nominale.

<img src="./images/IMG_2727.jpg" width="250">

*Résultat du diagnostic de la mémoire vive.*

### Étape 14 : Vérification générale du serveur

Après la réinstallation des composants, un dernier démarrage est réalisé pour contrôler la configuration matérielle du serveur.

La configuration finale comprend :

- Deux processeurs Intel Xeon E5540.
- Deux blocs d'alimentation HP.
- Trois disques SAS regroupés en RAID 5.
- Environ 60 Go de mémoire disponible.

<img src="./images/IMG_2728.jpg" width="250">

*Contrôle du serveur après son réassemblage.*

---

## 📊 Synthèse des résultats

| Élément vérifié | Résultat |
|---|---|
| Modèle du serveur | HP ProLiant DL360 G6 |
| Nombre de processeurs | 2 |
| Type de processeurs | Intel Xeon E5540 |
| Fréquence | 2,53 GHz |
| Capacité nominale de la RAM | 64 Go |
| Mémoire disponible affichée | 61 440 Mo, environ 60 Go |
| Nombre de disques | 3 |
| Capacité de chaque disque | 146 Go |
| Technologie des disques | SAS |
| Configuration du stockage | RAID 5 |
| Volume logique | Logical Drive #1 |
| Capacité du volume | Environ 273,4 Go |
| État du volume | OK |
| Nombre d'alimentations | 2 |

---

## 📝 Conclusion

Ce laboratoire permet de mieux comprendre l'organisation matérielle d'un serveur professionnel ainsi que le rôle de ses principaux composants.

Les différents essais de démarrage démontrent l'importance de contrôler la reconnaissance des processeurs et de la mémoire vive après chaque modification matérielle.

La configuration du RAID 5 illustre également le fonctionnement d'un système de stockage utilisant la parité pour assurer une tolérance à la panne d'un disque.

Les résultats indiquent que les deux processeurs sont correctement reconnus et que le volume logique de 273,4 Go présente un état opérationnel.

Le diagnostic affiche environ 60 Go de mémoire disponible sur les 64 Go nominaux. L'origine de cet écart reste à vérifier avant de poursuivre avec l'installation d'un système d'exploitation.

---

**Malika Haddadi — 300156967**

*Collège Boréal — Administration Linux*

