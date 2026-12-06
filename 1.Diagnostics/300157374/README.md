# 🖥️ Démontage et remontage d’un serveur HP ProLiant DL360 G6

**Étudiant :** yanis nait idir  
**Matricule :** 300157374  
**Programme :** TSIQ – Techniques des systèmes informatiques

## 🎯 Objectif du laboratoire

Ce laboratoire consiste à démonter un serveur HP ProLiant DL360 G6 pour identifier ses principaux composants, puis à les réinstaller. Plusieurs démarrages permettent de vérifier la détection de la mémoire et des processeurs. Le laboratoire comprend aussi la création d’un volume RAID 5 à partir de trois disques SAS.

## 🔍 Inventaire du matériel

| Composant | Quantité et caractéristiques |
|---|---|
| Disques durs | 3 disques SAS de 146 Go |
| Alimentations | 2 blocs d’alimentation HP |
| Mémoire vive | 2 barrettes de 16 Go et 8 barrettes de 4 Go |
| Processeurs | 2 Intel Xeon E5540 à 2,53 GHz |
| Contrôleur de stockage | Contrôleur RAID HP avec module de mémoire cache |

## 🔧 Partie 1 — Démontage du serveur

### Étape 1 — Retirer les blocs d’alimentation

Les deux blocs d’alimentation sont retirés du châssis pour permettre leur identification et poursuivre le démontage.

<img src="./images/IMG_2702.jpg" width="250">

*Les deux blocs d’alimentation HP.*

### Étape 2 — Retirer et examiner les disques SAS

Les trois disques sont retirés des baies **hot-swap**, accessibles à l’avant du serveur.

<img src="./images/IMG_2705.jpg" width="250">

*Retrait des disques installés dans les baies avant.*

L’étiquette d’un des disques permet de relever ses caractéristiques. Il s’agit d’un disque **SAS de 146 Go** qui tourne à **15 000 tr/min**.

<img src="./images/IMG_2706.jpg" width="250">

*Identification d’un disque SAS de 146 Go.*

### Étape 3 — Identifier les barrettes de mémoire

Les barrettes sont retirées de leurs emplacements pour relever leur type et leur capacité. La photo montre une barrette **PC3-8500R de 16 Go** et quatre barrettes de **4 Go**.

<img src="./images/IMG_2707.jpg" width="250">

*Barrettes de mémoire retirées du serveur.*

### Étape 4 — Retirer un processeur

Le dissipateur thermique est retiré pour accéder au socket. L’un des processeurs Intel Xeon, cadencé à **2,53 GHz**, est ensuite retiré.

<img src="./images/IMG_2711.jpg" width="250">

*Retrait d’un processeur Intel Xeon.*

### Étape 5 — Repérer le module de mémoire cache

Le module de mémoire cache associé au contrôleur RAID HP est identifié pendant le démontage.

<img src="./images/IMG_2714.jpg" width="250">

*Module de mémoire cache du contrôleur RAID.*

## 🧪 Partie 2 — Vérification des processeurs et de la mémoire

### Étape 6 — Démarrer avec un processeur et 16 Go de RAM

Le premier essai est réalisé avec **un processeur** et **une barrette de 16 Go**. L’écran de démarrage affiche `16 GB Installed` et `1 Processor`. Le processeur reconnu est un **Intel Xeon E5540 à 2,53 GHz**.

<img src="./images/IMG_2717.jpg" width="250">

*Détection du processeur et des 16 Go de mémoire au démarrage.*

La touche **F9** donne accès au **ROM-Based Setup Utility**, l’utilitaire de configuration du serveur.

<img src="./images/IMG_2718.jpg" width="250">

*Écran de démarrage indiquant la touche d’accès à l’utilitaire.*

Dans cet utilitaire, la mention `Proc 2 Not Installed` correspond à la configuration utilisée pour ce premier essai.

<img src="./images/IMG_2719.jpg" width="250">

*État du deuxième emplacement de processeur.*

### Étape 7 — Vérifier la détection des deux processeurs

Le deuxième processeur est réinstallé et la même barrette de **16 Go** est utilisée. Au redémarrage, le serveur détecte **Processor 1** et **Processor 2**. Il affiche également `16384 MB Memory Configured`.

<img src="./images/IMG_2720.jpg" width="250">

*Les deux processeurs sont détectés avec 16 Go de mémoire configurée.*

## 💽 Partie 3 — Configuration du stockage RAID

### Étape 8 — Ouvrir l’utilitaire de configuration RAID

Le **HP Array Configuration Utility** permet de consulter la configuration du contrôleur ainsi que de créer ou de supprimer un volume logique.

<img src="./images/IMG_2722.jpg" width="250">

*Menu de configuration des volumes logiques.*

### Étape 9 — Supprimer le volume existant

Le contrôleur affiche un ancien volume **RAID 5** d’environ **273,4 Go**. Ce volume est supprimé pour permettre la création d’un nouveau volume dans le cadre du laboratoire.

<img src="./images/IMG_2723.jpg" width="250">

*Ancienne configuration du volume logique.*

### Étape 10 — Sélectionner les disques et le niveau RAID

Les trois disques SAS sont sélectionnés et regroupés en **RAID 5**. Ce niveau répartit les données et les informations de parité sur les disques.

<img src="./images/IMG_2724.jpg" width="250">

*Sélection des trois disques et du niveau RAID 5.*

### Étape 11 — Enregistrer la configuration

Les paramètres sont vérifiés à l’écran. La touche **F8** permet ensuite d’enregistrer la configuration choisie.

<img src="./images/IMG_2725.jpg" width="250">

*Écran de confirmation de la configuration RAID.*

### Étape 12 — Contrôler le volume logique

Après l’enregistrement, le contrôleur affiche le **Logical Drive #1**, configuré en **RAID 5**. Sa capacité affichée est d’environ **273,4 Go** et son état est `OK`.

<img src="./images/IMG_2726.jpg" width="250">

*Vérification du volume logique créé.*

## 🔩 Partie 4 — Remontage et vérification finale

### Étape 13 — Réinstaller toutes les barrettes de mémoire

Après les essais, les barrettes sont remises en place. Au démarrage, le **BIOS Memory Diagnostic** affiche la quantité de mémoire disponible suivante.

```text
61440 MB Available
```

Cette valeur correspond à environ **60 Go de mémoire disponible**. Les capacités nominales des barrettes répertoriées totalisent **64 Go**.

<img src="./images/IMG_2727.jpg" width="250">

*Diagnostic mémoire après la réinstallation des barrettes.*

### Étape 14 — Vérifier la configuration après le remontage

Le serveur est redémarré après la remise en place des composants. La configuration finale comprend les deux processeurs Intel Xeon, les trois disques SAS regroupés en RAID 5 et les deux blocs d’alimentation. Le diagnostic au démarrage affiche environ **60 Go** de mémoire disponible.

<img src="./images/IMG_2728.jpg" width="250">

*Écran de vérification après le remontage du serveur.*

## 📊 Résultats du laboratoire

| Élément | Résultat |
|---|---|
| Serveur | HP ProLiant DL360 G6 |
| Processeurs détectés | 2 × Intel Xeon E5540 à 2,53 GHz |
| Capacité nominale des barrettes | 64 Go (2 × 16 Go + 8 × 4 Go) |
| Mémoire disponible affichée | 61 440 Mo, soit environ 60 Go |
| Disques | 3 × SAS de 146 Go |
| Configuration du stockage | RAID 5 |
| Volume logique | Logical Drive #1, environ 273,4 Go, état `OK` |
| Blocs d’alimentation | 2 blocs HP |

## ✅ Conclusion

Ce laboratoire m’a permis de repérer et de manipuler les principaux composants du HP ProLiant DL360 G6. Les démarrages successifs ont confirmé que le serveur détectait les configurations à un puis à deux processeurs. Après le remontage, le diagnostic a affiché environ **60 Go de mémoire disponible**.

J’ai également reconfiguré les trois disques SAS en **RAID 5**. Le contrôleur a confirmé la création d’un volume logique d’environ **273,4 Go** avec l’état `OK`. Le serveur est prêt pour l’étape suivante, l’installation d’un système d’exploitation.
