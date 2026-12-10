\# 5.Storage : stockage sous Linux et Proxmox VE



\*\*Cours :\*\* INF1085, Administration Linux

\*\*Serveur :\*\* server46 (10.7.236.199), Proxmox VE 9.2.2



\## Objectif



Identifier les disques d'un serveur Linux, comprendre partitions, systèmes de fichiers et LVM, puis déplacer le disque d'une machine virtuelle vers le stockage NVMe.



Le NVMe de ce serveur est déjà configuré et partagé avec les VM des autres étudiants. J'ai donc seulement observé le stockage (commandes en lecture seule) et je n'ai pas lancé les commandes qui créent ou effacent (`fdisk` en écriture, `pvcreate`, `vgcreate`, `lvcreate`, `pvesm add`).



\## 1. Les disques (`lsblk`)



!\[Connexion au serveur](images/storage1.png)



!\[lsblk](images/storage2.png)



| Disque | Taille | Contenu |

|---|---|---|

| `sda` | 273,4 Go | Disque système : `sda3` est un volume LVM avec `pve-swap` (8 Go), `pve-root` (78,1 Go) et le pool `pve-data` (166,9 Go, c'est `local-lvm`) |

| `nvme0n1` | 953,9 Go | Le NVMe : sa partition `nvme0n1p1` porte le groupe `nvme-vg` et le pool `data` (953,6 Go, c'est `nvme-storage`) |



\## 2. Les partitions (`fdisk -l /dev/sda /dev/nvme0n1`)



!\[fdisk -l](images/storage3.png)



\- `sda` (modèle `LOGICAL VOLUME`, étiquette GPT) : `sda1` (1007 Ko, BIOS boot), `sda2` (1 Go, EFI System), `sda3` (272,4 Go, Linux LVM).

\- `nvme0n1` (modèle PC811 SK hynix 1024GB, étiquette GPT) : une partition `nvme0n1p1` de 953,9 Go.



\## 3. Les systèmes de fichiers (`blkid`)



!\[blkid](images/storage4.png)



| Volume | Type |

|---|---|

| `pve-root` | `ext4` |

| `pve-swap` | `swap` |

| `sda2` | `vfat` (partition EFI) |

| `sda3` et `nvme0n1p1` | `LVM2\_member` (volumes physiques) |



\## 4. La chaîne LVM (`pvs`, `vgs`, `lvs`)



!\[pvs, vgs, lvs](images/storage5.png)



| Niveau | Observation |

|---|---|

| PV | `/dev/nvme0n1p1` dans `nvme-vg` (953,87 Go) et `/dev/sda3` dans `pve` (272,40 Go) |

| VG | `nvme-vg` (7 volumes logiques) et `pve` (13 volumes logiques) |

| LV | Thin pool `data` du NVMe : 953,63 Go, 13,17 % utilisés. Thin pool `data` de `pve` : 166,90 Go, 49,96 % utilisés |



Le pool `pve` montre le thin provisioning : les disques alloués dépassent la taille du pool, car l'espace n'est consommé qu'à l'usage (colonne `Data%`).



\## 5. Les stockages Proxmox (`pvesm status`)



!\[pvesm status](images/storage6.png)



| Nom | Type | Total | Utilisé |

|---|---|---|---|

| `local` | `dir` | environ 76 Go | 16,54 % |

| `local-lvm` | `lvmthin` | environ 167 Go | 49,96 % |

| `nvme-storage` | `lvmthin` | environ 954 Go | 13,17 % |



\## 6. Lab : déplacer le disque de la VM vers le NVMe



La VM utilisée est ma machine Kali (VMID 300156615), dont le disque `scsi0` de 45 Go était sur `local-lvm`.



!\[Configuration avant](images/storage7.png)



Commande (dans Proxmox 9, `qm disk move` est le nom actuel de `qm move\_disk`) :



`qm disk move 300156615 scsi0 nvme-storage`



La VM est restée allumée pendant la copie.



!\[Configuration après et liste du NVMe](images/storage8.png)



Résultat :

\- `scsi0: nvme-storage:vm-300156615-disk-0,iothread=1,size=45G`

\- l'ancien disque est conservé en `unused0: local-lvm:vm-300156615-disk-0`

\- `pvesm list nvme-storage` affiche le disque de ma VM.



!\[VM en fonctionnement](images/storage9.png)



La VM est en `status: running` et la connexion SSH vers 10.7.236.184 fonctionne depuis le NVMe.



\## 7. Questions de réflexion



\*\*1. Différence entre HDD, SSD SATA et NVMe ?\*\*

Le HDD (SAS ou SATA) offre une grande capacité à faible coût, mais il est plus lent. Le SSD SATA est plus rapide, sans pièces mécaniques. Le NVMe est très rapide : il utilise PCI Express.



\*\*2. Rôle d'une partition ?\*\*

Diviser un disque pour organiser l'espace disque.



\*\*3. À quoi sert un système de fichiers ?\*\*

À organiser les données sur le disque (ext4, xfs, ntfs, fat32).



\*\*4. Que signifient PV, VG et LV ?\*\*

Physical Volume (un disque ou une partition), Volume Group (regroupe un ou plusieurs PV) et Logical Volume (volume utilisable pour stocker des données).



\*\*5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?\*\*

L'espace est alloué seulement quand il est utilisé : le stockage des VM se gère dynamiquement, sans réserver tout l'espace dès la création.



\*\*6. Quelle commande affiche les stockages configurés ?\*\*

`pvesm status`



\*\*7. Avantage d'un NVMe pour les VM ?\*\*

De meilleures performances : un accès plus rapide aux données.



\## 8. Problèmes rencontrés



| Problème | Solution |

|---|---|

| Le premier `ssh root@10.7.236.199` a répondu `Connection aborted` | Nouvelle tentative, connexion réussie |

| `fdisk -l` seul affiche tous les volumes LVM (sortie très longue) | `fdisk -l /dev/sda /dev/nvme0n1` pour ne voir que les deux disques physiques |

| Le NVMe est déjà configuré et partagé | Commandes en lecture seule uniquement |



\## Conclusion



J'ai appris à identifier les disques (`lsblk`, `fdisk -l`, `blkid`), à lire la chaîne LVM (`pvs`, `vgs`, `lvs`) et à vérifier les stockages Proxmox (`pvesm status`). J'ai déplacé le disque de ma VM vers `nvme-storage` avec `qm disk move`, puis confirmé qu'elle fonctionne depuis le NVMe.

