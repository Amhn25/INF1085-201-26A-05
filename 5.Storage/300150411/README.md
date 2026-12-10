> **Vérification réelle dans Proxmox (10 décembre 2026) :** la VM personnelle est `104 (bourhane)`; son disque principal est `scsi0`, actuellement `local-lvm:vm-104-disk-0` (32 Go). Le stockage `nvme-storage` est actif, de type LVM-Thin, avec une capacité affichée d’environ 1,02 To et 12 % d’utilisation. La migration n’a pas encore été effectuée.

> **État au 10 décembre 2026 :** la partie pratique n’est pas encore confirmée. Les commandes et résultats ci-dessous décrivent une procédure; ils ne prouvent pas que le déplacement a été effectué. Les captures restent à ajouter après les vérifications réelles.

> **Sécurité :** ne supprime pas l’ancien disque et ne reformate aucun disque de l’hôte. Vérifie le VMID, le disque source et le stockage cible avec le professeur avant toute opération.


# 5.Storage - Stockage Proxmox

**Nom :** Bourhane Kessouri  
**Matricule :** 300150411  
**Cours :** INF1085 - Administration Linux  


## 🎯 Objectif

L'objectif de ce laboratoire est de comprendre le fonctionnement du stockage sous Linux et Proxmox VE.

Dans la partie pratique, je dois examiner les stockages disponibles sur le serveur Proxmox, identifier le disque NVMe et comprendre l'organisation des volumes avec LVM et LVM-Thin.

Je dois également déplacer le disque de ma machine virtuelle du stockage local-lvm vers le stockage NVMe `nvme-storage`, puis vérifier que la machine virtuelle fonctionne correctement après la migration.

## 💽 Vérification du stockage Proxmox

Pour commencer, j'ai prévu d'afficher les stockages disponibles sur le serveur avec la commande :

```bash
pvesm status
```

Cette commande permet de voir les différents stockages configurés dans Proxmox, leur type, leur capacité et l'espace disponible.

Les stockages à vérifier sont :

- `local` : stockage local pour les fichiers et les images ISO.
- `local-lvm` : stockage utilisé pour les disques des machines virtuelles.
- `nvme-storage` : stockage NVMe configuré avec LVM-Thin.

Le stockage `nvme-storage` doit être de type `lvmthin`.

## 🔍 Identification de la machine virtuelle

J'ai prévu d'utiliser la commande suivante pour afficher les machines virtuelles présentes sur le serveur :

```bash
qm list
```

Cette commande permet d'identifier ma machine virtuelle grâce à son numéro VMID, son nom, sa mémoire et son état.

Après avoir identifié ma VM, je dois noter son numéro avant de continuer.

## 📦 Vérification du disque avant la migration

Pour afficher la configuration de ma machine virtuelle, j'utiliserai :

```bash
qm config VMID
```

Cette commande permet de voir les disques associés à la VM et le stockage utilisé.

Le disque principal peut apparaître sous cette forme :

```text
scsi0: local-lvm:vm-VMID-disk-0
```

Cela signifie que le disque principal est actuellement enregistré dans le stockage `local-lvm`.

## ⏹️ Arrêt de la machine virtuelle

Avant de déplacer le disque, il est nécessaire d'arrêter correctement la machine virtuelle.

J'utiliserai les commandes suivantes :

```bash
qm shutdown VMID
qm status VMID
```

La commande `qm status` permet de vérifier l'état de la machine virtuelle.

Le résultat attendu est :

```text
status: stopped
```

## 🚀 Migration vers le stockage NVMe

Après avoir confirmé le VMID et le nom du disque principal, je pourrai lancer la migration avec :

```bash
qm move_disk VMID scsi0 nvme-storage
```

Cette commande permet de copier le disque de la machine virtuelle depuis `local-lvm` vers `nvme-storage`.

Après la fin de la copie, je vérifierai la nouvelle configuration :

```bash
qm config VMID
```

Le résultat attendu est un disque principal qui commence par :

```text
scsi0: nvme-storage:
```

Cela confirme que le disque actif utilise maintenant le stockage NVMe.

## 📋 Vérification dans nvme-storage

Pour vérifier que le disque a bien été transféré, j'utiliserai :

```bash
pvesm list nvme-storage
```

Cette commande affiche les volumes présents dans le stockage NVMe.

Je dois retrouver le disque correspondant à ma machine virtuelle dans les résultats.

## 🗑️ Vérification de l'ancien disque

Après une migration, l'ancien disque peut apparaître dans la configuration comme disque inutilisé, par exemple :

```text
unused0: local-lvm:vm-VMID-disk-0
```

Je dois d'abord vérifier que le nouveau disque fonctionne correctement et que je dispose d'une sauvegarde avant toute suppression.

Ne supprime pas l'ancienne copie. Conserve-la jusqu'à ce que le disque NVMe ait été vérifié et que le professeur ait confirmé que tu peux la retirer.

```bash
Ne pas supprimer l’ancien disque dans ce labo; le conserver jusqu’à validation explicite du professeur.
```

Ne supprime pas cette copie pendant le laboratoire. Garde-la jusqu’à ce que la VM ait démarré sur nvme-storage et que le professeur ait confirmé que tu peux la retirer. l'espace occupé sur `local-lvm`. 

## 🧱 Vérification LVM

### Physical Volume (PV)

Pour afficher les volumes physiques, j'utiliserai :

```bash
pvs
```

Un PV représente un périphérique ou une partition physique utilisé par LVM.

### Volume Group (VG)

Pour afficher les groupes de volumes :

```bash
vgs
```

Un VG regroupe un ou plusieurs PV et fournit un espace de stockage qui peut être utilisé pour créer des volumes logiques.

### Logical Volumes et Thin Pool

Pour afficher les volumes logiques :

```bash
lvs
```

Cette commande permet de vérifier le Thin Pool `data` et les volumes logiques utilisés par les machines virtuelles.

Le stockage NVMe doit être associé au groupe de volumes `nvme-vg` si cette configuration est celle du laboratoire.

## 🔎 Vérification finale des disques

Pour examiner les disques physiques, les partitions et les systèmes de fichiers, j'utiliserai :

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
```

Cette commande permet de distinguer le disque principal et le disque NVMe.

Pour identifier les systèmes de fichiers et les UUID :

```bash
blkid
```

Ces commandes permettent de mieux comprendre l'organisation des disques sous Linux.

## 🧪 Questions de réflexion

**1. Quelle est la différence entre un HDD, un SSD SATA et un SSD NVMe ?**

Un HDD utilise des plateaux mécaniques pour lire et écrire les données. Il est généralement plus lent.

Un SSD SATA utilise de la mémoire flash et une connexion SATA. Il est plus rapide qu'un HDD.

Un SSD NVMe utilise également de la mémoire flash, mais communique avec l'ordinateur par PCIe. Il offre généralement un débit supérieur et une latence plus faible.

**2. Quel est le rôle d'une partition ?**

Une partition permet de diviser un disque physique en plusieurs espaces indépendants. Chaque partition peut être utilisée pour un système de fichiers ou un usage différent.

**3. À quoi sert un système de fichiers ?**

Un système de fichiers permet d'organiser les données sur un disque. Il gère les fichiers, les dossiers, les noms et l'emplacement des données.

**4. Que signifient PV, VG et LV ?**

- PV : Physical Volume, volume physique utilisé par LVM.
- VG : Volume Group, groupe qui rassemble un ou plusieurs volumes physiques.
- LV : Logical Volume, volume logique créé à partir de l'espace disponible dans un groupe de volumes.

Ces trois éléments permettent de gérer le stockage de manière flexible avec LVM.

**5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?**

LVM-Thin permet d'allouer l'espace de stockage progressivement, selon les besoins des machines virtuelles. Il permet également de créer des instantanés et d'utiliser plus efficacement l'espace disponible.

Il faut cependant surveiller l'utilisation du Thin Pool pour éviter qu'il arrive à saturation.

**6. Quelle commande permet d'afficher les stockages configurés dans Proxmox ?**

La commande est :

```bash
pvesm status
```

Elle affiche les stockages disponibles, leur type, leur capacité et leur espace utilisé.

**7. Quel est l'avantage d'utiliser un NVMe pour les machines virtuelles ?**

Un NVMe offre une vitesse de lecture et d'écriture élevée ainsi qu'une faible latence. Il permet d'améliorer les performances des machines virtuelles, surtout lorsque plusieurs machines utilisent le stockage en même temps.

## 🧠 Résumé de la migration

**Avant la migration :**

```text
local-lvm
   |
   └── Machine virtuelle
       |
       └── Disque principal scsi0
```

**Après la migration :**

```text
nvme-storage
   |
   └── Machine virtuelle
       |
       └── Disque principal scsi0
```

L'objectif est de déplacer le disque principal de la machine virtuelle vers le stockage NVMe sans perdre les données.

Après la migration, je dois comparer la configuration avant et après, vérifier la présence du disque dans `nvme-storage` et confirmer que la machine virtuelle démarre correctement.

## 📸 Captures d'écran

Les captures suivantes seront ajoutées après l'exécution du laboratoire :

1. `01-stockage-avant.png` — affichage de `pvesm status`, `qm list` et de la configuration initiale.
2. `02-migration-nvme.png` — commande de migration et résultat obtenu.
3. `03-stockage-apres.png` — vérification avec `qm config` et `pvesm list nvme-storage`.
4. `04-verification-lvm.png` — résultats de `pvs`, `vgs`, `lvs` et `lsblk`.
5. `05-verification-vm.png` — démarrage et vérification de la machine virtuelle.

## ✅ Résultat du laboratoire

- [ ] Stockages Proxmox identifiés.
- [ ] Disque NVMe identifié.
- [ ] PV et VG vérifiés.
- [ ] LVM-Thin vérifié.
- [ ] Machine virtuelle personnelle identifiée.
- [ ] Stockage initial vérifié.
- [ ] Machine virtuelle arrêtée avant la migration.
- [ ] Disque déplacé vers `nvme-storage`.
- [ ] Nouvelle configuration vérifiée.
- [ ] Ancien disque vérifié avant toute suppression.
- [ ] Machine virtuelle redémarrée.
- [ ] Fonctionnement de la VM confirmé.

## Conclusion

Ce laboratoire m'a permis d'étudier les différentes technologies de stockage utilisées sous Linux et Proxmox VE.

J'ai appris le rôle des partitions, des systèmes de fichiers et de la gestion des volumes avec LVM. J'ai également étudié le fonctionnement du stockage LVM-Thin et les avantages du SSD NVMe pour les machines virtuelles.

La partie pratique consiste à identifier ma machine virtuelle, vérifier son disque principal et effectuer sa migration vers `nvme-storage`. La vérification finale permettra de confirmer que le disque est bien sur le nouveau stockage et que la machine virtuelle fonctionne correctement.
