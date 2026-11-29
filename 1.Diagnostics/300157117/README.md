# 🔌 Diagnostic d'un serveur HP ProLiant DL360 G6

**Étudiant :** Rayan Lounis  
**Matricule :** 300157117  
**GitHub :** [lounisrayan](https://github.com/lounisrayan)  
**Groupe :** 4  
**Cours :** INF1085 — Administration Linux  

---

## 🎯 Objectif

Le serveur ne démarre pas correctement avec ses deux processeurs. Le but du laboratoire est de :

- 🔍 identifier les composants matériels du serveur ;
- 🧪 trouver la cause de la panne en testant une configuration minimale ;
- 🖥️ vérifier dans le BIOS que les processeurs et la mémoire sont détectés ;
- 💽 préparer le stockage avec le contrôleur RAID avant d'installer Linux.

---

## 🧰 1. Identification du matériel

### Vue intérieure

Le capot est retiré. On voit la carte mère, les deux sockets de processeur (sous les dissipateurs), les rangées de barrettes de mémoire de chaque côté, les ventilateurs à l'avant et les disques retirés de leurs baies.

<img src="images/01-interieur-serveur.jpg" width="45%" alt="Intérieur du serveur">

### Arrière du serveur

À l'arrière se trouvent les **deux blocs d'alimentation redondants** et le port **VGA** (connecteur bleu) relié à l'écran.

<img src="images/02-arriere-alimentation-vga.jpg" width="60%" alt="Arrière du serveur">

### Processeurs et mémoire

Les deux processeurs **Intel Xeon** (socket **LGA1366**) sont retirés avec leurs dissipateurs, à côté d'une barrette de mémoire **DDR3 ECC**.

<img src="images/03-processeurs-ram.jpg" width="45%" alt="Processeurs et RAM">

| Composant | Observation |
|---|---|
| 🖥️ Modèle | HP ProLiant DL360 G6 (format 1U) |
| ⚙️ Processeurs | 2 × Intel Xeon, socket LGA1366 |
| 🧠 Mémoire | Barrettes DDR3 ECC |
| 💽 Contrôleur de disques | HP Smart Array P410i |
| 🔌 Alimentation | 2 blocs redondants |
| 🖼️ Vidéo | Sortie VGA |

---

## 🧪 2. Diagnostic : test avec un seul processeur

Comme le serveur ne démarrait pas avec les deux processeurs, on démarre d'abord en **configuration minimale** : **un seul processeur** dans le socket 1 et la mémoire de ce processeur.

### Écran de démarrage (POST)

Le serveur démarre. Le BIOS affiche :

- `1 Processor(s) detected, 4 total cores enabled, Hyperthreading is enabled`
- `Proc 1: Intel(R) Xeon(R) CPU E5620 @ 2.40GHz`
- `1615-Power Supply Failure or Power Supply Unplugged in Bay 1` → un seul bloc d'alimentation était branché.

<img src="images/04-post-1-processeur.jpg" width="60%" alt="POST avec un processeur">

### BIOS (RBSU)

Dans l'utilitaire **ROM-Based Setup Utility** (touche **F9**), on confirme le modèle et le processeur détecté.

<img src="images/05-rbsu-1-processeur.jpg" width="60%" alt="RBSU un processeur">

➡️ **Conclusion :** le serveur fonctionne avec un seul processeur. Le problème vient donc du **deuxième processeur**, de son **socket** (broches pliées) ou de la **mémoire** placée sur ce processeur.

---

## ✅ 3. Configuration avec deux processeurs

Après correction, les **deux processeurs** sont détectés dans le RBSU :

| Information | Valeur affichée |
|---|---|
| Serveur | HP ProLiant DL360 G6 |
| Numéro de série | MXQ0030BLP |
| BIOS | HP BIOS P64 10/01/2009 |
| Mémoire | **16384 MB** configurés |
| Processeur 1 | Intel 2.53 GHz, 8 Mo de cache L3 |
| Processeur 2 | Intel 2.53 GHz, 8 Mo de cache L3 |

<img src="images/06-rbsu-2-processeurs.jpg" width="60%" alt="RBSU deux processeurs">

L'écran d'information sur la mémoire permet aussi de vérifier quels emplacements de barrettes sont occupés.

<img src="images/07-memoire-detectee.jpg" width="60%" alt="Mémoire détectée">

---

## 💽 4. Contrôleur RAID HP Smart Array P410i

Au démarrage, le contrôleur **Smart Array P410i** (512 Mo de cache) indique `0 Logical Drives` : aucun volume n'est configuré. On entre dans l'utilitaire avec **F8**.

<img src="images/08-smart-array-p410i.jpg" width="60%" alt="Smart Array P410i">

### Menu ORCA (Option ROM Configuration for Arrays)

| Option | Rôle |
|---|---|
| Create Logical Drive | Créer un volume RAID |
| View Logical Drive | Voir les volumes existants |
| Delete Logical Drive | Supprimer un volume |
| Manage License Keys | Gérer les licences du contrôleur |

<img src="images/09-orca-menu.jpg" width="60%" alt="Menu ORCA">

### Suppression de l'ancien volume RAID 5

L'ancien volume **RAID 5 de 273,4 Go** (3 disques physiques) est supprimé avant la nouvelle installation. Le contrôleur avertit que **toutes les données seront perdues** ; on confirme avec **F3**.

<img src="images/10-raid5-suppression.jpg" width="60%" alt="Suppression RAID 5">

> **RAID 5 :** les données et la parité sont réparties sur au moins 3 disques. Le volume supporte la panne d'**un** disque sans perte de données.

---

## 🎮 5. Autre composant observé : carte graphique MXM

Pendant le laboratoire, nous avons aussi examiné une carte graphique **NVIDIA RTX A2000** au format **MXM** (*Mobile PCI Express Module*), un format utilisé dans les ordinateurs portables professionnels.

<img src="images/11-carte-gpu-mxm.jpg" width="35%" alt="Carte GPU MXM">

---

## 🧠 6. Méthode de diagnostic retenue

| Symptôme | Cause probable |
|---|---|
| Écran noir, ventilateurs à fond | Socket 2 ou processeur 2 |
| Voyant rouge du processeur | Processeur défectueux |
| Bips mémoire | Barrette mal placée ou défectueuse |
| Démarre puis s'éteint | Alimentation ou court-circuit du socket |

1. Démarrer avec **un processeur** et un minimum de mémoire.
2. Si le serveur démarre, **déplacer le processeur 2 dans le socket 1** pour le tester seul.
3. S'il fonctionne, le problème vient du **socket 2** (broches pliées) ou de sa mémoire.
4. Sinon, c'est le **processeur 2** qui est défectueux.

## 📝 Conclusion

Ce laboratoire m'a appris à diagnostiquer une panne matérielle **étape par étape**, en partant d'une configuration minimale. J'ai aussi appris à lire les informations du BIOS (processeurs, mémoire, alimentation) et à utiliser le contrôleur RAID pour préparer les disques avant l'installation de Proxmox.
