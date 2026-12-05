# 🏗️ Création de ma VM Ubuntu sur Proxmox

**Étudiant :** Rayan Lounis  
**Matricule :** 300157117  
**GitHub :** [lounisrayan](https://github.com/lounisrayan)  
**Groupe :** 4  
**Cours :** INF1085 — Administration Linux  

---

## 🎯 Objectif

Créer **ma propre machine virtuelle** sur le serveur Proxmox de mon groupe, et la rendre accessible en **SSH** à l'adresse qui m'a été attribuée, avec la **clé du professeur**.

| Élément | Valeur |
|---|---|
| Serveur Proxmox | `server56` — [10.7.236.200](https://10.7.236.200:8006) |
| Ma VM | **103 — VM-300157117** |
| Système | Ubuntu Server 24.04.5 LTS (image *cloud*) |
| Adresse IP | **10.7.236.186/23** — passerelle `10.7.237.1`, DNS `8.8.8.8` |
| Utilisateur | `ubuntu` |
| Ressources | 2 vCPU · 2 Go de RAM · disque 32 Go |
| Stockage du disque | **`nvme-storage`** |
| Accès | SSH par clé (ma clé + clé du professeur) |

---

## 1️⃣ Connexion au serveur Proxmox

Depuis la maison, je me connecte d'abord au réseau du collège avec le **VPN FortiClient (profil RAVPN)**, puis au serveur en SSH :

```powershell
ssh root@10.7.236.200
```

État du serveur avant la création de ma VM :

```bash
qm list                          # VMs existantes du groupe → 100, 101, 102, 107, 108
pvesm status                     # stockages → nvme-storage disponible
ls /var/lib/vz/template/iso      # images ISO déjà présentes
```

<img src="images/01-proxmox-etat-initial.png" width="75%" alt="État initial du serveur Proxmox">

➡️ J'ai choisi le numéro **103**, qui était libre.

## 2️⃣ Vérifications et téléchargement de l'image Ubuntu

```bash
qm config 100 | grep net0        # pont réseau utilisé par les VMs → vmbr0
ping -c 2 10.7.236.186           # l'adresse ne répond pas → elle est libre
cd /var/lib/vz/template
wget -q --show-progress https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img
```

<img src="images/02-reseau-ip-libre-image.png" width="75%" alt="Pont réseau, IP libre et téléchargement">

> 💡 J'ai utilisé l'**image cloud officielle d'Ubuntu** avec **cloud-init** : elle est déjà installée et se configure automatiquement au premier démarrage (utilisateur, clés SSH, adresse IP). C'est la méthode utilisée pour déployer des serveurs rapidement, sans passer par l'installateur graphique.

## 3️⃣ Préparation des clés SSH

Un fichier contient les **deux clés publiques** autorisées sur ma VM : celle du **professeur** et la **mienne** (copiée depuis mon PC avec `scp`).

```bash
# Sur le Proxmox : clé du professeur
cat > /root/cles-300157117.pub << 'EOF'
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQD2pLhMq... b300098957@ramena
EOF
```

```powershell
# Sur mon PC : envoi de ma clé publique
scp $HOME\.ssh\ma_cle.pub root@10.7.236.200:/root/rayan.pub
```

```bash
# Sur le Proxmox : ajout de ma clé
cat /root/rayan.pub >> /root/cles-300157117.pub
```

<img src="images/03-cles-ssh.png" width="75%" alt="Fichier des clés SSH">

## 4️⃣ Création de la VM

```bash
qm create 103 --name VM-300157117 --memory 2048 --cores 2 \
  --net0 virtio,bridge=vmbr0 --scsihw virtio-scsi-pci --ostype l26 --agent 1

qm set 103 --scsi0 nvme-storage:0,import-from=/var/lib/vz/template/noble-server-cloudimg-amd64.img
qm disk resize 103 scsi0 32G
qm set 103 --ide2 nvme-storage:cloudinit --boot order=scsi0 --serial0 socket --vga serial0
qm set 103 --ciuser ubuntu --sshkeys /root/cles-300157117.pub \
  --ipconfig0 ip=10.7.236.186/23,gw=10.7.237.1 --nameserver 8.8.8.8
qm start 103
```

| Commande | Rôle |
|---|---|
| `qm create` | crée la VM 103 (2 vCPU, 2 Go, carte réseau sur `vmbr0`) |
| `qm set --scsi0 ...import-from` | importe l'image Ubuntu comme disque, **sur `nvme-storage`** |
| `qm disk resize` | agrandit le disque à 32 Go |
| `qm set --ide2 ...cloudinit` | ajoute le lecteur cloud-init, le démarrage sur le disque et la console série |
| `qm set --ciuser --sshkeys --ipconfig0` | utilisateur `ubuntu`, clés SSH et IP fixe |
| `qm start` | démarre la VM |

<img src="images/04-creation-vm.png" width="75%" alt="Création et démarrage de la VM">

> ⚠️ Le message `Logical Volume "vm-103-cloudinit" already exists` vient du fait que j'ai lancé la commande `--ide2` deux fois : le disque cloud-init avait déjà été créé la première fois, la configuration est correcte.

## 5️⃣ Vérification depuis le Proxmox

```bash
qm list
ping -c 3 10.7.236.186
```

- **103 VM-300157117 → running** ✅
- La VM répond au ping : **3 paquets envoyés, 3 reçus, 0 % de perte** ✅

<img src="images/05-vm-running-ping.png" width="75%" alt="VM running et ping">

## 6️⃣ Connexion SSH à ma VM depuis mon PC

```powershell
ssh -i $HOME\.ssh\ma_cle ubuntu@10.7.236.186
```

Aucun mot de passe n'est demandé : l'authentification se fait par **clé**.

```bash
hostnamectl                               # VM-300157117 — Ubuntu 24.04.5 LTS — kvm
ip -4 addr show eth0                      # inet 10.7.236.186/23
systemctl is-active ssh                   # active
cat ~/.ssh/authorized_keys | cut -c1-40   # ssh-rsa (professeur) + ssh-ed25519 (moi)
```

<img src="images/06-connexion-ssh-vm.png" width="75%" alt="Connexion SSH à la VM">

---

## ✅ Résultat

| Vérification | Résultat |
|---|---|
| VM 103 créée sur `server56` | ✅ running |
| Adresse IP | ✅ `10.7.236.186/23` |
| Service SSH | ✅ `active` |
| Clé du professeur dans `authorized_keys` | ✅ |
| Connexion `ssh ubuntu@10.7.236.186` | ✅ sans mot de passe |
| Disque sur `nvme-storage` | ✅ |

## 📝 Conclusion

J'ai créé ma machine virtuelle Ubuntu sur le serveur Proxmox du groupe, uniquement en ligne de commande avec `qm`. Grâce à l'image cloud et à **cloud-init**, la VM a reçu automatiquement son utilisateur, son adresse IP fixe et les clés SSH dès le premier démarrage. Elle est maintenant accessible en SSH par le professeur pour la correction.
