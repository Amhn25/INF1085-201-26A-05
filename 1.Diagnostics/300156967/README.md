# Malika Haddadi — 300156967

# 🖥️ Montage et configuration RAID — HP ProLiant DL360 G6

![Statut](https://img.shields.io/badge/statut-op%C3%A9rationnel-brightgreen)
![RAID](https://img.shields.io/badge/RAID-5-blue)
![RAM](https://img.shields.io/badge/RAM-64%20Go-lightgrey)

Compte rendu technique de l'assemblage matériel et de la configuration du stockage RAID sur un serveur rack **HP ProLiant DL360 G6**, préparé par **Malika Haddadi**.

## 📑 Sommaire

- [Fiche système](#️-fiche-système)
- [1. Mise en place sur l'établi](#1-mise-en-place-sur-létabli)
- [2. Mémoire vive (RAM)](#2-mémoire-vive-ram)
- [3. Processeurs (CPU)](#3-processeurs-cpu)
- [4. Stockage physique (SAS)](#4-stockage-physique-sas)
- [5. Démarrage et autotest (POST)](#5-démarrage-et-autotest-post)
- [6. Paramétrage RAID (HP Smart Array)](#6-paramétrage-raid-hp-smart-array)
- [Bilan matériel](#-bilan-matériel)
- [Points d'attention](#️-points-dattention)

## ℹ️ Fiche système

| Paramètre | Détail |
|---|---|
| Réalisé par | Malika Haddadi |
| Châssis | HP ProLiant DL360 G6 |
| Numéro de série (S/N) | `MXQ01105H4` |
| Identifiant produit | `470065-152` |
| BIOS | P64 (03/01/2010) |
| Contrôleur de stockage | HP Smart Array P410i (emplacement 0) |

---

## 1. Mise en place sur l'établi

Avant l'intégration en baie, le serveur a été installé sur l'établi et ouvert afin d'équiper les composants internes et brancher directement l'affichage, le clavier et la souris pour les tests.

<p align="center">
  <img src="images/A.png" width="300" alt="Serveur ouvert sur l'établi">
</p>

<p align="center"><em>Figure A — Serveur ouvert sur l'établi, écran, clavier et souris branchés directement pour la configuration.</em></p>

<br>

## 2. Mémoire vive (RAM)

Quatre barrettes de **16 Go** ont été posées sur les connecteurs DIMM de la carte mère, portant la mémoire totale du serveur à **64 Go**.

<p align="center">
  <img src="images/B.png" width="300" alt="Installation des barrettes de RAM">
</p>

<p align="center"><em>Figure B — Installation des barrettes de mémoire vive sur la carte mère.</em></p>

<br>

## 3. Processeurs (CPU)

Bien que la carte mère comporte deux emplacements processeur (`Proc 1` et `Proc 2`), un seul processeur a été retenu pour le fonctionnement final :

- ✅ **Proc 1** : opérationnel (Intel, 2,40 GHz, 12 Mo de cache L3)
- ❌ **Proc 2** : testé mais non détecté par le système (`Not Installed`) — laissé hors service dans la configuration finale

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

## 4. Stockage physique (SAS)

Trois disques durs SAS d'une capacité unitaire de **146,8 Go** ont été insérés dans les baies avant (`Bay 1`, `Bay 2` et `Bay 3`, raccordés sur `Port 1I`, `Box 1`).

<p align="center">
  <img src="images/E.png" width="300" alt="Châssis ouvert avec les baies de disques">
</p>

<p align="center"><em>Figure E — Châssis du serveur ouvert montrant les emplacements des baies de disques (Bay 1 à 3).</em></p>

<br>

## 5. Démarrage et autotest (POST)

À la mise sous tension, le serveur effectue son autotest POST (*Power-On Self-Test*) : initialisation du contrôleur SATA, de l'interface réseau Broadcom NetXtreme II et du contrôleur de gestion à distance **iLO 2**, suivie de l'initialisation du contrôleur **Smart Array P410i**.

<p align="center">
  <img src="images/F.png" width="300" alt="Séquence de démarrage POST">
</p>

<p align="center"><em>Figure F — Écran POST : initialisation du contrôleur Smart Array P410i avant l'accès à l'utilitaire de configuration.</em></p>

<br>

Il faut presser la touche `F8` à ce moment précis pour ouvrir l'outil de gestion des matrices RAID.

## 6. Paramétrage RAID (HP Smart Array)

La création de la grappe de disques s'effectue directement au démarrage via le raccourci suivant :

> 🔑 **Raccourci : `F8`** — lance l'utilitaire *Option ROM Configuration for Arrays* pour préparer et configurer les disques.

### 6.1 Choix des disques et du niveau RAID

Les trois disques SAS de 146,8 Go étant reconnus par le contrôleur HP Smart Array P410i, le mode **RAID 5** a été retenu afin d'assurer la redondance des données grâce à la parité répartie.

<p align="center">
  <img src="images/G.png" width="300" alt="Sélection des disques et RAID 5">
</p>

<p align="center"><em>Figure G — Sélection des disques physiques et du niveau RAID 5 dans l'utilitaire HP Smart Array.</em></p>

<br>

### 6.2 ⚠️ Incident : déplacement de disque invalide

Lors d'une opération de reconfiguration, le contrôleur a signalé l'alerte suivante :

> **An invalid drive movement was reported during POST.**
> Modifications to the array configuration following an invalid drive movement will result in loss of old configuration information and contents of the original logical drives.
> Press `<ESC>` for the main menu.

<p align="center">
  <img src="images/H.png" width="300" alt="Erreur : déplacement de disque invalide">
</p>

<p align="center"><em>Figure H — Erreur du contrôleur suite au déplacement ou à l'inversion d'un disque physique entre deux démarrages.</em></p>

<br>

**Origine probable :** l'un des disques a été retiré puis replacé dans un autre tiroir, ou l'ordre des baies a été modifié entre deux démarrages, empêchant le contrôleur de retrouver la topologie d'origine.

**Marche à suivre :** revenir au menu principal avec `ESC`, s'assurer que chaque disque occupe bien sa baie initiale (`Bay 1`, `Bay 2`, `Bay 3`), puis valider ou recréer le volume RAID 5.

### 6.3 Validation de la grappe logique

Une fois le RAID 5 défini sans anomalie, l'utilitaire présente le volume logique obtenu — offrant **273,4 Go** utiles avec tolérance de panne — et demande confirmation avant écriture.

<p align="center">
  <img src="images/I.png" width="300" alt="Confirmation de la configuration du lecteur logique">
</p>

<p align="center"><em>Figure I — Confirmation de la configuration du lecteur logique (Entrée pour enregistrer, Échap pour annuler).</em></p>

<br>

- `Entrée` (RETURN) → valider et enregistrer la configuration
- `Échap` (ESC) → abandonner la modification

---

## 📋 Bilan matériel

| Élément | Spécification |
|---|---|
| Mémoire vive | 64 Go (4 x 16 Go) |
| Processeurs | 1 x Intel (2,40 GHz, 12 Mo L3) — Proc 2 non détecté |
| Disques physiques | 3 x 146,8 Go SAS |
| Volume RAID | RAID 5 — 273,4 Go |
| Accès configuration RAID | Touche `F8` au POST → HP Array Configuration Utility |

## ⚠️ Points d'attention

- Le second processeur (`Proc 2`) n'a pas été pris en charge lors des tests ; le serveur tourne avec un seul processeur installé.
- La gestion du RAID se fait avant le démarrage de l'OS via la touche `F8` pendant l'initialisation du contrôleur.
- Évitez d'intervertir les disques entre les baies d'un démarrage à l'autre afin de ne pas déclencher l'erreur de déplacement invalide ni compromettre la grappe.
