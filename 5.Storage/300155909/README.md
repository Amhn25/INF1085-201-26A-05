# Laboratoire — Stockage NVMe et déplacement d'une VM Proxmox

**Étudiante :** Rahma Taib  
**Identifiant :** B300155909  
**Serveur :** `server46` — `10.7.236.199`  
**Machine virtuelle :** `102` — `Rahma`

## Objectif

Identifier les disques et les stockages de Proxmox, comprendre l'organisation LVM-Thin et déplacer le disque d'une machine virtuelle vers le stockage NVMe.

## 1. Identification des disques

Commande exécutée sur le serveur Proxmox :

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
```

**Résultat observé :**

- `sda` : disque de 273,4 Gio contenant notamment le système Proxmox et le stockage `pve`.
- `nvme0n1` : disque NVMe de 953,9 Gio.
- `nvme0n1p1` : partition de 953,9 Gio, déjà utilisée comme volume physique LVM (`LVM2_member`).
- Le groupe `nvme-vg` contient déjà un pool thin `data` et plusieurs disques de VM.

> **Important :** le disque NVMe étant déjà utilisé, nous n'avons pas créé de nouvelle table de partitions ni exécuté `pvcreate`, `vgcreate` ou `lvcreate`. Ces opérations auraient pu endommager les données existantes.

📷 **Capture à ajouter :** résultat de `lsblk` montrant les disques et la partition NVMe.

## 2. Vérification des stockages Proxmox

```bash
pvesm status
```

**Extrait observé avant le déplacement :**

```text
Name          Type     Status     Total (KiB)   Used (KiB)  Available (KiB)       %
local         dir      active        80028220     13193860         62723412  16.49%
local-lvm     lvmthin  active       175005696     44906461        130099234  25.66%
nvme-storage  lvmthin  active       999956480    108095295        891861184  10.81%
```

Le stockage `nvme-storage` existait déjà et était actif. Il n'a donc pas été nécessaire de l'ajouter à nouveau.

📷 **Capture à ajouter :** résultat de `pvesm status`.

## 3. Identification de la VM et de son disque

```bash
qm list
qm config 102
```

La liste indiquait que la VM **102**, nommée **Rahma**, était en marche. Avant le déplacement, sa configuration contenait :

```text
name: Rahma
scsi0: local-lvm:vm-102-disk-0,size=20G
```

Le disque `scsi0` de 20 Gio était donc sur `local-lvm`.

📷 **Captures à ajouter :** ligne de la VM dans `qm list` et disque `scsi0` dans la configuration avant déplacement.

## 4. Vérification des sauvegardes

```bash
pvesm list local --content backup
```

La commande a affiché uniquement les en-têtes : aucune sauvegarde n'était listée sur `local`. Cela ne prouve pas qu'il n'existe pas de sauvegarde ailleurs. Aucune nouvelle sauvegarde n'a été créée pendant ce laboratoire.

## 5. Déplacement du disque vers le NVMe

Commande exécutée alors que la VM était en marche :

```bash
qm move_disk 102 scsi0 nvme-storage
```

**Extraits du résultat :**

```text
copying volume 'local-lvm:vm-102-disk-0' from current storage 'local-lvm' to target storage 'nvme-storage'
...
mirror-scsi0: transferred 20.0 GiB of 20.0 GiB (100.00%) in 1m 18s, ready
mirror-scsi0: Completed successfully.
adding source volume 'local-lvm:vm-102-disk-0' as 'unused0' to config
```

Le déplacement s'est terminé avec succès. L'ancien volume a été conservé dans la configuration comme `unused0`. Il n'est pas une sauvegarde à jour ; il ne faut pas le supprimer sans vérification et autorisation.

📷 **Capture à ajouter :** fin du déplacement montrant `Completed successfully`.

## 6. Vérification après le déplacement

```bash
qm config 102
```

**Extrait observé :**

```text
name: Rahma
scsi0: nvme-storage:vm-102-disk-0,size=20G
unused0: local-lvm:vm-102-disk-0
```

Le disque actif est maintenant `scsi0` sur `nvme-storage`.

```bash
pvesm list nvme-storage
```

**Extrait observé :**

```text
Volid                       Format  Type       Size         VMID
nvme-storage:vm-102-disk-0  raw     images     21474836480  102
```

```bash
qm status 102
```

**Résultat observé :**

```text
status: running
```

Le statut confirme que Proxmox indique la VM en marche. Un test des applications et fichiers à l'intérieur de la VM reste conseillé pour confirmer son bon fonctionnement complet.

📷 **Captures à ajouter :** `qm config 102` après déplacement, `pvesm list nvme-storage` et `qm status 102`.

## 7. Questions de réflexion

1. **Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?**  
   Un HDD utilise des plateaux mécaniques. Un SSD SATA utilise de la mémoire flash et l'interface SATA. Un SSD NVMe utilise de la mémoire flash avec le protocole NVMe sur PCIe, généralement plus performant.
2. **Quel est le rôle d'une partition ?**  
   Elle délimite une partie d'un disque pour organiser et affecter son espace à un usage précis.
3. **À quoi sert un système de fichiers ?**  
   Il organise et permet de stocker et retrouver les fichiers et répertoires sur un volume.
4. **Que signifient PV, VG et LV ?**  
   Physical Volume (volume physique), Volume Group (groupe de volumes) et Logical Volume (volume logique).
5. **Pourquoi utiliser LVM-Thin ?**  
   Il permet notamment d'allouer l'espace à la demande et facilite la gestion des volumes et des instantanés, mais nécessite de surveiller l'espace disponible.
6. **Quelle commande affiche les stockages Proxmox ?**  
   `pvesm status`.
7. **Quel est l'avantage d'un NVMe pour les VM ?**  
   Il offre généralement une faible latence et un débit élevé, ce qui peut améliorer les performances des accès au disque des VM ; le gain dépend de la charge de travail.

## 8. Captures d'écran

Le dossier `images/` est prévu pour les captures. Les captures n'ont pas été fournies et ne sont donc pas incluses dans cette version.

Pour ajouter une capture :

1. Enregistrer le fichier, par exemple `images/01-disques.png`.
2. Ajouter une ligne dans la section correspondante du présent fichier :

```markdown
![Disques et partitions](images/01-disques.png)
```

Ne pas inclure de mots de passe, clés privées ou données d'autres utilisateurs dans les captures.

## Conclusion

Le stockage NVMe était déjà configuré sur le serveur. Le disque `scsi0` de la VM 102 a été déplacé de `local-lvm` vers `nvme-storage`. La configuration et la liste des volumes confirment son nouvel emplacement, et Proxmox indique que la VM est en marche.
