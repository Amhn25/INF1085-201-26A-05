# 🏗️ INF1085 — Création d'une VM Ubuntu Server

**Tarek Akli** · 🆔 300155086 · :octocat: [@ynsakliii](https://github.com/ynsakliii)  
Collège Boréal — Toronto · Techniques des systèmes informatiques · Automne 2026

![Proxmox](https://img.shields.io/badge/Proxmox-9.2.2-E57000?style=for-the-badge&logo=proxmox&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04.3_LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![SSH](https://img.shields.io/badge/SSH-OpenSSH-121011?style=for-the-badge)

## 📑 Table des matières

- [🎯 Objectif](#objectif)
- [🖥️ Configuration de la VM](#configuration)
- [⚙️ Création et installation](#installation)
- [🌐 Configuration réseau](#reseau)
- [💾 Stockage LVM](#stockage)
- [🚀 Premier démarrage](#demarrage)
- [🔐 Connexion SSH](#ssh)
- [🔑 Clé du professeur](#cle)
- [🛠️ Diagnostic](#diagnostic)
- [✅ Résultats](#resultats)
- [💡 Ce que j'ai appris](#apprentissage)

---

<a id="objectif"></a>
## 🎯 Objectif du laboratoire

Créer ma propre machine virtuelle sur le serveur Proxmox du groupe 2, installer Ubuntu Server 24.04 LTS, configurer une adresse IPv4 fixe et accéder à la VM à distance avec SSH. Le laboratoire comprend également l'ajout de la clé publique SSH du professeur.

<a id="configuration"></a>
## 🖥️ Configuration de la VM

| Paramètre | Valeur |
|---|---|
| Groupe | 2 |
| Serveur Proxmox | `server198` — `10.7.236.198:8006` |
| Version Proxmox | 9.2.2 |
| Identifiant / nom de la VM | `105` / `tarek` |
| Système | Ubuntu Server 24.04.3 LTS (amd64) |
| Noyau Linux observé | `6.8.0-155-generic` |
| Processeur | 1 socket, 2 cœurs, type `host` |
| Mémoire | 4096 MiB (4 GiB) |
| Disque | 32 GiB — `nvme-storage` |
| Contrôleur | VirtIO SCSI single |
| BIOS / Machine | SeaBIOS / i440fx |
| Carte réseau | VirtIO — `vmbr0` |
| Discard / IO thread | Activés |
| Firewall de la carte réseau | Activé |
| Option QEMU Agent | Activée dans Proxmox |
| Nom d'hôte Ubuntu | `vm300155086` |
| Utilisateur | `ubuntu` |

L'option QEMU Agent est activée côté Proxmox ; l'installation du paquet dans Ubuntu n'a pas été vérifiée.

<a id="installation"></a>
## ⚙️ Partie 1 — Création et installation

### 1. Choix du système d'exploitation

Dans l'interface Proxmox, j'ai choisi **Create VM**, puis l'image ISO `ubuntu-24.04.3-live-server-amd64.iso` dans le stockage `local`.

![Sélection de l’ISO Ubuntu Server](images/01-iso.png)

### 2. Configuration matérielle et création

J'ai attribué deux cœurs, 4 GiB de RAM et un disque de 32 GiB sur `nvme-storage`. Le pont `vmbr0` permet à la VM de communiquer avec le réseau du collège.

![Résumé de la configuration de la VM 105](images/02-configuration-vm.png)

Après avoir confirmé la configuration, j'ai démarré la VM. Les tâches de création et de démarrage affichent le statut **OK**.

![Création et démarrage réussis de la VM](images/03-creation-vm.png)

### 3. Installation du système

J'ai ouvert la console de la VM 105 et sélectionné la version standard **Ubuntu Server**, sans pilotes supplémentaires. La langue et le clavier ont été configurés en anglais (US).

![Choix du type d’installation Ubuntu Server](images/04-installation-ubuntu.png)

<a id="reseau"></a>
## 🌐 Partie 2 — Configuration réseau

L'installateur avait initialement attribué l'adresse `10.7.237.154/23` par DHCP. J'ai choisi la configuration IPv4 manuelle pour utiliser l'adresse réservée à mon matricule : `10.7.236.176`.

| Paramètre | Valeur constatée |
|---|---|
| Interface | `ens18` |
| Mode | Statique |
| Adresse IPv4 | `10.7.236.176/23` |
| Sous-réseau | `10.7.236.0/23` |
| Masque | `255.255.254.0` |
| Passerelle configurée | `10.7.236.1` |
| DNS | `8.8.8.8`, `1.1.1.1` |

![Adresse IPv4 statique dans l’installateur](images/05-ip-statique.png)

Aucun proxy n'a été renseigné. Le test du miroir canadien d'Ubuntu (`http://ca.archive.ubuntu.com/ubuntu/`) a réussi pendant l'installation.

![Test réussi du miroir Ubuntu](images/06-miroir-ubuntu.png)

### Configuration persistante avec Netplan

Après l'installation, le fichier `/etc/netplan/50-cloud-init.yaml` contient la configuration suivante (présentation reformattée) :

```yaml
network:
  version: 2
  ethernets:
    ens18:
      addresses:
        - 10.7.236.176/23
      nameservers:
        addresses:
          - 8.8.8.8
          - 1.1.1.1
        search: []
      routes:
        - to: default
          via: 10.7.236.1
```

Commandes utilisées pour vérifier le réseau :

```bash
ip a
ip route
sudo cat /etc/netplan/*.yaml
ping -c 4 10.7.237.1
```

Le ping vers `10.7.237.1` a retourné **4 paquets reçus sur 4**, sans perte, avec une latence moyenne de **0,300 ms**. Cette adresse a été testée car elle figurait dans les consignes du laboratoire Proxmox précédent. La route par défaut de ma VM est cependant `10.7.236.1` ; elle a été conservée. Le ping vers la passerelle effectivement configurée reste à documenter séparément.

<a id="stockage"></a>
## 💾 Partie 3 — Configuration du stockage

J'ai utilisé le disque virtuel entier avec LVM, sans chiffrement LUKS. L'installateur a créé un groupe de volumes `ubuntu-vg` et un volume logique `ubuntu-lv`.

| Élément | Taille approximative | Type |
|---|---:|---|
| Disque virtuel | 32 GiB | SCSI |
| `/boot` | 2 GiB | ext4 |
| `/` | 15 GiB | ext4 sur LVM |
| Espace libre du groupe LVM | 15 GiB | Disponible pour extension |

![Partitionnement automatique du disque avec LVM](images/07-stockage-lvm.png)

### Profil utilisateur et installation finale

J'ai configuré le nom d'hôte `vm300155086` et l'utilisateur `ubuntu`. J'ai ignoré Ubuntu Pro, choisi d'installer OpenSSH Server et laissé les logiciels Snap supplémentaires décochés.

Le message **Installation complete!** confirme la fin de l'installation. Le journal montre également l'installation du paquet `openssh-server`.

![Installation Ubuntu et OpenSSH terminée](images/08-installation-terminee.png)

<a id="demarrage"></a>
## 🚀 Partie 4 — Premier démarrage

Après avoir sélectionné **Reboot Now**, l'installateur a demandé de retirer le support d'installation. Dans **Hardware → CD/DVD Drive (ide2)**, j'ai vérifié que l'option **Do not use any media** était sélectionnée, puis j'ai poursuivi le redémarrage.

![Lecteur CD/DVD virtuel sans média](images/09-retrait-iso.png)

Le premier démarrage d'Ubuntu a réussi et la console affiche le nom d'hôte `vm300155086` ainsi que l'invite de connexion.

![Premier démarrage de ma VM Ubuntu](images/10-premier-demarrage.png)

<a id="ssh"></a>
## 🔐 Partie 5 — Vérification du réseau et de SSH

### Vérification du service

```bash
ip a
ip route
ping -c 4 10.7.237.1
sudo systemctl status ssh
sudo systemctl status ssh.socket
sudo ss -tlnp | grep :22
```

| Vérification | Résultat observé |
|---|---|
| IPv4 sur `ens18` | `10.7.236.176/23` |
| Route par défaut | `10.7.236.1` |
| Ping vers `10.7.237.1` | 4/4 reçus, 0 % de perte |
| `ssh.socket` | `active (listening)` et `enabled` |
| Écoute IPv4 | `0.0.0.0:22` |
| Écoute IPv6 | `[::]:22` |

![Vérification réseau et écoute du port SSH 22](images/11-reseau-ping-ssh.png)

### Connexion depuis Windows

Depuis PowerShell sur mon PC, j'ai exécuté :

```powershell
ssh ubuntu@10.7.236.176
```

La connexion a réussi avec mon mot de passe Ubuntu. Le terminal distant affiche `ubuntu@vm300155086:~$`. Le message d'accueil confirme Ubuntu 24.04.3 LTS, le noyau `6.8.0-155-generic` et l'adresse IPv4 attribuée.

![Connexion SSH réussie depuis Windows](images/12-connexion-ssh.png)

<a id="cle"></a>
## 🔑 Partie 6 — Ajout de la clé SSH du professeur

Pour permettre au professeur de se connecter avec sa propre clé privée, j'ai ajouté sa clé publique RSA, disponible dans les [consignes du laboratoire](https://github.com/CollegeBoreal/INF1085-201-26A-05/tree/main/3.VMs#references), au fichier `authorized_keys` de l'utilisateur `ubuntu`.

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
nano ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

Pour vérifier les permissions et la validité de la clé :

```bash
ls -la ~/.ssh
ssh-keygen -lf ~/.ssh/authorized_keys
```

| Vérification | Résultat |
|---|---|
| Dossier `~/.ssh` | `700` (`drwx------`) |
| Fichier `authorized_keys` | `600` (`-rw-------`) |
| Propriétaire | `ubuntu` |
| Type de clé | RSA 2048 bits |
| Commentaire de la clé | `b300098957@ramena` |
| Empreinte | `SHA256:QjsnIAs7R7me0iGwUyFxHcoD4mLZZGfChh3OSCcDTVE` |

![Configuration Netplan, permissions et empreinte de la clé du professeur](images/13-cle-prof.png)

La clé publique est présente et reconnue par `ssh-keygen`. La connexion avec la clé privée correspondante doit être confirmée par le professeur. Aucun mot de passe ni aucune clé privée n'est publié dans ce README.

<a id="diagnostic"></a>
## 🛠️ Partie 7 — Diagnostic et solutions

| Situation observée | Explication et solution |
|---|---|
| Adresse attribuée automatiquement par DHCP | Remplacement par l'adresse IPv4 fixe attribuée à mon matricule. |
| Demande de retrait du support d'installation après redémarrage | Vérification du lecteur virtuel sans média, puis poursuite du démarrage. |
| `ssh.service` initialement inactif | Vérification de `ssh.socket`, qui est actif et écoute le port 22. Le service SSH peut être lancé à la demande. La connexion depuis Windows a ensuite réussi. |
| Passerelle différente de celle du laboratoire précédent | Conservation de la route `10.7.236.1` observée dans Netplan ; le laboratoire 3.VMs ne précise pas de passerelle dans son README principal. |

<a id="resultats"></a>
## ✅ Résultats et bilan

- [x] Création de la VM 105 sur le serveur du groupe 2.
- [x] Installation et premier démarrage d'Ubuntu Server 24.04.3 LTS.
- [x] Configuration de l'adresse statique `10.7.236.176/23`.
- [x] Configuration du stockage LVM.
- [x] Test réseau vers `10.7.237.1` réussi.
- [x] Service SSH disponible sur le port 22.
- [x] Connexion SSH depuis Windows réussie.
- [x] Clé publique du professeur ajoutée et empreinte affichée.
- [x] Documentation des étapes avec captures d'écran.
- [ ] Validation de la connexion par clé privée du professeur.
- [ ] Test spécifique de la passerelle configurée `10.7.236.1`.

### Informations du système lors de la connexion SSH

| Indicateur | Valeur affichée |
|---|---|
| Distribution | Ubuntu 24.04.3 LTS |
| Noyau | `6.8.0-155-generic` |
| Architecture | `x86_64` |
| Utilisation de la mémoire | 5 % |
| Utilisation de `/` | 38,7 % de 14,66 GB |

<a id="apprentissage"></a>
## 💡 Ce que j'ai appris

- Créer une machine virtuelle et lui attribuer des ressources dans Proxmox.
- Installer Ubuntu Server à partir d'une image ISO.
- Comprendre le rôle de LVM et du pont réseau `vmbr0`.
- Configurer une adresse IP statique et lire le fichier Netplan.
- Vérifier les interfaces réseau, les routes et la connectivité.
- Comprendre le fonctionnement de SSH et de l'activation par socket.
- Me connecter à un serveur Linux depuis Windows.
- Ajouter une clé publique SSH et configurer les permissions nécessaires.

---

## 🔗 Références

- [INF1085 — Laboratoire 3.VMs](https://github.com/CollegeBoreal/INF1085-201-26A-05/tree/main/3.VMs)
- [Participation — Groupe 2](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/3.VMs/.scripts/Participation-group2.md)
- [INF1085 — Laboratoire 2.Proxmox](https://github.com/CollegeBoreal/INF1085-201-26A-05/tree/main/2.Proxmox)

---

**Tarek Akli — 300155086**  
Collège Boréal — INF1085 Administration Linux — Groupe 2
