
# 🖥️ Exploration matérielle et configuration du serveur HP ProLiant DL360 G6

| Informations | Détails |
|---|---|
| 👤 Étudiante | Malika Haddadi |
| 🆔 Matricule | 300156967 |
| 🎓 Programme | TSIQ – Techniques des systèmes informatiques |
| 📚 Cours | Administration Linux |

## 🎯 Présentation du laboratoire

Cette activité pratique porte sur la découverte de l'architecture matérielle d'un serveur HP ProLiant DL360 G6.

Elle comprend le retrait et l'identification des différents composants internes, leur réinstallation ainsi que plusieurs tests de démarrage permettant de contrôler la reconnaissance des processeurs et de la mémoire vive.

Une configuration RAID 5 est également réalisée afin de regrouper les trois disques SAS dans un même volume logique.

## 📋 Caractéristiques des équipements

| Matériel | Description |
|---|---|
| Serveur | HP ProLiant DL360 G6 |
| Stockage | 3 disques SAS de 146 Go |
| Alimentation électrique | 2 blocs d'alimentation HP |
| Mémoire RAM | 2 barrettes de 16 Go et 8 barrettes de 4 Go |
| Processeurs | 2 Intel Xeon E5540 à 2,53 GHz |
| Gestion du stockage | Contrôleur RAID HP équipé d'un module cache |

---

## 🔧 Partie 1 — Identification des composants matériels

### Étape 1 : Extraction des alimentations

Les deux unités d'alimentation électrique sont retirées de leur emplacement afin d'observer leur structure et de faciliter l'accès aux autres éléments du serveur.

<!-- Insérer le lien original de l'image -->

*Présentation des deux unités d'alimentation HP.*

### Étape 2 : Inspection des unités de stockage

Les trois disques SAS sont extraits des compartiments situés sur la façade avant du serveur. Ces compartiments disposent d'un système hot-swap.

<!-- Insérer le lien original de l'image -->

*Extraction des disques de leurs compartiments.*

L'observation de l'étiquette d'un disque permet de déterminer sa capacité de 146 Go ainsi que sa vitesse de rotation de 15 000 tours par minute.

<!-- Insérer le lien original de l'image -->

*Caractéristiques techniques d'un disque SAS.*

### Étape 3 : Observation de la mémoire vive

Les modules de mémoire sont retirés afin d'examiner leurs références et leurs capacités respectives.

La capture présente notamment une barrette PC3-8500R de 16 Go accompagnée de quatre barrettes de 4 Go.

<!-- Insérer le lien original de l'image -->

*Présentation des modules de mémoire RAM.*

### Étape 4 : Extraction d'un processeur

Le dissipateur thermique est démonté pour accéder au processeur installé sur la carte mère.

Le processeur retiré appartient à la gamme Intel Xeon et possède une fréquence de fonctionnement de 2,53 GHz.

<!-- Insérer le lien original de l'image -->

*Identification du processeur après son extraction.*

### Étape 5 : Identification de la mémoire cache RAID

Le démontage permet également de localiser le module de mémoire cache utilisé par le contrôleur de stockage HP.

Ce composant contribue à l'optimisation des opérations de lecture et d'écriture.

<!-- Insérer le lien original de l'image -->

*Module cache associé au contrôleur de stockage.*

---

## 🧪 Partie 2 — Tests de reconnaissance du matériel

### Étape 6 : Premier démarrage avec une configuration minimale

Un premier test est effectué avec les éléments suivants :

- Un processeur Intel Xeon E5540.
- Une barrette de mémoire de 16 Go.

Pendant le démarrage, le serveur affiche les informations suivantes :

- `16 GB Installed`
- `1 Processor`
- Fréquence du processeur : 2,53 GHz.

Ces indications confirment la reconnaissance des composants installés.

<!-- Insérer le lien original de l'image -->

*Résultat du premier test de démarrage.*

 L'utilisation de la touche **F9** permet d'accéder au ROM-Based Setup Utility, qui donne accès aux paramètres matériels du serveur.

<!-- Insérer le lien original de l'image -->

*Accès à l'interface de configuration du serveur.*

La mention `Proc 2 Not Installed` indique que le deuxième emplacement de processeur est vide, ce qui correspond à la configuration de ce premier test.

<!-- Insérer le lien original de l'image -->

*Vérification de l'état du deuxième socket.*

### Étape 7 : Installation et validation du second processeur

Le deuxième processeur est remis en place sans modifier la quantité de mémoire vive utilisée précédemment.

Après redémarrage, les informations affichées sont :

- Processor 1 reconnu.
- Processor 2 reconnu.
- 16384 MB Memory Configured.

Le serveur reconnaît donc les deux processeurs ainsi que les 16 Go de mémoire installée.

<!-- Insérer le lien original de l'image -->

*Confirmation de la reconnaissance des deux processeurs.*

---

## 💽 Partie 3 — Mise en place d'un volume RAID 5

### Étape 8 : Accès à l'interface de gestion du stockage

L'utilitaire de configuration RAID HP est ouvert afin de consulter les volumes logiques et de gérer les disques physiques disponibles.

Cette interface permet notamment de créer, de consulter et de supprimer des configurations RAID.

<!-- Insérer le lien original de l'image -->

*Interface de gestion du contrôleur RAID HP.*

### Étape 9 : Suppression de l'ancienne configuration

Un volume logique RAID 5 d'une capacité approximative de 273,4 Go est déjà présent sur le contrôleur.

Dans le cadre du laboratoire, cette ancienne configuration est supprimée afin de préparer un nouveau volume logique.

> Attention : la suppression d'un volume RAID peut entraîner la perte des données qu'il contient.

<!-- Insérer le lien original de l'image -->

*Informations relatives à l'ancien volume logique.*

### Étape 10 : Création du nouveau RAID 5

Les trois disques SAS de 146 Go sont sélectionnés pour constituer un nouveau volume RAID 5.

Cette technologie présente plusieurs avantages :

- Répartition des données sur plusieurs disques.
- Utilisation d'informations de parité distribuées.
- Tolérance à la panne d'un seul disque.
- Optimisation de la capacité de stockage disponible.

<!-- Insérer le lien original de l'image -->

*Sélection des disques et du mode RAID 5.*

### Étape 11 : Validation des paramètres

Les paramètres du nouveau volume sont contrôlés avant leur enregistrement.

La touche **F8** permet de confirmer et de sauvegarder la configuration sélectionnée.

<!-- Insérer le lien original de l'image -->

*Validation des paramètres du volume RAID.*

### Étape 12 : Vérification du stockage configuré

Une fois la configuration enregistrée, le contrôleur présente les informations suivantes :

| Paramètre | Valeur |
|---|---|
| Nom du volume | Logical Drive #1 |
| Niveau RAID | RAID 5 |
| Capacité affichée | Environ 273,4 Go |
| État | OK |

L'état OK indique que le volume logique est reconnu comme opérationnel par le contrôleur.

<!-- Insérer le lien original de l'image -->

*Contrôle du nouveau volume logique.*

---

## 🔩 Partie 4 — Réassemblage et contrôle général

### Étape 13 : Réinstallation des modules de mémoire

Les différentes barrettes de mémoire sont replacées dans leurs emplacements respectifs.

La capacité nominale totale est calculée de la manière suivante :

- 2 × 16 Go = 32 Go.
- 8 × 4 Go = 32 Go.
- Capacité nominale totale : 64 Go.

Lors du démarrage, l'outil BIOS Memory Diagnostic affiche :

`61440 MB Available`

Cette valeur représente environ 60 Go de mémoire disponible. Un écart de 4 Go est donc constaté par rapport à la capacité nominale des barrettes.

<!-- Insérer le lien original de l'image -->

*Résultat du diagnostic de la mémoire vive.*

### Étape 14 : Contrôle après réassemblage

Une fois l'ensemble des composants réinstallés, un dernier démarrage est effectué afin de vérifier la configuration générale du serveur.

Les éléments présents dans la configuration finale sont :

- Deux processeurs Intel Xeon E5540.
- Deux blocs d'alimentation HP.
- Trois disques SAS configurés en RAID 5.
- Environ 60 Go de mémoire disponible selon le diagnostic.

<!-- Insérer le lien original de l'image -->

*Résultat du contrôle final après réassemblage.*

---

## 📊 Bilan des vérifications

| Élément vérifié | Résultat obtenu |
|---|---|
| Modèle du serveur | HP ProLiant DL360 G6 |
| Nombre de processeurs détectés | 2 |
| Modèle des processeurs | Intel Xeon E5540 |
| Fréquence | 2,53 GHz |
| Mémoire nominale | 64 Go |
| Mémoire disponible affichée | 61 440 Mo (environ 60 Go) |
| Nombre de disques | 3 |
| Capacité individuelle | 146 Go |
| Technologie de stockage | SAS |
| Niveau RAID | RAID 5 |
| Capacité du volume logique | Environ 273,4 Go |
| État du volume | OK |
| Nombre d'alimentations | 2 |

---

## 📝 Conclusion

Cette activité pratique permet de mieux comprendre l'organisation interne d'un serveur professionnel et le rôle de ses différents composants matériels.

Les essais de démarrage démontrent l'importance de vérifier la reconnaissance des processeurs et de la mémoire après chaque modification matérielle.

La mise en place du RAID 5 permet également de comprendre le fonctionnement d'un système de stockage utilisant la parité pour assurer une tolérance à la panne d'un disque.

Les résultats obtenus montrent que les deux processeurs sont reconnus et que le volume logique présente un état opérationnel. Le diagnostic indique environ 60 Go de mémoire disponible sur les 64 Go nominaux.

L'origine de cet écart mémoire reste à vérifier avant de poursuivre avec l'installation d'un système d'exploitation.

---

**Malika Haddadi — 300156967**

*Collège Boréal — Administration Linux*

