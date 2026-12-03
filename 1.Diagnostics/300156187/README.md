# 🖥️ Démontage du serveur — HP ProLiant DL360 G6

**Étudiant :** Idir Islam Chili (300156187)
**Cours :** INF1085 — Administration Linux

Documentation de l'assemblage matériel et de la configuration RAID pour un serveur HP ProLiant DL360 G6.

## 📑 Table des matières

- [Informations système](#-informations-système)

- [1. Aperçu de l'assemblage](#1-aperçu-de-lassemblage)

- [2. Installation de la RAM](#2-installation-de-la-ram)

- [3. Installation du processeur (CPU)](#3-installation-du-processeur-cpu)

- [5. Séquence de démarrage (POST)](#5-séquence-de-démarrage-post)

- [6. Configuration RAID](#6-configuration-raid-utilitaire-hp-smart-array)

- [Résumé de la configuration finale](#-résumé-de-la-configuration-finale)

- [Notes](#️-notes)

---

## ℹ️ Informations système

| Champ                     | Valeur               |
| :------------------------ | :------------------- |
| **Modèle**                | HP ProLiant DL360 G6 |
| **Numéro de série (S/N)** | MXQ9410AFZ           |
| **ID Produit**            | 519566-005           |
| **Version du BIOS**       | P64, 05/05/2011      |

---

## 1. Aperçu de l'assemblage

Le serveur a été ouvert sur l'établi pour installer et vérifier ses composants internes (RAM, CPU, disques) avant d'être remonté dans le rack.

<div align="center">

  <img src="images/IMG_4290.jpeg" alt="Figure 1" width="80%">

  <p><em>Figure 1 — Serveur ouvert sur l'établi, moniteur, clavier et souris connectés directement pour la configuration.</em></p>

</div>

---

## 2. Installation de la RAM

La mémoire détectée par le système est de 4 Go (4096 Mo), comme l'indiquent l'écran POST et l'utilitaire RBSU. Elle est installée dans les emplacements DIMM de la carte mère.

<div align="center">

  <img src="images/figure2.jpg" alt="Figure 2" width="80%">

  <p><em>Figure 2 — Installation des barrettes de RAM sur la carte mère.</em></p>

</div>

---

## 3. Installation du processeur (CPU)

Le serveur dispose de deux sockets CPU (Proc 1 et Proc 2). Un seul processeur a pu être installé et configuré avec succès.

- ✅ **Proc 1 :** installé et opérationnel (Intel Xeon E5540, 2,53 GHz, cache L3 de 8 Mo)

- ❌ **Proc 2 :** une tentative d'installation a été effectuée, mais il n'a pas été reconnu par le système (Non installé) — non utilisé dans la configuration finale.

<div align="center">

  <img src="images/figure3.jpg" alt="Figure 3" width="80%">

  <p><em>Figure 3 — Tentative d'installation du second processeur (socket ouvert, CPU mis de côté).</em></p>

</div>

<div align="center">

  <img src="images/figure4.jpg" alt="Figure 4" width="80%">

  <p><em>Figure 4 — Utilitaire de configuration RBSU confirmant l'état du CPU : Proc 2 = <code>Not Installed</code>.</em></p>

</div>

---

## 4. Installation des disques durs

Trois disques durs SAS de 146,8 Go chacun ont été installés dans les baies de disques du serveur (Baie 1, Baie 2 et Baie 3, Port 1I, Boîtier 1).

<div align="center">

  <img src="images/figure5.jpg" alt="Figure 5" width="80%">

  <p><em>Figure 5 — Châssis du serveur ouvert, montrant les emplacements des baies de disques.</em></p>

</div>

---

## 5. Séquence de démarrage (POST)

Au démarrage, le serveur exécute sa séquence POST (Power-On Self-Test) : initialisation du contrôleur SATA, de la carte réseau Broadcom NetXtreme II, du module iLO 2 (Integrated Lights-Out), puis du contrôleur Smart Array P410i.

<div align="center">

  <img src="images/figure6.jpg" alt="Figure 6" width="80%">

  <p><em>Figure 6 — Écran POST : initialisation du contrôleur Smart Array P410i avant d'entrer dans l'utilitaire de configuration.</em></p>

</div>

C'est à ce moment précis qu'il faut appuyer sur **F8** pour accéder à l'utilitaire de configuration RAID (voir la section suivante).

---

## 6. Configuration RAID (Utilitaire HP Smart Array)

La configuration RAID a été effectuée au démarrage du serveur en utilisant la touche suivante :

- 🔑 **Touche utilisée :** **F8** — ouvre l'utilitaire de configuration du contrôleur (_Option ROM Configuration for Arrays_) pour formater et configurer les disques.

### 6.1 Sélection des disques et niveau RAID

Les trois disques physiques disponibles (146,8 Go SAS HDD chacun) sont détectés par le contrôleur HP Smart Array P410i. Le **RAID 5** a été sélectionné, offrant une tolérance aux pannes avec parité répartie sur les disques.

<div align="center">

  <img src="images/figure7.jpg" alt="Figure 7" width="60%">

  <p><em>Figure 7 — Sélection des disques physiques et du RAID 5.</em></p>

</div>

### 6.2 ⚠️ Problème rencontré : Mouvement de disque invalide

Lors d'une reconfig, l'utilitaire a affiché l'erreur suivante :

> _An invalid drive movement was reported during POST. Modifications to the array configuration following an invalid drive movement will result in loss of old configuration information and contents of the original logical drives. Press <ESC> for the main menu._

- **Cause probable :** un disque a été débranché, réinséré dans une autre baie, ou l'ordre des disques a changé entre deux démarrages, empêchant le contrôleur de faire correspondre la configuration RAID d'origine.

- **Résolution :** appuyer sur `ESC` pour revenir au menu principal, s'assurer que chaque disque est replacé dans sa baie d'origine (Baie 1, 2, 3), puis recréer ou valider la configuration RAID 5 si nécessaire.

### 6.3 Enregistrement de la configuration

Une fois le RAID 5 sélectionné (et validé sans erreur), le système affiche un résumé du lecteur logique créé — une taille totale de 273,4 Go avec la tolérance aux pannes RAID 5 — avant de demander confirmation.

<div align="center">

  <img src="images/figure9.jpg" alt="Figure 9" width="60%">

  <p><em>Figure 9 — Confirmation de la configuration (F8 pour enregistrer, Échap pour annuler).</em></p>

</div>

- **F8 :** enregistre la configuration

- **Échap (ESC) :** annule

---

## 📋 Résumé de la configuration finale

| Composant                         | Détail                                                                  |
| :-------------------------------- | :---------------------------------------------------------------------- |
| **RAM**                           | 4 Go (4096 Mo)                                                          |
| **Processeur(s)**                 | 1 x Intel Xeon E5540 (2,53 GHz, cache L3 8 Mo) — Proc 2 non fonctionnel |
| **Disques durs**                  | 3 x 146,8 Go SAS HDD                                                    |
| **Configuration RAID**            | RAID 5 — Lecteur logique de 273,4 Go                                    |
| **Méthode de configuration RAID** | Touche `F8` au démarrage → Utilitaire de configuration HP Array         |

---

## ⚠️ Notes

- Le second processeur (Proc 2) a été testé mais n'a pas été reconnu par le système ; un seul processeur reste installé dans la configuration actuelle.

- Le formatage et la configuration des disques s'effectuent exclusivement via l'utilitaire accessible via `F8` au démarrage du serveur, avant le chargement du système d'exploitation.

- Le déplacement d'un disque entre deux démarrages a déclenché une erreur de « mouvement de disque invalide » — veillez toujours à remettre chaque disque dans sa baie d'origine pour éviter de perdre la configuration RAID existante.

© 2026 Idir Islam Chili — Tous droits réservés
