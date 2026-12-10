\# TP5 – Storage : Gestion et vérification du stockage NVMe



\*\*🆔 Étudiant :\*\* 300157301  

\*\*🖥️ Serveur :\*\* server56 — Proxmox VE 9.2  

\*\*💻 Machine virtuelle :\*\* 109 — VM-300157301  

\*\*🌐 Adresse IP :\*\* `10.7.236.189`  

\*\*💾 Stockage :\*\* `nvme-storage`



\---



\## 🎯 Présentation du laboratoire



Ce laboratoire porte sur la gestion des espaces de stockage dans un environnement Linux et Proxmox VE.



L'objectif est d'identifier les disques disponibles sur le serveur, de comprendre leur organisation et de vérifier que le disque de ma machine virtuelle est associé au stockage NVMe.



Les différentes commandes permettent également d'examiner les volumes LVM et de confirmer le bon fonctionnement de la machine virtuelle.



\---



\## 1️⃣ Exploration des disques du serveur



Pour commencer, j'ai utilisé la commande suivante afin d'afficher les disques, les partitions et les volumes présents sur le serveur :



```bash

lsblk

```



\*\*Observations :\*\*



\- `sda` correspond au disque système d'environ 273,4 Go.

\- `nvme0n1` correspond au disque NVMe d'environ 953,9 Go.

\- `nvme0n1p1` est la partition associée au disque NVMe.

\- Le disque NVMe utilise une organisation basée sur LVM avec le groupe de volumes `nvme-vg`.



Cette première vérification permet de distinguer le disque système du disque NVMe utilisé pour le stockage des machines virtuelles.





\---



\## 2️⃣ Contrôle des espaces de stockage Proxmox



J'ai ensuite vérifié les espaces de stockage enregistrés dans Proxmox avec la commande :



```bash

pvesm status

```



\*\*Résultats :\*\*



| Stockage | Type | État | Espace disponible |

|---|---|---|---:|

| `local` | dir | active | 51,5 Go |

| `local-lvm` | lvmthin | active | 151,9 Go |

| `nvme-storage` | lvmthin | active | 825,2 Go |



Les trois espaces de stockage sont actifs. Le stockage `nvme-storage` dispose d'environ 825,2 Go libres.



Cela confirme que Proxmox reconnaît correctement le stockage NVMe et qu'il est disponible pour les machines virtuelles.





\---



\## 3️⃣ Identification de ma machine virtuelle



Pour retrouver ma machine virtuelle sur le serveur, j'ai exécuté :



```bash

qm list

```



La machine virtuelle qui m'est attribuée possède les caractéristiques suivantes :



\- \*\*Identifiant :\*\* 109

\- \*\*Nom :\*\* VM-300157301

\- \*\*Mémoire :\*\* 2048 Mo

\- \*\*Taille du disque :\*\* 20 Go

\- \*\*État :\*\* running



Cette commande permet de vérifier l'identifiant et l'état de la machine virtuelle avant d'examiner son disque.





\---



\## 4️⃣ Vérification de l'emplacement du disque



Pour examiner les paramètres de ma machine virtuelle, j'ai utilisé :



```bash

qm config 109

```



La ligne importante obtenue est :



```text

scsi0: nvme-storage:vm-109-disk-0,iothread=1,size=20G

```



Cette information indique que le disque principal `scsi0`, d'une capacité de 20 Go, est associé au stockage `nvme-storage`.



Le disque était donc déjà enregistré sur le stockage NVMe lors de cette vérification. Aucun déplacement du disque n'a été réalisé pendant ce contrôle.





\---



\## 5️⃣ Confirmation de la présence du volume dans le stockage NVMe



J'ai utilisé la commande suivante pour afficher les volumes associés à ma machine virtuelle dans `nvme-storage` :



```bash

pvesm list nvme-storage --vmid 109

```



\*\*Résultat obtenu :\*\*



```text

Volid                         Format  Type    Size          VMID

nvme-storage:vm-109-disk-0    raw     images  21474836480   109

```



Le résultat confirme la présence du volume `vm-109-disk-0` dans le stockage NVMe.



Il est associé à la VM 109 et sa capacité est de 20 Go.





\---



\## 6️⃣ Vérification de l'organisation LVM



Pour examiner les volumes logiques présents sur le serveur, j'ai exécuté :



```bash

lvs

```



Cette commande affiche les volumes logiques gérés par LVM.



Les résultats montrent notamment le volume `vm-109-disk-0` dans le groupe de volumes `nvme-vg`. Cela confirme son association avec l'organisation de stockage NVMe.



Cette étape permet de mieux comprendre comment les volumes logiques sont organisés et utilisés par Proxmox.



\---



\## 7️⃣ Contrôle final de la machine virtuelle



Pour terminer les vérifications, j'ai exécuté :



```bash

qm status 109

```



\*\*Résultat obtenu :\*\*



```text

status: running

```



La machine virtuelle est toujours en fonctionnement. Cette vérification confirme qu'elle est démarrée au moment du contrôle.





\---



\## 📊 Bilan des vérifications



| Élément vérifié | Résultat |

|---|---|

| Disque NVMe détecté | ✅ Oui |

| Stockage `nvme-storage` actif | ✅ Oui |

| VM 109 identifiée | ✅ Oui |

| Disque de 20 Go présent sur NVMe | ✅ Oui |

| Volume LVM identifié | ✅ Oui |

| Machine virtuelle en fonctionnement | ✅ Oui |



\---



\## 🧠 Conclusion



Ce laboratoire m'a permis de mettre en pratique plusieurs commandes Linux et Proxmox liées à la gestion du stockage.



J'ai appris à identifier les disques et les partitions avec `lsblk`, à vérifier les espaces de stockage avec `pvesm status` et à examiner les volumes logiques avec `lvs`.



Les vérifications ont confirmé que ma machine virtuelle `VM-300157301` utilise déjà un disque de 20 Go situé dans `nvme-storage`. Le stockage NVMe est actif et la machine virtuelle est en état de fonctionnement.



Ce travail m'a permis de mieux comprendre l'organisation du stockage dans Proxmox et la manière dont les disques virtuels sont associés aux espaces de stockage.



\---



\*\*📁 Dossier des captures d'écran :\*\* `images/`
## 📸 Captures d’écran

### 1. Vérification des disques
![Capture 1](images/capture-01.png)

### 2. Vérification des stockages Proxmox
![Capture 2](images/capture-02.png)

### 3. Liste des machines virtuelles
![Capture 3](images/capture-03.png)

### 4. Configuration de la VM 109
![Capture 4](images/capture-04.png)

### 5. Vérification du volume NVMe
![Capture 5](images/capture-05.png)

### 6. Vérification des volumes LVM
![Capture 6](images/capture-06.png)

