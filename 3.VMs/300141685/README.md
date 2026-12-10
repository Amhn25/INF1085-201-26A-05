# 🖥️ 3.VMs — Ma machine virtuelle Ubuntu sur Proxmox

![Proxmox](https://img.shields.io/badge/Proxmox_VE-9.2.2-E57000?logo=proxmox&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu_Server-24.04.5_LTS-E95420?logo=ubuntu&logoColor=white)
![SSH](https://img.shields.io/badge/SSH-OpenSSH-black?logo=openssh)

| | |
|---|---|
| 👤 **Étudiant** | Souleymane Barry |
| 🆔 **Numéro** | 300141685 |
| 📚 **Cours** | INF1085 — Collège Boréal |
| 🗄️ **Serveur** | server197 (`10.7.236.197`) |
| 💻 **VM** | **126 — B300141685** |
| 🌐 **IP de la VM** | **10.7.237.147** (voir la section [Adresse IP](#-adresse-ip)) |

---

## 📝 Résumé

J'ai créé ma propre machine virtuelle sur le serveur Proxmox **server197**. J'y ai installé **Ubuntu Server 24.04.5 LTS** avec **OpenSSH**. Je me suis connecté en **SSH depuis mon PC**, puis j'ai ajouté la **clé publique du professeur** dans `authorized_keys`.

---

## ⚙️ 1. Configuration de la VM

| Élément | Valeur |
|---|---|
| ID / Nom | 126 / B300141685 |
| Mémoire | 2 Go |
| Processeur | type **host** (voir le problème n° 1) |
| Disque | 20 Go sur `nvme-storage` (VirtIO SCSI) |
| CD/DVD | `ubuntu-24.04.5-live-server-amd64.iso` |
| Réseau | VirtIO sur le pont `vmbr0` |

| Ma VM dans la liste du serveur | Matériel de la VM |
|:---:|:---:|
| <img src="images/01-proxmox-vm126.png" width="420"> | <img src="images/02-hardware.png" width="420"> |

---

## 🛠️ Problème n° 1 — La VM ne démarrait pas

Au premier **Start**, Proxmox a affiché une erreur :

```
kvm: warning: host doesn't support requested feature: CPUID[eax=01h].ECX.aes [bit 25]
kvm: Host doesn't support requested features
TASK ERROR: start failed: QEMU exited with code 1
```

<img src="images/03-erreur-aes.png" width="700">

**Cause :** le type de processeur par défaut, **`x86-64-v2-AES`**, demande l'instruction de chiffrement **AES**. Le processeur physique du serveur ne la fournit pas.

**Solution :** **Hardware → Processors → Edit → Type : `host`**. La VM utilise alors exactement les fonctions du processeur du serveur, et elle a démarré tout de suite.

---

## 💿 2. Installation d'Ubuntu Server 24.04.5

| Langue | Réseau (DHCP) | Profil |
|:---:|:---:|:---:|
| <img src="images/04-installateur-langue.png" width="280"> | <img src="images/05-reseau-dhcp.png" width="280"> | <img src="images/06-profil.png" width="280"> |

Étapes suivies :
1. Langue **English**, clavier par défaut, type **Ubuntu Server**.
2. Réseau : l'interface `ens18` reçoit une adresse par **DHCP** (`10.7.237.147/23`).
3. Miroir Ubuntu testé avec succès (accès Internet OK).
4. Stockage : **disque entier** (partitionnement guidé).
5. Profil : serveur **`b300141685`**, utilisateur **`souleymane`**.
6. ✅ Case **Install OpenSSH server** cochée.
7. Après « Installation complete », j'ai **retiré l'ISO** (CD/DVD → *Do not use any media*) avant de redémarrer.

| Installation terminée | Première connexion (console Proxmox) |
|:---:|:---:|
| <img src="images/07-installation-terminee.png" width="420"> | <img src="images/08-connexion-console.png" width="420"> |

---

## 🔐 3. Connexion SSH depuis mon PC

```powershell
ssh souleymane@10.7.237.147
```

<img src="images/09-connexion-ssh.png" width="700">

---

## 🔑 4. Clé publique du professeur

J'ai récupéré la clé **directement depuis le README du cours**, pour éviter toute faute de copie. Ensuite, je l'ai ajoutée avec les bonnes permissions :

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
curl -s https://raw.githubusercontent.com/CollegeBoreal/INF1085-201-26A-05/main/3.VMs/README.md \
  | grep -o 'ssh-rsa [^ ]* b300098957@ramena' >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

Vérification :

```bash
ssh-keygen -l -f ~/.ssh/authorized_keys
# 2048 SHA256:QjsnIAs7R7me0iGwUyFxHcoD4mLZZGfChh3OSCcDTVE b300098957@ramena (RSA)
```

<img src="images/10-cle-prof.png" width="700">

| Permission | Dossier / fichier | Pourquoi |
|---|---|---|
| `700` | `~/.ssh` | seul le propriétaire peut entrer dans le dossier |
| `600` | `~/.ssh/authorized_keys` | sinon SSH refuse la clé |

---

## 🌐 Adresse IP

Le tableau de participation attribue **10.7.236.161** à ma VM. J'ai essayé de la configurer en **IP fixe** avec netplan :

```yaml
network:
  version: 2
  ethernets:
    ens18:
      dhcp4: false
      addresses: [10.7.236.161/23]
      routes:
        - to: default
          via: 10.7.237.1
      nameservers:
        addresses: [10.7.236.7, 8.8.8.8]
```

- J'ai lu la **passerelle** (`10.7.237.1`) et le **réseau** (`10.7.236.0/23`) avec `ip route`.
- `sudo netplan generate` → **CONFIG OK**.
- J'ai appliqué avec **`sudo netplan try`**, qui **annule tout seul** après 120 s si on ne confirme pas.

**Résultat :** sur 10.7.236.161, SSH répondait **« Connection refused »**. Je n'ai donc **pas confirmé**, et la VM est revenue en DHCP. Ensuite, avec ma VM revenue sur `10.7.237.147`, **`10.7.236.161` répondait encore au ping**. **Un autre appareil utilise donc déjà cette adresse** sur le réseau.

<img src="images/11-conflit-ip.png" width="700">

➡️ Pour **éviter un conflit d'adresse IP**, j'ai gardé l'adresse attribuée par le DHCP : **`10.7.237.147`**. Ma VM est joignable en SSH à cette adresse.

---

## ✅ Vérifications

- [x] VM 126 créée sur le serveur de mon groupe (server197)
- [x] Ubuntu Server 24.04.5 LTS installé
- [x] Serveur OpenSSH installé et fonctionnel
- [x] Connexion SSH depuis mon PC
- [x] Clé publique du professeur dans `~/.ssh/authorized_keys` (permissions 700 / 600)
- [x] Problème de processeur (AES) diagnostiqué et corrigé
- [x] IP attribuée testée ; conflit détecté et documenté
