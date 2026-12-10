# Laboratoire 5 : Introduction au stockage sous Linux et Proxmox VE

## Informations générales

| Information | Détail |
|---|---|
| Établissement | Collège Boréal |
| Cours | INF1085 |
| Étudiant | Nabil Hafsi |
| Numéro étudiant | 300151732 |
| Laboratoire | 5.Storage |
| Serveur Proxmox | server198 |
| Adresse IP Proxmox | 10.7.236.198 |
| Machine virtuelle | ubuntu-300151732 |
| Identifiant VM | 102 |
| Adresse IP Ubuntu | 10.7.236.171 |
| Système d'exploitation | Ubuntu Server 24.04.3 LTS |
| Stockage de destination | nvme-storage |

---

## 1. Introduction

Ce laboratoire porte sur la gestion du stockage sous Linux
et Proxmox Virtual Environment (Proxmox VE).

L'objectif principal consiste à comprendre l'organisation
des disques physiques, des partitions et des volumes logiques,
puis à déplacer le disque d'une machine virtuelle vers
un stockage SSD NVMe.

Le laboratoire a été réalisé sur le serveur Proxmox
`server198`, à l'aide de commandes Linux et d'une connexion
SSH depuis Windows PowerShell.

Les différentes opérations ont été documentées au moyen
de captures d'écran afin de démontrer leur réalisation.

---

## 2. Objectifs du laboratoire

Les objectifs sont les suivants :

1. Identifier les disques physiques présents sur le serveur.
2. Comprendre la structure des partitions Linux.
3. Identifier les volumes physiques (PV).
4. Identifier les groupes de volumes (VG).
5. Identifier les volumes logiques (LV).
6. Comprendre le fonctionnement de LVM-Thin.
7. Vérifier les stockages configurés dans Proxmox VE.
8. Identifier une machine virtuelle et son disque.
9. Déplacer le disque de la VM vers un stockage NVMe.
10. Vérifier la nouvelle configuration.
11. Redémarrer la machine virtuelle.
12. Vérifier le fonctionnement d'Ubuntu avec SSH.

---

## 3. Environnement de travail

### 3.1 Serveur physique

Le laboratoire a été réalisé sur le serveur suivant :

| Caractéristique | Valeur |
|---|---|
| Serveur | server198 |
| Adresse IP | 10.7.236.198 |
| Mémoire RAM | 64 Go |
| Processeur | 16 cœurs |
| Disque système | 273,4 Go |
| Disque NVMe | Environ 1 To |
| Hyperviseur | Proxmox VE |

### 3.2 Machine virtuelle

| Caractéristique | Valeur |
|---|---|
| VM ID | 102 |
| Nom | ubuntu-300151732 |
| Système | Ubuntu Server 24.04.3 LTS |
| Mémoire RAM | 4096 Mo |
| Processeur | 2 cœurs |
| Disque virtuel | 32 Go |
| Adresse IP | 10.7.236.171 |
| Utilisateur Linux | ubuntu |

---

# Partie 1 : Identification du stockage Linux

## 4. Identification des disques physiques

### 4.1 Commande utilisée

La commande suivante permet d'afficher les périphériques
de stockage et leurs partitions :

```bash
lsblk
```

### 4.2 Résultat

Deux disques principaux ont été identifiés :

| Disque | Capacité approximative | Utilisation |
|---|---|---|
| sda | 273,4 Go | Système Proxmox |
| nvme0n1 | 953,9 Go | Stockage NVMe |
| nvme0n1p1 | 953,9 Go | Partition NVMe |

Le disque `sda` contient le système Proxmox.

Le disque `nvme0n1` est un SSD NVMe destiné au stockage
des disques des machines virtuelles.

La partition `nvme0n1p1` est utilisée pour la gestion
du stockage avec LVM.

### 4.3 Capture d'écran

<p align="center">
  <img src="images/01-lsblk.png" width="750" alt="Identification des disques avec lsblk">
</p>

*Figure 1 : Identification des disques physiques et des partitions Linux.*

---

## 5. Vérification des volumes LVM

LVM signifie Logical Volume Manager.

Il permet de gérer les espaces de stockage sous Linux
de manière flexible.

L'architecture LVM comprend trois éléments principaux :

- PV : Physical Volume
- VG : Volume Group
- LV : Logical Volume

### 5.1 Vérification des volumes physiques

Commande :

```bash
pvs
```

Le volume physique correspond à la partition :

```text
/dev/nvme0n1p1
```

Cette partition est utilisée comme espace de stockage
physique par LVM.

### 5.2 Vérification des groupes de volumes

Commande :

```bash
vgs
```

Le groupe de volumes utilisé est :

```text
nvme-vg
```

Ce groupe rassemble l'espace disponible sur
la partition NVMe.

### 5.3 Vérification des volumes logiques

Commande :

```bash
lvs
```

Le volume logique utilisé pour le stockage est :

```text
data
```

Il est configuré comme un Thin Pool.

### 5.4 Résultat

| Élément | Nom |
|---|---|
| Physical Volume | /dev/nvme0n1p1 |
| Volume Group | nvme-vg |
| Thin Pool | data |
| Capacité approximative | 953,63 Go |

Le Thin Pool permet d'allouer dynamiquement
l'espace de stockage aux machines virtuelles.

### 5.5 Capture d'écran

<p align="center">
  <img src="images/02-pvs-vgs-lvs.png" width="750" alt="Vérification des volumes LVM">
</p>

*Figure 2 : Vérification des PV, VG et LV avec les commandes pvs, vgs et lvs.*

---

# Partie 2 : Vérification du stockage Proxmox

## 6. Identification des stockages configurés

### 6.1 Commande utilisée

```bash
pvesm status
```

La commande `pvesm` permet de gérer les stockages
dans Proxmox VE.

### 6.2 Résultat

Trois stockages principaux ont été identifiés :

| Stockage | Type | Utilisation |
|---|---|---|
| local | Directory | ISO, sauvegardes et modèles |
| local-lvm | LVM-Thin | Disques des machines virtuelles |
| nvme-storage | LVM-Thin | Disques des VM sur SSD NVMe |

Le stockage `nvme-storage` est actif et reconnu
par Proxmox.

Il utilise le groupe de volumes `nvme-vg`
et le Thin Pool `data`.

### 6.3 Capture d'écran

<p align="center">
  <img src="images/03-pvesm-status.png" width="750" alt="Vérification des stockages Proxmox">
</p>

*Figure 3 : Vérification des stockages disponibles dans Proxmox VE.*

---

# Partie 3 : Déplacement d'une machine virtuelle

## 7. Identification de la machine virtuelle

La machine virtuelle utilisée dans ce laboratoire
possède l'identifiant `102`.

Commande permettant de lister les machines virtuelles :

```bash
qm list
```

Machine virtuelle concernée :

```text
VM ID : 102
Nom : ubuntu-300151732
```

La VM utilise Ubuntu Server 24.04.3 LTS.

---

## 8. Vérification du disque avant le déplacement

### 8.1 Commande utilisée

```bash
qm config 102
```

Cette commande affiche la configuration
de la machine virtuelle.

### 8.2 Configuration initiale

Le disque principal était configuré sur :

```text
scsi0: local-lvm:vm-102-disk-0,iothread=1,size=32G
```

### 8.3 Analyse

Les informations importantes sont :

- `scsi0` : disque principal de la VM.
- `local-lvm` : stockage initial.
- `vm-102-disk-0` : identifiant du disque.
- `32G` : capacité du disque virtuel.

Le disque de la machine virtuelle était donc
initialement situé sur `local-lvm`.

### 8.4 Capture d'écran

<p align="center">
  <img src="images/05-qm-config-avant.png" width="750" alt="Configuration initiale de la VM">
</p>

*Figure 4 : Configuration du disque de la VM 102 avant le déplacement.*

---

## 9. Arrêt de la machine virtuelle

Avant le déplacement du disque, la machine virtuelle
a été arrêtée proprement.

### 9.1 Vérification de l'état initial

Commande :

```bash
qm status 102
```

Résultat :

```text
status: running
```

La machine virtuelle était en cours d'exécution.

### 9.2 Arrêt de la VM

Commande :

```bash
qm shutdown 102
```

Cette commande demande au système invité
de s'arrêter proprement.

### 9.3 Vérification

Commande :

```bash
qm status 102
```

Résultat :

```text
status: stopped
```

La machine virtuelle a été arrêtée avant
le déplacement de son disque.

### 9.4 Capture d'écran

<p align="center">
  <img src="images/06-qm-shutdown.png" width="750" alt="Arrêt de la machine virtuelle">
</p>

*Figure 5 : Arrêt et vérification de l'état de la VM 102.*

---

## 10. Déplacement du disque vers NVMe

### 10.1 Objectif

L'objectif est de déplacer le disque virtuel
de 32 Go depuis `local-lvm` vers `nvme-storage`.

### 10.2 Commande utilisée

```bash
qm move_disk 102 scsi0 nvme-storage
```

### 10.3 Explication

La commande comprend les paramètres suivants :

| Paramètre | Description |
|---|---|
| qm move_disk | Déplacement d'un disque virtuel |
| 102 | Identifiant de la VM |
| scsi0 | Disque à déplacer |
| nvme-storage | Stockage de destination |

### 10.4 Résultat

Le déplacement du disque s'est terminé
avec une progression de 100 %.

Proxmox a copié le disque virtuel
vers le stockage NVMe.

L'ancien disque a été conservé dans
la configuration comme volume inutilisé.

Message observé :

```text
adding source volume 'local-lvm:vm-102-disk-0' as 'unused0' to config
```

Cette conservation permet de garder l'ancien volume
tant qu'il n'a pas été supprimé manuellement.

### 10.5 Capture d'écran

<p align="center">
  <img src="images/07-qm-move-disk.png" width="750" alt="Déplacement du disque vers NVMe">
</p>

*Figure 6 : Déplacement du disque de la VM 102 vers nvme-storage.*

---

## 11. Vérification de la configuration après déplacement

### 11.1 Commande utilisée

```bash
qm config 102
```

### 11.2 Nouvelle configuration

Le disque principal apparaît maintenant sur :

```text
scsi0: nvme-storage:vm-102-disk-0,iothread=1,size=32G
```

L'ancien disque est conservé :

```text
unused0: local-lvm:vm-102-disk-0
```

### 11.3 Analyse

La configuration confirme que :

1. Le disque principal utilise `nvme-storage`.
2. Le disque virtuel conserve une capacité de 32 Go.
3. La configuration Proxmox a été mise à jour.
4. L'ancien disque est conservé comme volume inutilisé.

### 11.4 Capture d'écran

<p align="center">
  <img src="images/08-qm-config-apres.png" width="750" alt="Configuration après déplacement">
</p>

*Figure 7 : Vérification de la configuration après déplacement du disque.*

---

## 12. Vérification du disque dans le stockage NVMe

### 12.1 Commande utilisée

```bash
pvesm list nvme-storage
```

Cette commande affiche les volumes présents
dans le stockage NVMe.

### 12.2 Résultat

Le volume suivant a été identifié :

```text
nvme-storage:vm-102-disk-0
```

Sa capacité est de :

```text
34359738368 octets
```

Ce qui correspond à 32 Gio.

### 12.3 Analyse

La présence de ce volume confirme
que le disque de la VM 102 est enregistré
dans le stockage `nvme-storage`.

### 12.4 Capture d'écran

<p align="center">
  <img src="images/09-pvesm-list-nvme.png" width="750" alt="Vérification du disque NVMe">
</p>

*Figure 8 : Vérification du disque de la VM dans le stockage NVMe.*

---

# Partie 4 : Vérification du fonctionnement de la VM

## 13. Redémarrage de la machine virtuelle

Après le déplacement du disque, la machine virtuelle
a été redémarrée.

### 13.1 Commande de démarrage

```bash
qm start 102
```

### 13.2 Vérification de l'état

```bash
qm status 102
```

Résultat :

```text
status: running
```

### 13.3 Analyse

Le résultat indique que Proxmox a réussi
à démarrer la machine virtuelle.

Une vérification supplémentaire du système Ubuntu
a ensuite été effectuée pour confirmer
son fonctionnement.

### 13.4 Capture d'écran

<p align="center">
  <img src="images/10-qm-start-status.png" width="750" alt="Redémarrage de la VM">
</p>

*Figure 9 : Redémarrage de la VM 102 après déplacement du disque.*

---

## 14. Connexion SSH depuis Windows PowerShell

### 14.1 Objectif

Vérifier que la machine virtuelle Ubuntu
est accessible à distance après le déplacement
de son disque vers NVMe.

### 14.2 Connexion SSH

Depuis Windows PowerShell :

```powershell
ssh ubuntu@10.7.236.171
```

### 14.3 Résultat

La connexion SSH a été établie avec succès.

Le terminal affiche :

```bash
ubuntu@ubuntu-300151732:~$
```

### 14.4 Analyse

Cette connexion confirme que :

- Ubuntu a démarré correctement.
- Le service SSH fonctionne.
- La machine virtuelle est accessible sur le réseau.
- L'utilisateur `ubuntu` peut ouvrir une session distante.

Le compte `b300151732` utilisé dans le laboratoire
de gestion des utilisateurs Proxmox est distinct
du compte `ubuntu` de la machine virtuelle.

### 14.5 Capture d'écran

<p align="center">
  <img src="images/11-ubuntu-verification.png" width="750" alt="Connexion SSH à Ubuntu">
</p>

*Figure 10 : Connexion SSH réussie à Ubuntu depuis Windows PowerShell.*

---

## 15. Vérification finale du système Ubuntu

Une fois connecté à la machine virtuelle,
plusieurs commandes ont été exécutées.

### 15.1 Vérification du nom de la machine

Commande :

```bash
hostname
```

Résultat :

```text
ubuntu-300151732
```

### 15.2 Vérification de l'utilisateur

Commande :

```bash
whoami
```

Résultat :

```text
ubuntu
```

### 15.3 Vérification des disques

Commande :

```bash
lsblk
```

Résultat principal :

```text
sda                           32G disk
├─sda1                         1M part
├─sda2                         2G part /boot
└─sda3                        30G part
  └─ubuntu--vg-ubuntu--lv     15G lvm  /
```

Le disque virtuel de 32 Go est correctement
reconnu par Ubuntu.

Le système utilise LVM pour gérer
son volume logique racine.

### 15.4 Vérification de l'espace disque

Commande :

```bash
df -h /
```

Résultat :

```text
Filesystem                       Size Used Avail Use% Mounted on
/dev/mapper/ubuntu--vg-ubuntu--lv 15G 5.9G 8.1G 43% /
```

### 15.5 Analyse

Les résultats indiquent :

| Élément | Valeur |
|---|---|
| Disque virtuel | 32 Go |
| Partition /boot | 2 Go |
| Partition LVM | 30 Go |
| Volume logique racine | 15 Go |
| Espace utilisé | 5,9 Go |
| Espace disponible | 8,1 Go |
| Utilisation | 43 % |

La différence entre la capacité du disque virtuel
et celle du volume logique racine provient
de l'organisation des partitions et des volumes LVM.

Le déplacement du disque dans Proxmox
ne modifie pas automatiquement la taille
des volumes logiques à l'intérieur d'Ubuntu.

### 15.6 Capture d'écran

<p align="center">
  <img src="images/12-verification-disque-ubuntu.png" width="750" alt="Vérification finale du disque Ubuntu">
</p>

*Figure 11 : Vérification du système Ubuntu, du disque virtuel et de l'espace disponible.*

---

# Partie 5 : Analyse et conclusion

## 16. Comparaison avant et après le déplacement

| Élément | Avant | Après |
|---|---|---|
| VM ID | 102 | 102 |
| Nom | ubuntu-300151732 | ubuntu-300151732 |
| Stockage principal | local-lvm | nvme-storage |
| Disque | scsi0 | scsi0 |
| Capacité | 32 Go | 32 Go |
| Système | Ubuntu Server | Ubuntu Server |
| Démarrage | Fonctionnel | Fonctionnel |
| Connexion SSH | Disponible | Vérifiée |

Le déplacement a permis de modifier
l'emplacement physique du disque virtuel
sans réinstaller le système d'exploitation.

---

## 17. Avantages du stockage NVMe

Les disques SSD NVMe utilisent l'interface PCI Express.

Ils offrent généralement :

- Une faible latence.
- Des débits de lecture et d'écriture élevés.
- De bonnes performances pour les accès aléatoires.
- Une meilleure réactivité des charges de travail
  nécessitant de nombreuses opérations disque.

Ces caractéristiques rendent le stockage NVMe
particulièrement adapté à l'hébergement
des machines virtuelles.

Toutefois, aucune mesure comparative de performance
n'a été réalisée dans ce laboratoire.

L'amélioration des performances constitue donc
un avantage théorique attendu et non un résultat
mesuré pendant les manipulations.

---

## 18. Difficultés rencontrées

### 18.1 Connexion SSH

Une difficulté a été rencontrée lors de la connexion
SSH avec l'utilisateur `b300151732`.

La commande initialement utilisée était :

```powershell
ssh b300151732@10.7.236.171
```

Le serveur a refusé l'authentification.

Après vérification, le compte `b300151732`
n'était pas présent dans la machine virtuelle Ubuntu.

La connexion a finalement été réalisée
avec le compte Linux existant :

```powershell
ssh ubuntu@10.7.236.171
```

Cette opération a permis de poursuivre
les vérifications du laboratoire.

### 18.2 Agent QEMU

La commande suivante a également été testée :

```bash
qm guest cmd 102 network-get-interfaces
```

Résultat :

```text
No QEMU guest agent configured
```

L'agent QEMU n'était pas configuré pour cette VM.

La connexion SSH a permis d'accéder directement
au système Ubuntu sans dépendre de cet agent.

### 18.3 Conservation de l'ancien disque

Après le déplacement, Proxmox a conservé
l'ancien disque sous l'identifiant `unused0`.

Ce disque n'a pas été supprimé pendant
le laboratoire afin de préserver les données
et de permettre une vérification complète
du fonctionnement de la VM.

---

## 19. Résultats obtenus

Les opérations suivantes ont été réalisées :

| Vérification | Résultat |
|---|---|
| Identification des disques | Réussie |
| Vérification des PV | Réussie |
| Vérification des VG | Réussie |
| Vérification des LV | Réussie |
| Vérification du stockage NVMe | Réussie |
| Identification de la VM 102 | Réussie |
| Vérification du stockage initial | Réussie |
| Arrêt de la VM | Réussi |
| Déplacement du disque | Réussi |
| Vérification de la configuration | Réussie |
| Vérification du volume NVMe | Réussie |
| Redémarrage de la VM | Réussi |
| Connexion SSH | Réussie |
| Vérification des disques Ubuntu | Réussie |
| Vérification de l'espace disque | Réussie |

---

## 20. Conclusion

Ce laboratoire a permis de mettre en pratique
les principes fondamentaux du stockage
sous Linux et Proxmox VE.

Dans un premier temps, les disques physiques
et les volumes LVM ont été identifiés
à l'aide des commandes Linux.

Ensuite, les différents stockages configurés
dans Proxmox ont été vérifiés, notamment
le stockage LVM-Thin `nvme-storage`.

Le disque virtuel de 32 Go de la machine
`ubuntu-300151732`, identifiée par le numéro 102,
a été déplacé avec succès depuis `local-lvm`
vers `nvme-storage`.

La nouvelle configuration a été confirmée
avec les commandes `qm config` et `pvesm list`.

Enfin, la machine virtuelle a été redémarrée
et une connexion SSH a été établie
depuis Windows PowerShell.

Les commandes `hostname`, `whoami`, `lsblk`
et `df -h /` ont permis de confirmer
le bon fonctionnement du système Ubuntu.

Le laboratoire a donc atteint son objectif principal :
déplacer le disque d'une machine virtuelle
vers un stockage NVMe tout en conservant
un système d'exploitation fonctionnel.

---

## 21. Références

- Documentation officielle de Proxmox VE :
  https://pve.proxmox.com/pve-docs/

- Documentation Ubuntu :
  https://ubuntu.com/server/docs

- Documentation Linux LVM :
  https://man7.org/linux/man-pages/man8/lvm.8.html

---

**Collège Boréal**

**Cours : INF1085**

**Étudiant : Nabil Hafsi**

**Numéro étudiant : 300151732**

**Laboratoire : 5.Storage**