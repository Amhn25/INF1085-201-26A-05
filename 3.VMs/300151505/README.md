# 🏗️ Labo 3 : Ma machine virtuelle Ubuntu sur Proxmox

| | |
|---|---|
| 👤 **Étudiant** | Arezki Aidene |
| 🆔 **Numéro** | 300151505 |
| 📚 **Cours** | INF1085-201 – Administration Linux |
| 👥 **Groupe** | 2 |
| 🖥️ **Serveur Proxmox** | [10.7.236.198](https://10.7.236.198:8006) (server198) |
| 🗓️ **Dates** | 7 et 8 décembre 2026 |

## 🎯 Objectif

Créer ma propre VM Ubuntu Server sur le serveur Proxmox de mon groupe, lui donner l'adresse IP attribuée par le professeur et permettre au professeur de s'y connecter en SSH avec sa clé publique.

## ⚙️ Configuration de la VM

| Élément | Valeur |
|---|---|
| Nœud Proxmox | server198 (10.7.236.198) |
| VMID / nom | `103` / `arezki-300151505` |
| Système | Ubuntu Server 24.04.3 LTS |
| Processeur | 2 vCPU, type `x86-64-v2` |
| Mémoire | 4 Gio |
| Disque | 32 Gio, `scsi0` (VirtIO SCSI single), sur `nvme-storage` (voir labo 5) |
| Réseau | `ens18` (VirtIO) sur le pont `vmbr0` |
| Adresse IPv4 | `10.7.236.169/23` (statique) |
| Passerelle | `10.7.237.1` |
| DNS | `8.8.8.8` |
| Compte Linux | `ubuntu` |
| SSH | OpenSSH actif et activé au démarrage, connexion par clé |

Aucun mot de passe n'est enregistré dans ce dépôt.

## 📋 Étapes réalisées

### 1️⃣ Création de la VM

Mon ancienne VM 103 n'avait jamais été installée : elle était bloquée dans l'installateur Debian. Je l'ai supprimée et recréée en ligne de commande sur le serveur, avec les mêmes réglages qu'une VM qui fonctionne sur ce nœud :

```bash
qm create 103 --name arezki-300151505 --memory 4096 --cores 2 --cpu x86-64-v2 \
  --net0 virtio,bridge=vmbr0,firewall=1 --scsihw virtio-scsi-single \
  --scsi0 local-lvm:32,iothread=1 \
  --ide2 local:iso/ubuntu-24.04.3-live-server-amd64.iso,media=cdrom \
  --boot "order=scsi0;ide2;net0" --ostype l26
qm start 103
```

> Avant ça, j'avais essayé une image Ubuntu *cloud-init*, mais elle restait bloquée au démarrage (aucun disque détecté dans l'initramfs) sur ce serveur HP G6. Je suis donc passé par l'ISO officielle.

![VM 103 running dans Proxmox](images/01-vm-creee.png)

### 2️⃣ Installation d'Ubuntu Server (console noVNC)

- Clavier, puis type *Ubuntu Server*.
- **Réseau** : `ens18` en IPv4 manuelle (subnet `10.7.236.0/23`, adresse `10.7.236.169`, passerelle `10.7.237.1`, DNS `8.8.8.8`). Le test du miroir Ubuntu a réussi.
- Disque entier avec LVM (`/boot` de 2 Go, `/` de 15 Go dans `ubuntu-vg`).
- Profil : utilisateur `ubuntu`, nom de machine `arezki-300151505`.
- ✅ **Install OpenSSH server**.
- Après l'installation, j'ai retiré l'ISO : `qm set 103 --ide2 none,media=cdrom`.

### 3️⃣ Adresse IP

```bash
ip -4 addr show ens18
```

Résultat : `inet 10.7.236.169/23 brd 10.7.237.255 scope global ens18`

![Adresse IP et service SSH](images/02-adresse-ip.png)

### 4️⃣ Dépannage : accès SSH et clé du professeur

Au premier démarrage, la VM restait longtemps bloquée sur `systemd-networkd-wait-online`, et le mot de passe saisi (en aveugle) pendant l'installation était refusé. Pour corriger sans console, j'ai ouvert le disque de la VM **depuis le serveur Proxmox**, VM arrêtée :

```bash
qm stop 103
losetup -fP --show /dev/nvme-vg/vm-103-disk-0      # -> /dev/loop0 (p1, p2, p3)
vgscan && vgchange -ay ubuntu-vg
mount /dev/ubuntu-vg/ubuntu-lv /mnt/vm103

# nouveau mot de passe pour ubuntu
echo 'ubuntu:********' | chroot /mnt/vm103 chpasswd

# clé du professeur + ma clé personnelle
mkdir -p /mnt/vm103/home/ubuntu/.ssh
cat /root/cle-prof.pub /home/B300151505/.ssh/authorized_keys >> /mnt/vm103/home/ubuntu/.ssh/authorized_keys
chown -R --reference=/mnt/vm103/home/ubuntu /mnt/vm103/home/ubuntu/.ssh
chmod 700 /mnt/vm103/home/ubuntu/.ssh
chmod 600 /mnt/vm103/home/ubuntu/.ssh/authorized_keys

# éviter le blocage au démarrage
ln -sf /dev/null /mnt/vm103/etc/systemd/system/systemd-networkd-wait-online.service

umount /mnt/vm103 && vgchange -an ubuntu-vg && losetup -d /dev/loop0
qm start 103
```

Le fichier `authorized_keys` contient :
- `ssh-rsa … b300098957@ramena` : clé du professeur ;
- `ssh-ed25519 …` : ma clé (générée au labo 4).

### 5️⃣ Service SSH

```bash
systemctl status ssh --no-pager
sudo systemctl enable ssh
```

Le service est **active (running)** et le journal affiche `Accepted publickey for ubuntu`. Avec `enable`, il démarre maintenant à chaque démarrage.

![Service SSH actif](images/03-ssh-actif.png)

### 6️⃣ Connexion depuis mon poste

```powershell
ssh ubuntu@10.7.236.169
```

La connexion s'ouvre **sans mot de passe** (clé SSH) sur `ubuntu@arezki-300151505:~$`.

![Connexion SSH par clé](images/04-connexion-ssh.png)

## ⚠️ À l'attention du professeur : conflit d'adresse IP

Le 8 décembre vers 13 h 50, la connexion à ma VM devenait impossible par moments (`Connection timed out`), même depuis le serveur Proxmox. Sur server198, j'ai vérifié qui répondait à mon adresse :

```bash
ip neigh show 10.7.236.169
# 10.7.236.169 dev vmbr0 lladdr 4c:79:6e:f9:03:17 STALE
```

L'adresse MAC qui répondait (`4c:79:6e:f9:03:17`) **n'est pas celle de ma VM** (`bc:24:11:97:87:1c`). Un autre appareil du réseau, probablement un poste du Wi-Fi `cbitlab` qui est sur le même sous-réseau `10.7.236.0/23`, utilise aussi l'adresse **10.7.236.169**. Ça explique les connexions SSH instables des 7 et 8 décembre.

Pour pouvoir continuer, j'ai fixé l'entrée ARP **sur server198 seulement** :

```bash
ip neigh replace 10.7.236.169 lladdr bc:24:11:97:87:1c dev vmbr0 nud permanent
```

![Conflit d'adresse IP](images/05-conflit-ip.png)

Depuis un autre poste, la vérification SSH peut tomber sur l'autre appareil. Si besoin, ma VM est joignable de façon fiable en passant par le serveur :
`ssh -J <compte>@10.7.236.198 ubuntu@10.7.236.169`. Il faudrait peut-être exclure cette adresse de la plage DHCP du Wi-Fi.

## ✅ Résultat

- ✅ VM 103 créée sur 10.7.236.198 (Ubuntu Server 24.04.3)
- ✅ Adresse IP 10.7.236.169/23 assignée
- ✅ SSH actif, activé au démarrage, et accessible avec la clé du professeur
