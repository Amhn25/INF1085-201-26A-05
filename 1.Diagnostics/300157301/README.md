# 🔌 Travail 1 – Diagnostics d'un serveur HP ProLiant DL360 G6

**Étudiant :** 300157301  
**Cours :** INF1085 – Administration Linux  
**Établissement :** Collège Boréal

---

## 🎯 1. Objectif du travail

L'objectif de ce travail est d'étudier le diagnostic matériel d'un serveur HP ProLiant DL360 G6 qui présente un problème de démarrage.

Le diagnostic consiste à identifier les composants matériels, comprendre le fonctionnement du processeur et de son socket, examiner les causes possibles d'un échec du démarrage et proposer des solutions adaptées.

Une attention particulière est portée au socket LGA1366, aux processeurs Intel Xeon, à la mémoire RAM et au système de stockage.

## 🖥️ 2. Présentation du serveur

Le HP ProLiant DL360 G6 est un serveur destiné aux environnements professionnels et aux centres de données. Il possède une architecture permettant l'utilisation de deux processeurs Intel Xeon, de plusieurs barrettes de mémoire et de disques SAS.

**Principaux composants à identifier :**

- Carte mère (System Board).
- Deux sockets pour processeurs.
- Processeurs Intel Xeon.
- Barrettes de mémoire RAM.
- Disques durs SAS.
- Contrôleur RAID.
- Blocs d'alimentation.
- Système de refroidissement et ventilateurs.

**Image du serveur :**

![Serveur HP ProLiant DL360 G6](images/serveur.jpg)

## 🔍 3. Identification des composants matériels

### 3.1 Processeurs Intel Xeon

Le serveur utilise des processeurs Intel Xeon compatibles avec le socket LGA1366.

Le processeur est responsable de l'exécution des instructions et du traitement des données. Le serveur peut fonctionner avec un ou deux processeurs, selon sa configuration.

![Processeur Intel Xeon](images/processeur.jpg)

### 3.2 Socket LGA1366

Le socket LGA1366 est le support qui permet de connecter le processeur à la carte mère.

Contrairement à certains anciens sockets, les broches de connexion se trouvent sur la carte mère et non sur le processeur.

Un problème au niveau de ces broches peut empêcher le bon fonctionnement du processeur ou provoquer un échec du démarrage.

![Socket LGA1366](images/socket.jpg)

### 3.3 Mémoire RAM

La mémoire vive (RAM) permet de stocker temporairement les données utilisées par le processeur.

Une mauvaise installation d'une barrette ou une incompatibilité peut provoquer des erreurs pendant le POST et empêcher le serveur de démarrer correctement.

![Mémoire RAM](images/ram.jpg)

### 3.4 Disques et contrôleur RAID

Le serveur utilise des disques SAS pour le stockage des données.

Le contrôleur RAID permet de regrouper plusieurs disques physiques afin de créer un volume logique. Il peut également fournir une tolérance aux pannes selon le niveau RAID choisi.

![Disques et contrôleur RAID](images/disques.jpg)

### 3.5 Alimentation et refroidissement

Les blocs d'alimentation fournissent l'énergie électrique nécessaire au fonctionnement du serveur.

Les ventilateurs assurent le refroidissement des composants. Une température trop élevée ou une défaillance du système de refroidissement peut provoquer l'arrêt du serveur.

![Composants matériels](images/composants.jpg)

## 🧪 4. Diagnostic du problème de démarrage

Lorsqu'un serveur ne démarre pas correctement après l'installation d'un deuxième processeur, plusieurs causes peuvent être envisagées :

- Processeur mal installé ou défectueux.
- Broches pliées ou endommagées dans le socket.
- Mémoire RAM mal installée.
- Problème au niveau de la carte mère.
- Problème d'alimentation ou de refroidissement.

Il est important de procéder par élimination afin de trouver la cause la plus probable.

## ⚙️ 5. Analyse du socket LGA1366

### Cas 1 : Quelques broches légèrement pliées

Lorsque quelques broches sont légèrement pliées, le contact électrique entre le processeur et la carte mère peut être perturbé.

Une inspection visuelle avec un bon éclairage et une loupe permet de repérer les broches mal alignées.

Une réparation peut parfois être possible, mais elle doit être effectuée avec beaucoup de précision afin de ne pas casser les broches.

![Inspection du socket](images/socket.jpg)

### Cas 2 : Socket fortement endommagé

Si plusieurs broches sont cassées, arrachées ou écrasées, la réparation devient beaucoup plus difficile.

Le remplacement du socket nécessite un équipement spécialisé de soudure et de reprise BGA ainsi qu'une expérience professionnelle.

Sur un serveur ancien, cette réparation peut coûter plus cher que le remplacement de la carte mère.

### Cas 3 : Remplacement de la carte système

Si le socket est gravement endommagé, le remplacement de la carte système peut être une solution plus raisonnable.

Il faut toutefois vérifier la compatibilité de la carte de remplacement avec le modèle HP ProLiant DL360 G6 et ses composants.

## 🖥️ 6. Vérification du POST et du BIOS

Le POST (Power-On Self-Test) est une série de vérifications automatiques effectuées par le serveur au démarrage.

Il permet notamment de vérifier la présence et le fonctionnement de certains composants matériels.

Le BIOS permet ensuite de consulter les informations relatives au processeur, à la mémoire et aux périphériques.

Sur ce serveur HP, la touche F9 permet d'accéder au ROM-Based Setup Utility.

![Écran POST](images/post.jpg)

![Configuration BIOS](images/bios.jpg)

**Informations à vérifier dans le BIOS :**

- Nombre de processeurs détectés.
- Modèle et fréquence des processeurs.
- Quantité de mémoire RAM détectée.
- État des périphériques de stockage.
- Messages d'erreur éventuels.

## 🔧 7. Méthode de diagnostic des processeurs

Pour déterminer si le problème vient du deuxième processeur ou du deuxième socket, une méthode consiste à tester les composants séparément.

1. Éteindre complètement le serveur et débrancher les alimentations.
2. Vérifier visuellement les sockets et les processeurs.
3. Vérifier l'installation correcte de la mémoire RAM.
4. Tester le démarrage avec une configuration minimale compatible.
5. Comparer les résultats obtenus avec les différents processeurs et sockets.

Si un processeur fonctionne dans le premier socket, mais pas dans le deuxième, le problème peut provenir du deuxième socket ou de son circuit associé.

Si le processeur ne fonctionne dans aucun socket compatible, il peut être défectueux.

Ces tests doivent être effectués en respectant les consignes de sécurité et les règles de compatibilité du serveur.

## 💽 8. Configuration des disques et du RAID

Le contrôleur RAID permet de gérer les disques physiques et de créer des volumes logiques.

Pour un serveur équipé de trois disques SAS, le RAID 5 constitue une possibilité de configuration.

### 8.1 Principe du RAID 5

Le RAID 5 répartit les données et les informations de parité sur les différents disques.

Ses principaux avantages sont :

- Tolérance à la panne d'un disque.
- Répartition des données sur plusieurs disques.
- Utilisation plus efficace de la capacité que le RAID 1.

Avec trois disques de 146 Go, la capacité théorique d'un volume RAID 5 est d'environ 292 Go avant les différences d'unités, les métadonnées et les réservations du contrôleur.

### 8.2 Configuration du volume logique

La configuration se fait depuis l'utilitaire du contrôleur RAID.

Les principales opérations sont :

1. Accéder à l'utilitaire de configuration RAID.
2. Vérifier les disques physiques détectés.
3. Sélectionner les trois disques SAS.
4. Choisir le niveau RAID 5.
5. Créer le volume logique.
6. Enregistrer la configuration.
7. Vérifier l'état du volume logique.

![Configuration RAID](images/raid.jpg)

### 8.3 Formatage des disques

Après la création du volume logique, celui-ci doit être initialisé et formaté avant de pouvoir être utilisé par un système d'exploitation.

Le formatage consiste à créer un système de fichiers permettant de stocker et d'organiser les données.

Sous Linux, les commandes suivantes permettent d'illustrer les opérations sur un volume identifié correctement :

```bash
lsblk
sudo fdisk -l
sudo parted /dev/sdX
sudo mkfs.ext4 /dev/sdX1
```

**Attention :** `/dev/sdX` est un exemple. Il faut identifier précisément le bon périphérique avant toute opération. Le formatage supprime les données présentes sur la partition ciblée.

## 🛠️ 9. Solutions possibles

Selon les résultats du diagnostic, plusieurs solutions peuvent être envisagées :

| Problème constaté | Solution possible |
|---|---|
| Barrette RAM mal installée | Réinstaller correctement la mémoire |
| Processeur mal positionné | Vérifier son installation |
| Broches légèrement pliées | Faire inspecter et réaligner avec précision |
| Socket fortement endommagé | Remplacer le socket ou la carte mère |
| Processeur défectueux | Remplacer le processeur |
| Disque non détecté | Vérifier le disque, le connecteur et le contrôleur |
| Problème d'alimentation | Vérifier les blocs d'alimentation |

## 📋 10. Vérification finale

Après les interventions, plusieurs vérifications permettent de confirmer que le serveur fonctionne correctement :

- Le serveur démarre sans erreur.
- Le POST se termine correctement.
- Les processeurs sont détectés.
- La mémoire RAM est reconnue.
- Les disques sont détectés par le contrôleur RAID.
- Le volume logique présente un état normal.
- Les ventilateurs et les alimentations fonctionnent correctement.

## ✅ 11. Conclusion

Ce travail permet de comprendre l'importance du diagnostic matériel dans l'administration des serveurs Linux.

L'étude du HP ProLiant DL360 G6 montre qu'un problème de démarrage peut avoir plusieurs origines, notamment un processeur défectueux, un socket endommagé, une mauvaise installation de la mémoire ou un problème d'alimentation.

Une démarche méthodique, basée sur l'inspection des composants et la vérification du POST et du BIOS, permet de réduire les possibilités et d'identifier la cause du problème.

Enfin, la compréhension du contrôleur RAID et du formatage des disques est essentielle pour préparer le serveur à accueillir un système d'exploitation.

---

**Cours :** INF1085 – Administration Linux  
**Collège :** Collège Boréal  
**Matricule :** 300157301  
**Dépôt GitHub :** Amhn25