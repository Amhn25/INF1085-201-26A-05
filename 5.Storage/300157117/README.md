# 💾 Stockage de ma VM sur le NVMe

**Étudiant :** Rayan Lounis  
**Matricule :** 300157117  
**GitHub :** [lounisrayan](https://github.com/lounisrayan)  
**Groupe :** 4  
**Cours :** INF1085 — Administration Linux  

---

## 🎯 Objectif

Placer le disque de ma machine virtuelle sur le stockage rapide **`nvme-storage`** (disque NVMe de 1 To) du serveur Proxmox, au lieu du stockage par défaut `local-lvm` (disques du contrôleur RAID).

| Élément | Valeur |
|---|---|
| Serveur | `server56` — 10.7.236.200 |
| Ma VM | **103 — VM-300157117** |
| Stockage | **`nvme-storage`** (type `lvmthin`, groupe de volumes `nvme-vg`) |
| Disque système | `vm-103-disk-0` — **32 Go** |
| Disque cloud-init | `vm-103-cloudinit` — 4 Mo |

---

## 1️⃣ Les stockages du serveur

```bash
pvesm status
```

| Nom | Type | Rôle |
|---|---|---|
| `local` | `dir` | dossier : images ISO, modèles, sauvegardes |
| `local-lvm` | `lvmthin` | disques des VMs sur le RAID (≈ 175 Go) |
| **`nvme-storage`** | **`lvmthin`** | disques des VMs sur le **NVMe** (≈ 1 To, plus rapide) |

<img src="images/01-pvesm-status.png" width="75%" alt="pvesm status">

> 💡 **LVM-thin** : l'espace est réservé au fur et à mesure qu'il est utilisé (*thin provisioning*). Mon disque de 32 Go n'occupe réellement qu'environ **13 %** de cette taille.

## 2️⃣ Création du disque directement sur `nvme-storage`

Lors de la création de ma VM (voir [3.VMs](../../3.VMs/300157117/README.md)), j'ai importé l'image Ubuntu **directement sur `nvme-storage`** :

```bash
qm set 103 --scsi0 nvme-storage:0,import-from=/var/lib/vz/template/noble-server-cloudimg-amd64.img
qm disk resize 103 scsi0 32G
qm set 103 --ide2 nvme-storage:cloudinit
```

- `nvme-storage:0,import-from=...` : crée un nouveau disque sur `nvme-storage` et y copie l'image Ubuntu.
- `nvme-storage:cloudinit` : le petit disque de configuration cloud-init est aussi sur le NVMe.

<img src="images/03-creation-disque.png" width="75%" alt="Création du disque sur nvme-storage">

> Si une VM est déjà sur `local-lvm`, on peut déplacer son disque avec :
> ```bash
> qm disk move <vmid> scsi0 nvme-storage --delete 1
> ```

## 3️⃣ Vérification

```bash
qm config 103 | grep -E "scsi0|ide2|name"
pvesm list nvme-storage | grep 103
lvs | grep 103
```

```text
ide2: nvme-storage:vm-103-cloudinit,media=cdrom
name: VM-300157117
scsi0: nvme-storage:vm-103-disk-0,size=32G

nvme-storage:vm-103-cloudinit  raw  images      4194304  103
nvme-storage:vm-103-disk-0     raw  images  34359738368  103

vm-103-cloudinit  nvme-vg  Vwi-aotz--   4.00m  data  12.50
vm-103-disk-0     nvme-vg  Vwi-aotz--  32.00g  data  13.05
```

<img src="images/02-vm103-nvme.png" width="75%" alt="Disques de la VM 103 sur nvme-storage">

- `qm config` : le disque `scsi0` de la VM **103** est sur **`nvme-storage`** ✅
- `pvesm list` : les 2 volumes de la VM 103 sont dans `nvme-storage` ✅
- `lvs` : ce sont des volumes logiques **thin** (`V`) du groupe **`nvme-vg`**, actifs (`a`) et ouverts (`o`) car la VM tourne ✅

---

## ✅ Résultat

| Vérification | Résultat |
|---|---|
| Disque système de la VM 103 | ✅ `nvme-storage:vm-103-disk-0` (32 Go) |
| Disque cloud-init | ✅ `nvme-storage:vm-103-cloudinit` |
| Volume logique dans `nvme-vg` | ✅ thin, actif |

## 📝 Conclusion

Ma VM 103 utilise le stockage **NVMe** du serveur. J'ai appris à lire les stockages Proxmox (`pvesm`), la configuration d'une VM (`qm config`) et les volumes LVM (`lvs`), et la différence entre un stockage de type **dossier** et un stockage **LVM-thin**.
