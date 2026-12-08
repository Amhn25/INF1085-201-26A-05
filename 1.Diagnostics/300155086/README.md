
# 🔌 INF1085 — Diagnostics

**Tarek Akli** · 🆔 300155086 · :octocat: [@ynsakliii](https://github.com/ynsakliii)

Collège Boréal — Toronto · Automne 2026

## 📑 Table des matières

- [🎯 Objectif du laboratoire](#objectif)
- [🖥️ Présentation du serveur](#serveur)
- [⚙️ Processeurs](#cpu)
- [🧠 Mémoire vive](#ram)
- [💾 Disques durs](#disques)
- [🔍 Démarrage POST](#post)
- [🛠️ Configuration du BIOS](#bios)
- [📀 Configuration RAID](#raid)
- [🔧 Diagnostic matériel](#diagnostic)
- [📋 Résumé technique](#resume)
- [💡 Ce que j'ai appris](#apprentissage)

---

<a id="objectif"></a>

## 🎯 Objectif du laboratoire

Ce laboratoire permet de découvrir les composants internes
d'un serveur physique HP ProLiant, de comprendre leur
fonctionnement et d'apprendre à identifier les problèmes
matériels avant l'installation de Linux.

<a id="serveur"></a>

## 🖥️ Présentation du serveur

Un serveur HP ProLiant au format rack 1U contient
plusieurs composants essentiels :

- Une carte mère.
- Deux emplacements pour processeurs.
- Des emplacements pour la mémoire RAM.
- Des ventilateurs de refroidissement.
- Un contrôleur RAID.
- Des baies pour les disques durs.
- Des blocs d'alimentation redondants.

<p align="center">
  <img src="images/d1.jpg" width="650">
</p>

<a id="cpu"></a>

## ⚙️ Processeurs (CPU)

Le processeur est responsable de l'exécution des
instructions et du traitement des données.

Lors du démontage, il est important de manipuler
les processeurs avec précaution afin de ne pas
endommager les broches du socket.

<p align="center">
  <img src="images/d2.jpg" width="420">
  <img src="images/d3.jpg" width="420">
</p>

### Dissipateur thermique

Le dissipateur thermique permet d'évacuer la chaleur
produite par le processeur.

La pâte thermique améliore le transfert de chaleur
entre le processeur et le dissipateur.

<p align="center">
  <img src="images/d4.jpg" width="650">
</p>

<a id="ram"></a>

## 🧠 Mémoire vive (RAM)

La mémoire RAM permet de stocker temporairement
les données utilisées par le système.

La mémoire ECC permet de détecter et de corriger
certaines erreurs de mémoire.

L'installation des barrettes doit respecter l'ordre
des emplacements indiqué par le constructeur.

<p align="center">
  <img src="images/d5.jpg" width="650">
</p>

<a id="disques"></a>

## 💾 Disques durs

Les serveurs utilisent notamment des disques SAS,
adaptés aux environnements professionnels.

La technologie Hot-Plug permet de remplacer certains
disques sans arrêter le serveur, lorsque la
configuration matérielle le permet.

<p align="center">
  <img src="images/d6.jpg" width="650">
</p>

<a id="post"></a>

## 🔍 Démarrage POST

Le POST (Power-On Self-Test) est un ensemble de
vérifications effectuées lors du démarrage du serveur.

Il permet de vérifier :

- Les processeurs.
- La mémoire vive.
- Les composants matériels.
- Les éventuelles erreurs de démarrage.

<p align="center">
  <img src="images/d7.jpg" width="650">
</p>

<a id="bios"></a>

## 🛠️ Configuration du BIOS

Pour accéder au BIOS RBSU du serveur HP, il faut
appuyer sur la touche `F9` pendant le démarrage.

Le BIOS permet notamment de :

- Vérifier les informations matérielles.
- Modifier l'ordre de démarrage.
- Configurer la date et l'heure.
- Gérer les paramètres d'alimentation.
- Configurer les options de sécurité.

<p align="center">
  <img src="images/d8.jpg" width="650">
</p>

<a id="raid"></a>

## 📀 Configuration RAID

Le contrôleur HP Smart Array P410i permet de
regrouper plusieurs disques physiques dans un
disque logique.

### Les différents niveaux de RAID

| RAID | Disques min. | Fonctionnement |
|---|---|---|
| RAID 0 | 2 | Amélioration des performances |
| RAID 1 | 2 | Copie des données en miroir |
| RAID 5 | 3 | Répartition avec parité |
| RAID 10 | 4 | Miroir et répartition |

### Étapes de configuration

1. Démarrer le serveur.
2. Appuyer sur `F8`.
3. Accéder à l'utilitaire ORCA.
4. Sélectionner Create Logical Drive.
5. Choisir les disques physiques.
6. Sélectionner le niveau RAID.
7. Sauvegarder la configuration.

<p align="center">
  <img src="images/d9.jpg" width="750">
</p>

Le message **Configuration saved** confirme
l'enregistrement de la configuration RAID.

<a id="diagnostic"></a>

## 🔧 Diagnostic matériel

Le diagnostic consiste à identifier progressivement
l'origine d'une panne matérielle.

| Symptôme | Cause possible |
|---|---|
| Écran noir | Processeur ou socket défectueux |
| Voyant CPU rouge | Problème de processeur |
| Bips au démarrage | Problème de mémoire RAM |
| Arrêt automatique | Alimentation ou surchauffe |
| Disque non détecté | Disque ou contrôleur RAID |

### Méthode de diagnostic

1. Vérifier les branchements électriques.
2. Vérifier les processeurs.
3. Tester les barrettes de mémoire.
4. Vérifier les disques durs.
5. Observer les voyants de diagnostic.
6. Vérifier les messages du POST.

<a id="resume"></a>

## 📋 Résumé technique

| Composant | Description |
|---|---|
| Serveur | HP ProLiant |
| Format | Rack 1U |
| Processeur | Intel Xeon |
| Mémoire | DDR3 ECC |
| Stockage | Disques SAS |
| Contrôleur RAID | HP Smart Array P410i |
| Utilitaire RAID | ORCA 8.30.02.00 |
| Alimentation | Redondante |
| Système cible | Linux |

<a id="apprentissage"></a>

## 💡 Ce que j'ai appris

- Identifier les composants internes d'un serveur.
- Comprendre le fonctionnement des processeurs.
- Installer correctement la mémoire vive.
- Comprendre le fonctionnement des disques SAS.
- Interpréter les informations du POST.
- Naviguer dans le BIOS.
- Configurer un contrôleur RAID.
- Identifier les causes possibles d'une panne matérielle.

---

<p align="center">
  <strong>Tarek Akli — 300155086</strong><br>
  Techniques des systèmes informatiques<br>
  Collège Boréal — Toronto<br>
  INF1085 — Administration Linux · Automne 2026
</p>
