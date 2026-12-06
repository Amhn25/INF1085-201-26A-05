# Malika Haddadi — 300156967

# 🖥️ Configuration Serveur — HP ProLiant DL360 G6

![Statut](https://img.shields.io/badge/statut-op%C3%A9rationnel-brightgreen)
![RAID](https://img.shields.io/badge/RAID-5-blue)
![RAM](https://img.shields.io/badge/RAM-64%20Go-lightgrey)

Documentation de l'assemblage matériel et de la configuration RAID d'un serveur **HP ProLiant DL360 G6** réalisée par **Malika Haddadi**.

## 📑 Table des matières

- [Informations système](#ℹ️-informations-système)
- [1. Aperçu de l'assemblage](#1-aperçu-de-lassemblage)
- [2. Installation de la RAM](#2-installation-de-la-ram)
- [3. Installation du processeur (CPU)](#3-installation-du-processeur-cpu)
- [4. Installation des disques durs](#4-installation-des-disques-durs)
- [5. Séquence de démarrage (POST)](#5-séquence-de-démarrage-post)
- [6. Configuration RAID](#6-configuration-raid-utilitaire-hp-smart-array)
- [Résumé de la configuration finale](#-résumé-de-la-configuration-finale)
- [Notes](#️-notes)

## ℹ️ Informations système

| Champ | Valeur |
|---|---|
| Technicienne / Étudiante | Malika Haddadi |
| Modèle | HP ProLiant DL360 G6 |
| Numéro de série (S/N) | `MXQ01105H4` |
| ID produit | `470065-152` |
| Version du BIOS | P64, 03/01/2010 |
| Contrôleur RAID | HP Smart Array P410i, slot 0 |

---

## 1. Aperçu de l'assemblage

Le serveur a été ouvert sur l'établi afin d'installer et de vérifier les composants internes (RAM, processeur, disques) avant sa remise en baie.

<p align="center">
  <img src="images/A.png" width="300" alt="Serveur ouvert sur l'établi">
</p>

<p align="center"><em>Figure A — Serveur ouvert sur l'établi, écran, clavier et souris branchés directement pour la configuration.</em></p>

<br>

## 2. Installation de la RAM

La mémoire installée comprend **4 barrettes de 16 Go**, pour un total de **64 Go de RAM**, insérées dans les emplacements DIMM de la carte mère.

<p align="center">
  <img src="images/B.png" width="300" alt="Installation des barrettes de RAM">
</p>

<p align="center"><em>Figure B — Installation des barrettes de mémoire vive sur la carte mère.</em></p>

<br>

## 3. Installation du processeur (CPU)

Le serveur dispose de deux sockets processeur (Proc 1 et Proc 2). Un seul processeur a pu être installé et configuré avec succès.

- ✅ **Proc 1** : installé et fonctionnel (Intel, 2,40 GHz, 12 Mo de cache L3)
- ❌ **Proc 2** : une tentative d'installation a été effectuée, mais le processeur n'a pas été reconnu par le système (`Not Installed`) — non conservé dans la configuration finale

<p align="center">
  <img src="images/C.png" width="300" alt="Tentative d'installation du deuxième processeur">
</p>

<p align="center"><em>Figure C — Tentative d'installation du second processeur (socket ouvert, processeur mis de côté).</em></p>

<br>

<p align="center">
  <img src="images/D.png" width="300" alt="Écran RBSU / carte mère">
</p>

<p align="center"><em>Figure D — Vue interne / RBSU confirmant l'état du système (Proc 2 non utilisé).</em></p>

<br>

## 4. Installation des disques durs

Trois disques durs SAS de **146,8 Go** chacun ont été installés dans les baies du serveur (Baie 1, Baie 2 et Baie 3, Port 1I, Box 1).

<p align="center">
  <img src="images/E.png" width="300" alt="Châssis ouvert avec les baies de disques">
</p>

<p align="center"><em>Figure E — Châssis du serveur ouvert montrant les emplacements des baies de disques (Bay 1 à 3).</em></p>

<br>

## 5. Séquence de démarrage (POST)

Au démarrage, le serveur exécute sa séquence POST (*Power-On Self-Test*) : initialisation du contrôleur SATA, de la carte réseau Broadcom NetXtreme II, du module iLO 2 (*Integrated Lights-Out*), puis du contrôleur **Smart Array P410i**.

<p align="center">
  <img src="images/F.png" width="300" alt="Séquence de démarrage POST">
</p>

<p align="center"><em>Figure F — Écran POST : initialisation du contrôleur Smart Array P410i avant l'accès à l'utilitaire de configuration.</em></p>

<br>

C'est à cette étape qu'il faut appuyer sur `F8` pour ouvrir l'utilitaire de configuration RAID (voir la section suivante).

## 6. Configuration RAID (utilitaire HP Smart Array)

La configuration RAID a été effectuée au démarrage du serveur à l'aide de la touche suivante :

> 🔑 **Touche utilisée : `F8`** — ouvre l'utilitaire de configuration du contrôleur (*Option ROM Configuration for Arrays*) afin de formater et configurer les disques.

### 6.1 Sélection des disques et du niveau RAID

Les trois disques physiques disponibles (SAS 146,8 Go chacun) sont détectés par le contrôleur HP Smart Array P410i. Le niveau **RAID 5** a été sélectionné, offrant une tolérance aux pannes avec parité répartie sur les disques.

<p align="center">
  <img src="images/G.png" width="300" alt="Sélection des disques et RAID 5">
</p>

<p align="center"><em>Figure G — Sélection des disques physiques et du niveau RAID 5 dans l'utilitaire HP Smart Array.</em></p>

<br>

### 6.2 ⚠️ Problème rencontré : déplacement de disque invalide

Lors d'une reconfiguration, l'utilitaire a affiché l'erreur suivante :

> **An invalid drive movement was reported during POST.**
> Modifications to the array configuration following an invalid drive movement will result in loss of old configuration information and contents of the original logical drives.
> Press `<ESC>` for the main menu.

<p align="center">
  <img src="images/H.png" width="300" alt="Erreur : déplacement de disque invalide">
</p>

<p align="center"><em>Figure H — Erreur du contrôleur suite au déplacement ou à l'inversion d'un disque physique entre deux démarrages.</em></p>

<br>

**Cause probable :** un disque a été débranché puis réinséré dans une autre baie, ou l'ordre des disques a changé entre deux démarrages, empêchant le contrôleur de reconnaître la configuration RAID d'origine.

**Résolution :** appuyer sur `ESC` pour revenir au menu principal, vérifier que chaque disque est remis dans sa baie d'origine (Baies 1, 2 et 3), puis recréer ou valider la configuration RAID 5 selon le besoin.

### 6.3 Enregistrement de la configuration

Une fois le RAID 5 sélectionné (et validé sans erreur), le système affiche un résumé du lecteur logique créé — taille totale de **273,4 Go** avec tolérance de panne RAID 5 — avant de demander confirmation.

<p align="center">
  <img src="images/I.png" width="300" alt="Confirmation de la configuration du lecteur logique">
</p>

<p align="center"><em>Figure I — Confirmation de la configuration du lecteur logique (Entrée pour enregistrer, Échap pour annuler).</em></p>

<br>

- `Entrée` (RETURN) → enregistrer la configuration
- `Échap` (ESC) → annuler

---

## 📋 Résumé de la configuration finale

| Composant | Détail |
|---|---|
| RAM | 64 Go (4 x 16 Go) |
| Processeur(s) | 1 x Intel (2,40 GHz, 12 Mo L3) — Proc 2 non fonctionnel |
| Disques durs | 3 x 146,8 Go SAS HDD |
| Configuration RAID | RAID 5 — lecteur logique de 273,4 Go |
| Méthode de configuration RAID | Touche `F8` au démarrage → HP Array Configuration Utility |

## ⚠️ Notes

- Le second processeur (Proc 2) a été testé mais n'a pas été reconnu par le système ; un seul processeur reste installé dans la configuration actuelle.
- Le formatage et la configuration des disques s'effectuent exclusivement via l'utilitaire accessible par `F8` au démarrage du serveur, avant le chargement du système d'exploitation.
- Le déplacement d'un disque entre deux démarrages a provoqué une erreur de déplacement invalide ; replacez toujours chaque disque dans sa baie d'origine pour éviter de perdre la configuration RAID existante.
