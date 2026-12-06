# 🖥️ Installation de Proxmox VE 9 sur un HP ProLiant DL360 G6

**300154023 · INF1085-201 Administration Linux · TSIQ**

---

## 📋 Résumé

| Élément | Valeur |
|---|---|
| Serveur | HP ProLiant DL360 G6 — S/N **MXQ0030BLP** (position 2-20 du tableau du cours) |
| BIOS | HP **P64** (10/01/2009) |
| Processeurs | **2 ×** Intel 2,53 GHz, 8 Mo L3 (Xeon E5540) |
| Mémoire | 16384 Mo configurés |
| Stockage | Smart Array **P410i** → volume logique **RAID 5** de **273,4 Go** (3 × 146,8 Go SAS) |
| Système | **Proxmox VE 9.2** (ISO release 1), noyau `7.0.2-6-pve` |
| Paramètres de démarrage | `nomodeset acpi=off` |
| Nom d'hôte | `server46` |
| Accès web | `https://<adresse IP>:8006` — utilisateur `root` |

| Étape | Résultat |
|---|:---:|
| 1. Préparer le stockage (RAID 5) | ✅ |
| 2. Vérifier le BIOS et l'ordre de démarrage | ✅ |
| 3. Démarrer sur la clé USB Proxmox | ✅ |
| 4. Ajouter `nomodeset acpi=off` dans GRUB | ✅ |
| 5. Installer Proxmox VE | ✅ |
| 6. Premier démarrage et connexion `root` | ✅ |
| 7. Vérifier le disque `/dev/sda` et le réseau | ✅ |

---

## 🛠️ Prérequis

<img src="images/01-serveur-ouvert.jpeg" alt="HP ProLiant DL360 G6 ouvert sur la table" width="560">

| Matériel | Logiciel |
|---|---|
| HP ProLiant DL360 G6 (2 × Xeon E5540, 3 disques SAS 146,8 Go) | ISO **Proxmox VE 9.2** |
| Clé USB de 8 Go ou plus | **Rufus** (Windows) ou `dd` (Linux) pour rendre la clé amorçable |
| Écran VGA, clavier USB, câble réseau | |

La clé USB se prépare sous Windows avec **Rufus** (sélection de l'ISO, puis *Démarrer* en mode image DD), ou sous Linux avec :

```bash
sudo dd if=proxmox-ve_9.2-1.iso of=/dev/sdX bs=4M status=progress
```

> ⚠️ `/dev/sdX` doit être **la clé USB** : une erreur de lettre efface un autre disque.

---

## 1️⃣ Préparer le stockage : volume RAID 5

Proxmox ne voit un disque que si le contrôleur **Smart Array P410i** présente un **volume logique**. On configure le RAID avec **ORCA** (*Option ROM Configuration for Arrays*, touche **F8** au POST).

### Avertissement : déplacement de disques

<img src="images/02-orca-deplacement-invalide.jpeg" alt="ORCA : An invalid drive movement was reported during POST" width="480">

```text
An invalid drive movement was reported during POST. Modifications to the array
configuration following an invalid drive movement will result in loss of old
configuration information and contents of the original logical drives.
```

Les disques ont été déplacés pendant le démontage (voir le devoir 1.Diagnostics). Le contrôleur prévient que toute modification **effacera l'ancienne configuration**. C'est sans conséquence ici, car le serveur ne contient aucune donnée à conserver.

### Supprimer l'ancien volume

<img src="images/03-orca-suppression-volume.jpeg" alt="ORCA : Warning - delete logical drive #1 RAID 5 273.4 GB" width="480">

`Delete Logical Drive` → ORCA confirme : *This will result in complete data loss — logical drive #1, RAID 5, 273.4 GB with 3 physical drive(s)*. On valide avec **F3**.

### Créer le nouveau volume RAID 5

<img src="images/04-orca-raid5.jpeg" alt="ORCA : 3 disques 146.8GB SAS sélectionnés, RAID 5" width="560">

`Create Logical Drive` :

| Option | Choix | Raison |
|---|---|---|
| Disques | `[X]` Port 1I, Box 1, **Bay 1, 2, 3** — 146,8 Go SAS | Les 3 disques du serveur |
| Niveau RAID | `[X]` **RAID 5** | Tolère la panne d'**un** disque, et garde 2/3 de la capacité |
| Disque de secours | `[ ]` non | Il faudrait un 4ᵉ disque |
| Maximum Boot partition | `[X]` Disable (4 Go max) | Valeur par défaut |

<img src="images/05-orca-confirmation.jpeg" alt="ORCA : total data size 273.4 GB, RAID 5 fault tolerance, F8 to save" width="480">

*You have selected a logical drive with a total data size of **273.4 GB** and **RAID 5** fault tolerance* → **F8** pour enregistrer.

> 🧮 **Pourquoi 273,4 Go ?** En RAID 5, l'équivalent d'un disque sert à la parité : (3 − 1) × 146,8 Go = 293,6 Go décimaux = **273,4 Gio**, l'unité binaire qu'affichent le contrôleur et Linux.

### Vérification

<img src="images/06-orca-volume-ok.jpeg" alt="ORCA : Logical Drive #1, RAID 5, 273.4 GB, OK" width="480">

`View Logical Drive` → **Logical Drive #1, RAID 5, 273.4 GB, OK**.

<img src="images/07-post-1-logical-drive.jpeg" alt="POST : Smart Array P410i (512MB, v2.74) 1 Logical Drive" width="480">

Au redémarrage, le POST affiche : `Slot 0 HP Smart Array P410i Controller (512MB, v2.74) 1 Logical Drive`. Le volume sera vu par Linux comme **`/dev/sda`**.

---

## 2️⃣ Vérifier le BIOS et l'ordre de démarrage

<img src="images/08-rbsu-2-processeurs.jpeg" alt="RBSU : DL360 G6, BIOS P64, 16384MB, Proc 1 et Proc 2" width="400">

**F9** → **RBSU** : `HP ProLiant DL360 G6`, `HP BIOS P64 10/01/2009`, `16384MB Memory Configured`, **`Proc 1`** et **`Proc 2`** à 2,53 GHz avec 8 Mo de cache L3. Les deux processeurs sont détectés par le BIOS : il faudra vérifier que Linux les voit aussi (voir [section 8](#8️⃣-vérifications-et-test-du-matériel)).

<img src="images/09-rbsu-ordre-demarrage.jpeg" alt="RBSU : Standard Boot Order (IPL)" width="480">

**Standard Boot Order (IPL)** :

| IPL | Périphérique |
|---|---|
| 1 | CD-ROM |
| 2 | Floppy Drive (A:) |
| 3 | **USB DriveKey (C:)** ← la clé Proxmox |
| 4 | Hard Drive C: (le volume RAID du P410i) |
| 5 | Carte réseau HP NC382i (PXE) |

Le serveur n'a ni CD ni disquette : il passe donc à la clé USB **avant** le disque dur. Pour un démarrage ponctuel, on peut aussi utiliser **F11** (*Default Boot Override*) → *One Time Boot to USB DriveKey*.

---

## 3️⃣ Démarrer sur la clé USB Proxmox

<img src="images/10-proxmox-menu.jpeg" alt="Menu Proxmox VE 9.2 : Install Proxmox VE (Graphical)" width="480">

Le menu **Proxmox VE 9.2 (iso release 1)** apparaît. On sélectionne **Install Proxmox VE (Graphical)**, mais **on n'appuie pas sur Entrée** : on appuie sur **`e`** pour modifier l'entrée.

---

## 4️⃣ Ajouter les paramètres `nomodeset acpi=off`

<img src="images/11-grub-nomodeset-acpi.jpeg" alt="GRUB : linux /boot/linux26 ... quiet splash=silent nomodeset acpi=off" width="560">

Dans l'éditeur **GNU GRUB 2.12-9+pmx2**, on ajoute à la fin de la ligne `linux` :

```text
linux /boot/linux26 ro ramdisk_size=16777216 rw quiet splash=silent nomodeset acpi=off
```

Puis on démarre avec **Ctrl + X** (ou **F10**).

<img src="images/12-demarrage-cmdline.jpeg" alt="Démarrage de l'installateur : comandline ... nomodeset acpi=off" width="560">

Le journal de démarrage confirme que le noyau a bien reçu les paramètres :

```text
comandline: BOOT_IMAGE=/boot/linux26 ro ramdisk_size=16777216 rw quiet splash=silent nomodeset acpi=off
loading drivers: shpchp radeonfb hpsa uhci_hcd hpwdt ipmi_si ehci_pci ...
modprobe: ERROR: could not insert 'radeonfb': No such device
found Proxmox VE ISO
starting Proxmox installation
...DHCPDISCOVER on enp2s0f0 / enp2s0f1 ...
```

| Ligne | Analyse |
|---|---|
| `... nomodeset acpi=off` | ✅ Les deux paramètres sont actifs |
| `hpsa` | Pilote du **Smart Array P410i** : il donnera accès au volume RAID |
| `hpwdt`, `ipmi_si` | Pilotes du *watchdog* HP et de l'interface de gestion (iLO) |
| `could not insert 'radeonfb': No such device` | **Normal** : l'installateur essaie plusieurs pilotes vidéo. Le DL360 G6 n'a pas de carte Radeon, et avec `nomodeset` on reste en mode vidéo minimal. |
| `enp2s0f0`, `enp2s0f1` | Les deux ports de la carte **NC382i** sont détectés |

### 📘 Pourquoi ces paramètres ?

| Paramètre | Fonction | Problème évité sur le DL360 G6 |
|---|---|---|
| `nomodeset` | Empêche le noyau de charger les pilotes graphiques avancés (**KMS**, *Kernel Mode Setting*). L'affichage reste en mode vidéo minimal fourni par le BIOS. | La puce vidéo intégrée (ATI ES1000) est très ancienne : sans ce paramètre, on obtient un **écran noir** ou un **gel** de l'installateur. |
| `acpi=off` | Désactive complètement l'**ACPI**. Linux n'utilise plus les tables du BIOS pour l'énergie, les interruptions et les ressources PCI. | Les tables ACPI du BIOS P64 (2009-2010) sont mal interprétées par le noyau 7.x : **Illegal Opcode**, **NMI PCI Error**, échec du démarrage. |

---

## 5️⃣ Installer Proxmox VE

<img src="images/13-licence-eula.jpeg" alt="Proxmox VE Installer : End User License Agreement" width="480">

1. **EULA** → *I agree*.
2. **Disque cible** : `/dev/sda` (le volume RAID 5 de 273,4 Go), système de fichiers **ext4**.

<img src="images/14-fuseau-horaire.jpeg" alt="Location and Time Zone : Canada, America/Toronto" width="480">

3. **Location and Time Zone** : Country = **Canada**, Time zone = **America/Toronto**, Keyboard layout = clavier du poste.
4. **Administration Password and Email** : mot de passe `root` du laboratoire et courriel `@monboreal.ca`.
5. **Management Network** : interface `nic0`, nom d'hôte **`server46`**, adresse IP, passerelle et DNS.
6. **Summary** → **Install**. Le serveur redémarre automatiquement à la fin.

> 💡 Après l'installation, il faut **retirer la clé USB**, ou remettre le disque dur avant la clé dans l'ordre IPL. Sinon, le serveur redémarre sur l'installateur.

---

## 6️⃣ Premier démarrage et connexion `root`

<img src="images/15-console-root.jpeg" alt="Console : server46 login root, Linux server46 7.0.2-6-pve" width="560">

```text
Welcome to the Proxmox Virtual Environment. Please use your web browser to
configure this server - connect to:
  https://192.168.100.2:8006/

server46 login: root
Password:
Linux server46 7.0.2-6-pve #1 SMP PREEMPT_DYNAMIC PMX 7.0.2-6 (2026-05-20T08:55...) x86_64
root@server46:~#
```

✅ Proxmox démarre **sur le disque** `/dev/sda`, et la connexion `root` fonctionne.

| Élément | Signification |
|---|---|
| `7.0.2-6-pve` | Noyau Linux de Proxmox VE 9.2 |
| `SMP` | Noyau **multiprocesseur** (*Symmetric Multiprocessing*) : il peut utiliser les 2 Xeon |
| `https://...:8006/` | Interface web d'administration de Proxmox |

---

## 7️⃣ Vérifier le disque et le réseau

### Disque : `lsblk -f`

<img src="images/16-lsblk.jpeg" alt="lsblk -f : sda1, sda2 vfat, sda3 LVM2 pve-swap pve-root pve-data" width="560">

```text
root@server46:~# lsblk -f
NAME                 FSTYPE      FSVER   UUID                                   FSAVAIL FSUSE% MOUNTPOINTS
sda
├─sda1
├─sda2               vfat        FAT32   481E-83EC
└─sda3               LVM2_member LVM2    UjdwHS-0B0K-awlu-z0X3-WfkP-1f4B-uOpltd
  ├─pve-swap         swap        1       30f114c7-ccab-45d6-9451-2270b40729f4                  [SWAP]
  ├─pve-root         ext4        1.0     0894b662-3766-48ed-8d29-05eb4448e1a5     68.4G     5% /
  ├─pve-data_tmeta
  │ └─pve-data
  └─pve-data_tdata
    └─pve-data
```

| Partition / volume | Rôle |
|---|---|
| `sda1` | Petite partition *BIOS boot* pour GRUB (démarrage en mode BIOS hérité) |
| `sda2` (FAT32) | Partition EFI de 1 Go, créée par l'installateur |
| `sda3` (LVM2) | Groupe de volumes **`pve`** |
| `pve-swap` | Mémoire d'échange |
| `pve-root` (ext4) | **Système** Proxmox, monté sur `/` : 68,4 Go libres, 5 % utilisés |
| `pve-data` (166,9 Go) | *Thin pool* LVM pour les **disques des machines virtuelles** |

✅ Proxmox est bien installé sur **`/dev/sda`**, le volume RAID 5 créé à l'étape 1.

### Réseau

<img src="images/17-ping-passerelle.jpeg" alt="ip route et ping 10.7.237.1" width="480">

L'installateur avait attribué l'adresse `192.168.100.2`, qui ne fait **pas partie** du réseau du laboratoire. On configure `vmbr0` dans `/etc/network/interfaces` avec les valeurs du cours :

| Paramètre | Valeur |
|---|---|
| Réseau | `10.7.236.0/23` |
| Passerelle | `10.7.237.1` |
| DNS | `8.8.8.8` |

```text
default via 10.7.237.1 dev vmbr0
10.7.236.0/23 dev vmbr0 proto kernel scope link src 10.7.237.24
root@server46:~# ping 10.7.237.1
64 bytes from 10.7.237.1: icmp_seq=1 ttl=255 time=1.33 ms
...
64 bytes from 10.7.237.1: icmp_seq=20 ttl=255 time=0.180 ms
```

✅ La route par défaut passe par `10.7.237.1`, et la passerelle répond (20/20, ~0,17 ms).

> 📐 Le masque **/23** couvre `10.7.236.0` à `10.7.237.255`. Les adresses en `.236.x` et en `.237.x` sont donc dans **le même réseau**.

---

## 8️⃣ Vérifications et test du matériel

### Rendre les paramètres permanents

Les paramètres tapés dans GRUB à l'étape 4 ne servent **qu'une seule fois**, pour l'installateur. Pour que le système installé démarre toujours avec eux :

```bash
nano /etc/default/grub
# GRUB_CMDLINE_LINUX_DEFAULT="quiet nomodeset acpi=off"
update-grub
reboot
```

### Commandes de vérification

| Commande | Ce qu'on vérifie | Valeur attendue sur ce serveur |
|---|---|---|
| `cat /proc/cmdline` | Paramètres **réellement** reçus par le noyau | `... ro nomodeset acpi=off quiet` |
| `lscpu` | Sockets, cœurs, threads | `Socket(s): 2`, `Core(s) per socket: 4`, modèle `Xeon E5540` |
| `nproc` | Nombre de processeurs logiques utilisables | `8` (ou `16` avec l'Hyper-Threading) |
| `cat /sys/devices/system/cpu/online` | Processeurs activés | `0-7` (ou `0-15`) |
| `lsmem` | Mémoire en ligne | 16 Go en ligne, `Total offline memory: 0B` |
| `lsblk` | Disques | `sda` 273,4 Go (✅ vérifié ci-dessus) |
| `lspci` | Périphériques PCI | Smart Array P410i, NetXtreme II (NC382i), contrôleurs Xeon 5500 |
| `lsmod` | Modules chargés | `hpsa`, `bnx2`, `kvm_intel` |
| `cat /proc/interrupts` | Répartition des interruptions | Une colonne par processeur logique |
| `ip a` | Adresse de `vmbr0` | `10.7.x.x/23` (✅ vérifié ci-dessus) |

### Dépannage : le serveur ne voit qu'un seul processeur

Si `nproc` affiche `1`, on vérifie avec `cat /proc/cmdline` que les paramètres **`nolapic`** et **`noapic`** ne sont **pas** présents. `nolapic` désactive les APIC locaux, et le noyau affiche alors `smpboot: SMP disabled` : un seul processeur logique est utilisé.

---

## 🧠 Questions de réflexion

**1. À quoi sert le paramètre `nomodeset` ?**
Il empêche le noyau Linux de charger les pilotes vidéo **KMS** (*Kernel Mode Setting*). L'affichage reste dans le mode vidéo minimal du BIOS. Sur le DL360 G6, dont la puce vidéo est très ancienne, cela évite un écran noir ou un gel de l'installateur.

**2. Pourquoi un ancien BIOS peut-il nécessiter `acpi=off` ?**
Les tables ACPI sont écrites par le fabricant dans le BIOS. Le BIOS P64 date de 2009-2010, alors que le noyau 7.x de Proxmox 9 a été écrit plus de 15 ans plus tard. Ces vieilles tables peuvent contenir des erreurs ou des instructions que le noyau moderne interprète mal (*Illegal Opcode*, *NMI PCI Error*, blocage). `acpi=off` fait ignorer ces tables par le noyau, qui utilise alors des méthodes plus simples (tables MP) pour détecter le matériel.

**3. Quelle est la différence entre ACPI et APIC ?**

| | ACPI | APIC |
|---|---|---|
| Nom complet | *Advanced Configuration and Power Interface* | *Advanced Programmable Interrupt Controller* |
| Nature | **Norme logicielle** : des tables fournies par le BIOS | **Composant matériel** : un contrôleur d'interruptions |
| Rôle | Décrire le matériel au système (énergie, processeurs, PCI, interruptions) | **Distribuer les interruptions** entre les processeurs |
| Désactivation | `acpi=off` | `noapic` (I/O APIC), `nolapic` (APIC local) |

L'ACPI **décrit** le matériel, alors que l'APIC **est** du matériel, piloté en partie grâce aux informations de l'ACPI.

**4. Pourquoi le paramètre `nolapic` peut-il réduire le nombre de processeurs visibles ?**
Chaque processeur logique possède un **APIC local** (LAPIC). Le noyau s'en sert pour réveiller les autres processeurs au démarrage (interruptions inter-processeurs, IPI) et pour leur envoyer des interruptions. Sans LAPIC, le noyau ne peut pas démarrer les autres processeurs : il désactive le **SMP** (`smpboot: SMP disabled`) et n'utilise qu'**un seul** processeur logique.

**5. Quelle commande permet de vérifier les paramètres réellement utilisés lors du démarrage du noyau Linux ?**

```bash
cat /proc/cmdline
```

Elle affiche la ligne de commande exacte transmise au noyau par GRUB, par exemple `BOOT_IMAGE=/boot/vmlinuz-7.0.2-6-pve root=/dev/mapper/pve-root ro nomodeset acpi=off quiet`.

---

## ✅ Conclusion

| Objectif | Résultat |
|---|:---:|
| Installer Proxmox VE 9 sur le DL360 G6 | ✅ Proxmox VE 9.2, `server46` |
| Créer le stockage | ✅ RAID 5 de 273,4 Go sur le P410i → `/dev/sda` |
| Utiliser des paramètres de démarrage avancés | ✅ `nomodeset acpi=off` ajoutés dans GRUB, confirmés dans le journal de démarrage |
| Comprendre la compatibilité ancien matériel / noyau moderne | ✅ Rôle de KMS, ACPI, APIC et LAPIC expliqué |
| Vérifier les processeurs | ✅ 2 processeurs détectés par le BIOS. Côté Linux : `lscpu` / `nproc` |
| Réseau | ✅ Passerelle `10.7.237.1` joignable |

Le serveur est prêt à héberger les machines virtuelles Linux des laboratoires INF1085.

---

## 📚 Références

- [Proxmox VE — Installation](https://pve.proxmox.com/wiki/Installation)
- [Proxmox VE — Network Configuration](https://pve.proxmox.com/wiki/Network_Configuration)
- [Documentation du noyau Linux — The kernel's command-line parameters](https://docs.kernel.org/admin-guide/kernel-parameters.html)
- HPE — *HP Smart Array Controllers — Configuring Arrays (ORCA)*
- HPE — *HP ROM-Based Setup Utility User Guide*
