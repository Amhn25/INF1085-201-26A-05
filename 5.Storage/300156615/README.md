<div align="center">

# 💾 5.Storage
### Stockage sous Linux et Proxmox VE

![Cours](https://img.shields.io/badge/INF1085-Administration%20Linux-2563eb?style=for-the-badge)
![Proxmox](https://img.shields.io/badge/Proxmox%20VE-9.2.2-E57000?style=for-the-badge&logo=proxmox&logoColor=white)
![Stockage](https://img.shields.io/badge/Stockage-NVMe%20LVM--Thin-16a34a?style=for-the-badge)
![Etudiant](https://img.shields.io/badge/Étudiant-300156615-7c3aed?style=for-the-badge)

**Serveur :** `server46` (10.7.236.199)

</div>

---

## 🎯 Objectif

Identifier les disques d'un serveur Linux, comprendre partitions, systèmes de fichiers et LVM, puis **déplacer le disque d'une VM vers le stockage NVMe**.

> [!IMPORTANT]
> Le NVMe de ce serveur est **déjà configuré et partagé** avec les VM des autres étudiants. J'ai donc seulement **observé** le stockage (commandes en lecture seule). Je n'ai pas lancé les commandes qui créent ou effacent : `fdisk` en écriture, `pvcreate`, `vgcreate`, `lvcreate`, `pvesm add`.

## 🧱 Architecture du stockage

```mermaid
flowchart TD
    A["💽 Disque NVMe<br/>nvme0n1 · 953,9 Go"] --> B["📦 PV<br/>nvme0n1p1"]
    B --> C["🗂️ VG<br/>nvme-vg"]
    C --> D["⚡ Thin Pool<br/>data · 953,6 Go"]
    D --> E["🖥️ Disques des VM<br/>vm-300156615-disk-0"]
    style A fill:#16a34a,color:#fff
    style D fill:#2563eb,color:#fff
    style E fill:#E57000,color:#fff
```

---

## 1️⃣ Les disques : `lsblk`

<p align="center">
  <img src="images/storage1.png" width="85%"><br>
  <em>Connexion au serveur Proxmox</em>
</p>

<p align="center">
  <img src="images/storage2.png" width="85%"><br>
  <em>Résultat de <code>lsblk</code></em>
</p>

| Disque | Taille | Contenu |
|---|---|---|
| 💿 `sda` | 273,4 Go | Disque système : `pve-swap` (8 Go), `pve-root` (78,1 Go) et le pool `pve-data` (166,9 Go, c'est **local-lvm**) |
| ⚡ `nvme0n1` | 953,9 Go | Le NVMe : sa partition `nvme0n1p1` porte le groupe `nvme-vg` et le pool `data` (953,6 Go, c'est **nvme-storage**) |

## 2️⃣ Les partitions : `fdisk -l`

<p align="center">
  <img src="images/storage3.png" width="85%"><br>
  <em><code>fdisk -l /dev/sda /dev/nvme0n1</code></em>
</p>

| Disque | Modèle | Partitions |
|---|---|---|
| `sda` | `LOGICAL VOLUME` (étiquette GPT) | `sda1` 1007 Ko (BIOS boot), `sda2` 1 Go (EFI System), `sda3` 272,4 Go (Linux LVM) |
| `nvme0n1` | **PC811 SK hynix 1024GB** (étiquette GPT) | `nvme0n1p1` 953,9 Go |

> [!TIP]
> `fdisk -l` seul affiche tous les volumes LVM et la sortie devient très longue. En lui donnant les deux disques physiques, on ne voit que l'essentiel.

## 3️⃣ Les systèmes de fichiers : `blkid`

<p align="center">
  <img src="images/storage4.png" width="95%"><br>
  <em>Résultat de <code>blkid</code></em>
</p>

| Volume | Type | Rôle |
|---|---|---|
| `pve-root` | `ext4` | Système de fichiers racine |
| `pve-swap` | `swap` | Mémoire d'échange |
| `sda2` | `vfat` | Partition EFI |
| `sda3`, `nvme0n1p1` | `LVM2_member` | Volumes physiques LVM |

## 4️⃣ La chaîne LVM : `pvs`, `vgs`, `lvs`

<p align="center">
  <img src="images/storage5.png" width="95%"><br>
  <em>PV → VG → LV</em>
</p>

| Niveau | Observation |
|---|---|
| 📦 **PV** | `/dev/nvme0n1p1` dans `nvme-vg` (953,87 Go) · `/dev/sda3` dans `pve` (272,40 Go) |
| 🗂️ **VG** | `nvme-vg` (7 volumes logiques) · `pve` (13 volumes logiques) |
| ⚡ **LV** | Thin pool `data` du NVMe : 953,63 Go, **13,17 %** utilisés · Thin pool `data` de `pve` : 166,90 Go, **49,96 %** utilisés |

> [!NOTE]
> **Thin provisioning** : dans le pool `pve`, les disques alloués dépassent la taille du pool. Ça fonctionne parce que l'espace n'est consommé qu'à l'usage (colonne `Data%`).

## 5️⃣ Les stockages Proxmox : `pvesm status`

<p align="center">
  <img src="images/storage6.png" width="85%"><br>
  <em>Les trois stockages, tous <code>active</code></em>
</p>

| Nom | Type | Total | Utilisé |
|---|---|---|---|
| `local` | `dir` | ≈ 76 Go | 16,54 % |
| `local-lvm` | `lvmthin` | ≈ 167 Go | 49,96 % |
| `nvme-storage` | `lvmthin` | ≈ 954 Go | 13,17 % |

---

## 🚀 Lab : déplacer le disque de la VM vers le NVMe

La VM utilisée est ma machine Kali (VMID `300156615`). Son disque `scsi0` de **45 Go** était sur `local-lvm`.

<p align="center">
  <img src="images/storage7.png" width="85%"><br>
  <em>Configuration <strong>avant</strong> le déplacement</em>
</p>

```bash
qm disk move 300156615 scsi0 nvme-storage
```

> [!NOTE]
> Dans Proxmox 9, `qm disk move` est le nom actuel de la commande `qm move_disk` du cours. La VM est restée **allumée** pendant la copie.

<p align="center">
  <img src="images/storage8.png" width="85%"><br>
  <em>Configuration <strong>après</strong> le déplacement et liste du NVMe</em>
</p>

```diff
- scsi0: local-lvm:vm-300156615-disk-0,iothread=1,size=45G
+ scsi0: nvme-storage:vm-300156615-disk-0,iothread=1,size=45G
```

L'ancien disque est conservé en `unused0: local-lvm:vm-300156615-disk-0`, et `pvesm list nvme-storage` affiche le disque de ma VM.

<p align="center">
  <img src="images/storage9.png" width="85%"><br>
  <em>La VM tourne depuis le NVMe : <code>status: running</code> et connexion SSH</em>
</p>

### ✅ Résultat

| Vérification | État |
|---|---|
| VM identifiée | ✅ |
| Disque déplacé vers `nvme-storage` | ✅ |
| Configuration mise à jour | ✅ |
| VM opérationnelle (`running`, SSH) | ✅ |
| Stockage NVMe utilisé | ✅ |

---

## 🧪 Questions de réflexion

<details>
<summary><b>1. Différence entre HDD, SSD SATA et NVMe ?</b></summary>

Le HDD (SAS ou SATA) offre une grande capacité à faible coût, mais il est plus lent. Le SSD SATA est plus rapide, sans pièces mécaniques. Le NVMe est très rapide : il utilise PCI Express.
</details>

<details>
<summary><b>2. Rôle d'une partition ?</b></summary>

Diviser un disque pour organiser l'espace disque.
</details>

<details>
<summary><b>3. À quoi sert un système de fichiers ?</b></summary>

À organiser les données sur le disque (ext4, xfs, ntfs, fat32).
</details>

<details>
<summary><b>4. Que signifient PV, VG et LV ?</b></summary>

**P**hysical **V**olume (un disque ou une partition), **V**olume **G**roup (regroupe un ou plusieurs PV) et **L**ogical **V**olume (volume utilisable pour stocker des données).
</details>

<details>
<summary><b>5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?</b></summary>

L'espace est alloué seulement quand il est utilisé : le stockage des VM se gère dynamiquement, sans réserver tout l'espace dès la création.
</details>

<details>
<summary><b>6. Quelle commande affiche les stockages configurés ?</b></summary>

`pvesm status`
</details>

<details>
<summary><b>7. Avantage d'un NVMe pour les VM ?</b></summary>

De meilleures performances : un accès plus rapide aux données.
</details>

---

## ⚠️ Problèmes rencontrés

| Problème | Solution |
|---|---|
| 🔴 Le premier `ssh root@10.7.236.199` a répondu `Connection aborted` | Nouvelle tentative : connexion réussie |
| 🔴 `fdisk -l` seul affiche tous les volumes LVM (sortie très longue) | `fdisk -l /dev/sda /dev/nvme0n1` |
| 🔴 Le NVMe est déjà configuré et partagé | Commandes en lecture seule uniquement |

## 🏁 Conclusion

J'ai appris à identifier les disques (`lsblk`, `fdisk -l`, `blkid`), à lire la chaîne LVM (`pvs`, `vgs`, `lvs`) et à vérifier les stockages Proxmox (`pvesm status`). J'ai déplacé le disque de ma VM vers `nvme-storage` avec `qm disk move`, puis confirmé qu'elle fonctionne depuis le NVMe.
