# 🏗️ 3.VMs — Ma machine virtuelle Ubuntu Server sur Proxmox

**300154023 · INF1085-201 Administration Linux · TSIQ · Groupe 2️⃣**

| 👥 Groupe | 🖥️ Serveur Proxmox | 🆔 VM | 🏷️ Nom | 🔗 Accès SSH |
|:-:|---|:-:|---|---|
| 2️⃣ | `server198` — [10.7.236.198](https://10.7.236.198:8006) (DL360 G6, S/N USE025N7B5) | **175** | `vm-300154023` | `ssh ubuntu@10.7.236.175` |

## 🎯 Objectif

Créer ma propre machine virtuelle sur le serveur Proxmox de mon groupe, y installer **Ubuntu Server 24.04 LTS**, lui donner une **adresse IP fixe** avec sa **passerelle**, puis la rendre **accessible en SSH avec la clé du professeur**.

## ✅ Résultat

| Critère | Preuve | État |
|---|---|:-:|
| 🥉 VM créée | VM **175 (`vm-300154023`)** sur `server198` — [§3](#3-création-de-la-vm-175) | ✅ |
| 🥈 Adresse IP assignée | `inet 10.7.236.175/23` + `default via 10.7.237.1` — [§11](#11-vérifications-finales) | ✅ |
| 🥇 Accessible par la clé du prof | `b300098957@ramena` dans `~/.ssh/authorized_keys` (700/600), SSH `active` — [§10](#-ajout-de-la-clé-du-professeur-) | ✅ |
| 🏆 README | Démarche complète, 25 captures, analyse des problèmes | ✅ |

## 📑 Table des matières

1. [Le serveur du groupe 2](#-le-serveur-du-groupe-2)
2. [Connexion à Proxmox](#1-connexion-à-linterface-web-de-proxmox)
3. [Tableau de bord](#2-tableau-de-bord--les-vm-du-groupe)
4. [Création de la VM 175](#3-création-de-la-vm-175)
5. [Premier test réseau (échec attendu)](#4-premier-test-réseau-depuis-mon-poste)
6. [Préparation et démarrage](#5-préparation-et-démarrage-de-la-vm)
7. [Installation d'Ubuntu Server](#6-installation-dubuntu-server-2404)
8. [IP fixe et passerelle](#7-adresse-ip-fixe-et-passerelle-)
9. [Fin d'installation et redémarrage](#8-fin-de-linstallation-et-redémarrage)
10. [Connexion SSH depuis Windows](#9-connexion-ssh-depuis-windows)
11. [Clé du professeur](#-ajout-de-la-clé-du-professeur-)
12. [Vérifications finales](#11-vérifications-finales)
13. [Configuration finale](#-configuration-finale)
14. [Difficultés rencontrées](#-difficultés-rencontrées)

---

## 🗄️ Le serveur du groupe 2

<img src="images/01-rack2-serveurs.png" alt="Tableau du Rack 2 : 4 serveurs Proxmox" width="560">

Les quatre serveurs Proxmox du **Rack 2** ont la même configuration : 64 Go de RAM, 16 processeurs logiques, un volume RAID de 273,4 Go et un SSD NVMe de 1 To. Le **groupe 2** utilise le serveur en position **U27** :

| Élément | Valeur |
|---|---|
| Modèle | HP ProLiant DL360 **G6** |
| Étiquette / S/N | S39 / `USE025N7B5` |
| Interface web | `https://10.7.236.198:8006` |
| Version | **Proxmox VE 9.2.2** |
| Nœud | `server198` |
| Stockages | `local`, `local-lvm`, `nvme-storage` |

---

## 1️⃣ Connexion à l'interface web de Proxmox

<img src="images/02-connexion-proxmox.png" alt="Proxmox VE Login : root, Linux PAM standard authentication" width="560">

1. Dans le navigateur, ouvrir `https://10.7.236.198:8006`.
2. Le navigateur affiche **« Non sécurisé »**. C'est normal : Proxmox utilise un **certificat auto-signé**, que le navigateur ne reconnaît pas. On accepte l'exception : la connexion reste chiffrée en HTTPS.
3. Dans la fenêtre **Proxmox VE Login** :

| Champ | Valeur |
|---|---|
| User name | `root` |
| Password | mot de passe du laboratoire |
| Realm | **Linux PAM standard authentication** (comptes Linux du serveur) |
| Language | English |

> 💡 Le port **8006** est le port HTTPS de l'interface d'administration de Proxmox (service `pveproxy`).

---

## 2️⃣ Tableau de bord : les VM du groupe

<img src="images/03-tableau-de-bord.png" alt="Datacenter server198 : liste des VM du groupe 2" width="640">

La vue **Datacenter → Search** liste tout ce qui tourne sur `server198` :

| Type | Signification |
|---|---|
| `node` | Le serveur physique `server198` (CPU, mémoire, *uptime*) |
| `qemu` | Une **machine virtuelle** KVM/QEMU. Icône verte ▶ = démarrée, icône grise = arrêtée. |
| `storage` | Un espace de stockage : `local` (ISO, modèles), `local-lvm` et `nvme-storage` (disques des VM) |
| `zone` | Le réseau `localnetwork` du serveur |

Chaque VM a un **numéro unique** (VMID). Le mien est **175**, qui correspond à la fin de mon adresse IP (`10.7.236.175`) : on retrouve facilement quelle VM correspond à quelle adresse.

---

## 3️⃣ Création de la VM 175

On clique sur **Create VM** (en haut à droite), puis on remplit l'assistant :

| Onglet | Paramètre | Valeur |
|---|---|---|
| **General** | Node / VM ID / Name | `server198` / **`175`** / **`vm-300154023`** |
| **OS** | ISO image | `ubuntu-24.04.3-live-server-amd64.iso` (stockage `local`) |
| **System** | Contrôleur SCSI | VirtIO SCSI single |
| **Disks** | Stockage / taille | `nvme-storage`, **32 Go** |
| **CPU** | Sockets / Cores | 1 / 2 |
| **Memory** | RAM | **4 Go** |
| **Network** | Bridge / modèle | **`vmbr0`** / **VirtIO** |
| **Confirm** | | **Finish** |

<img src="images/04-vm-175-creee.png" alt="VM 175 (vm-300154023) créée, tâche VM 175 - Create OK" width="640">

✅ La ligne **`qemu 175 (vm-300154023)`** apparaît et le journal des tâches confirme : **`VM 175 - Create — OK`**.

> 🔌 **Pourquoi le pont `vmbr0` ?** `vmbr0` est un **pont réseau Linux** (*bridge*) relié à la carte physique du serveur. Une VM branchée sur `vmbr0` se comporte comme un ordinateur de plus sur le réseau du labo (`10.7.236.0/23`), avec sa propre adresse IP.

---

## 4️⃣ Premier test réseau depuis mon poste

Juste après la création, j'ai testé si la VM répondait :

<img src="images/05-ping-vm.png" alt="ping 10.7.236.175 : Impossible de joindre l'hôte de destination" width="560">

| Observation | Explication |
|---|---|
| `Réponse de 10.7.237.180` | Ce n'est **pas** la VM qui répond, mais **mon propre poste** (`10.7.237.180`). |
| `Impossible de joindre l'hôte de destination` | Mon poste et la VM sont dans le même réseau `/23`. Mon poste demande donc directement « qui a l'adresse 10.7.236.175 ? » (requête **ARP**). Personne ne répond : la VM n'a encore ni système ni adresse. |
| `reçus = 4, perte 0%` | **Piège !** Windows compte les messages d'erreur comme des « réponses ». Le test a bien **échoué**. |

➡️ La VM existe, mais elle est vide. Il faut installer le système et configurer l'adresse IP : c'est la suite.

---

## 5️⃣ Préparation et démarrage de la VM

Avant de démarrer, je vérifie le matériel virtuel dans **VM 175 → Hardware** :

<img src="images/06-hardware-vm-175.png" alt="Hardware de la VM 175 : 4 GiB, 2 cores host, ISO Ubuntu 24.04.3, disque 32G, virtio vmbr0" width="720">

| Matériel | Valeur | Remarque |
|---|---|---|
| Memory | 4.00 GiB | |
| Processors | 2 (1 socket, 2 cores) **[host]** | Type `host` : voir l'encadré ci-dessous |
| SCSI Controller | VirtIO SCSI single | Pilote paravirtualisé, plus rapide |
| CD/DVD Drive (ide2) | `ubuntu-24.04.3-live-server-amd64.iso` | Le support d'installation |
| Hard Disk (scsi0) | `nvme-storage:vm-175-disk-0`, 32G | Sur le SSD NVMe du serveur |
| Network Device (net0) | `virtio=BC:24:11:FA:00:8B`, `bridge=vmbr0` | L'adresse MAC de ma VM |

> ⚙️ **Pourquoi le type de CPU `host` ?** Les serveurs **G6** ont un processeur ancien. Avec le type par défaut (`x86-64-v2-AES`), QEMU exige des instructions que le CPU physique n'a pas toujours, et la VM refuse de démarrer (`host doesn't support requested feature: CPUID...aes`). Le type `host` donne à la VM **exactement** les instructions du vrai processeur, ce qui évite cette erreur.

Ensuite : **Start**, puis **Console**. L'installateur d'Ubuntu démarre :

<img src="images/07-installateur-langue.png" alt="Installateur Ubuntu : choix de la langue" width="560">

---

## 6️⃣ Installation d'Ubuntu Server 24.04

On navigue avec les **flèches**, **Tab** et **Entrée**.

| Écran | Choix | Pourquoi |
|---|---|---|
| Language | **English** | Messages et commandes identiques à la documentation officielle |
| Keyboard | French (Canada) | Mon clavier |
| Type of installation | **Ubuntu Server** (pas *minimized*) | Garde les outils d'administration habituels |
| Network | **IP fixe** (voir [§7](#7-adresse-ip-fixe-et-passerelle-)) | Critère 🥈 |
| Proxy | *(vide)* | Le labo n'utilise pas de proxy |
| Mirror | `http://ca.archive.ubuntu.com/ubuntu/` | Miroir canadien, le plus proche |
| Storage | Use an entire disk + **LVM** | Voir ci-dessous |
| Profile | utilisateur **`ubuntu`**, serveur **`vm-300154023`** | Le prof se connecte en `ubuntu@10.7.236.175` |
| Ubuntu Pro | Skip for now | Pas nécessaire pour le labo |
| SSH | ✅ **Install OpenSSH server** | Indispensable pour l'accès à distance |
| Snaps | aucun | Garder une VM légère |

### 🪞 Test du miroir Ubuntu

<img src="images/11-miroir-ubuntu-ok.png" alt="This mirror location passed tests : ca.archive.ubuntu.com noble" width="560">

**« This mirror location passed tests »** : la VM a téléchargé 252 kB depuis `ca.archive.ubuntu.com` (dépôts **noble** = Ubuntu 24.04). C'est la **première preuve** que l'IP fixe, la passerelle et le DNS configurés au [§7](#7-adresse-ip-fixe-et-passerelle-) fonctionnent : la VM sort sur Internet.

### 💾 Stockage avec LVM

<img src="images/12-stockage-lvm.png" alt="Storage configuration : /boot 2G, / 15G sur ubuntu-vg" width="560">

| Partition du disque de 32 Go | Taille | Rôle |
|---|---|---|
| partition 1 | 1 Mo | *BIOS grub spacer* : nécessaire pour démarrer en mode BIOS (SeaBIOS) |
| partition 2 → `/boot` | 2 Go | Noyau Linux et GRUB (ext4) |
| partition 3 → `ubuntu-vg` | 29,99 Go | Groupe de volumes **LVM** |
| ↳ `ubuntu-lv` → `/` | 15 Go | Système (ext4) |
| ↳ espace libre | 15 Go | Réserve dans le groupe LVM |

> 💡 Ubuntu n'alloue volontairement que la moitié du groupe LVM à `/`. L'avantage de **LVM** : on pourra agrandir `/` plus tard **sans réinstaller ni redémarrer** (`lvextend -r`).

### 👤 Profil et SSH

| Profil | OpenSSH |
|:-:|:-:|
| <img src="images/13-profil-ubuntu.png" alt="Profile : ubuntu / vm-300154023 / ubuntu" width="420"> | <img src="images/14-openssh.png" alt="[X] Install OpenSSH server" width="420"> |

- **Your name** `ubuntu` · **server's name** `vm-300154023` · **username** `ubuntu`. Le mot de passe n'apparaît qu'en étoiles et n'est écrit nulle part.
- **`[X] Install OpenSSH server`** : sans ce paquet, aucune connexion à distance n'est possible.
- *AUTHORIZED KEYS : No authorized key* : normal, la clé du prof est ajoutée après l'installation ([§10](#-ajout-de-la-clé-du-professeur-)).

<img src="images/15-snaps.png" alt="Featured server snaps : aucun coché" width="420">

Aucun *snap* sélectionné : la VM reste légère et ne contient que ce qui est demandé.

---

## 7️⃣ Adresse IP fixe et passerelle 🚪

### Pourquoi le DHCP ne suffit pas

<img src="images/08-reseau-dhcp.png" alt="ens18 en DHCPv4 : 10.7.236.162/23" width="560">

Par défaut, la carte **`ens18`** (le nom de la carte VirtIO dans Ubuntu) a reçu automatiquement par **DHCP** l'adresse **`10.7.236.162/23`**.

⚠️ **Problème** : dans le tableau de participation, la `.162` est l'adresse réservée à **un autre étudiant**. Une adresse DHCP est donnée « au hasard » parmi les adresses libres et **peut changer** à chaque redémarrage. Le professeur, lui, cherche ma VM à la **`.175`**. Il faut donc une **adresse statique**.

### Configuration manuelle

**ens18 → Edit IPv4 → IPv4 Method : Manual**

<img src="images/09-ipv4-manuelle.png" alt="Edit ens18 IPv4 configuration : Manual" width="560">

| Champ | Valeur | Explication |
|---|---|---|
| Subnet | `10.7.236.0/23` | Réseau du labo : `/23` = 512 adresses, de `10.7.236.0` à `10.7.237.255` |
| Address | `10.7.236.175` | Mon adresse réservée (= VMID 175) |
| Gateway 🚪 | `10.7.237.1` | Le routeur du labo, pour sortir du réseau |
| Name servers | `8.8.8.8` | DNS de Google, pour résoudre les noms (`ca.archive.ubuntu.com`…) |

<img src="images/10-ip-statique-175.png" alt="ens18 : static 10.7.236.175/23" width="560">

✅ L'interface affiche maintenant **`static 10.7.236.175/23`**.

> 📝 L'installateur écrit cette configuration dans **Netplan** (`/etc/netplan/50-cloud-init.yaml`). Elle est équivalente à :
>
> ```yaml
> network:
>   version: 2
>   ethernets:
>     ens18:
>       dhcp4: false
>       addresses: [10.7.236.175/23]
>       routes:
>         - to: default
>           via: 10.7.237.1
>       nameservers:
>         addresses: [8.8.8.8]
> ```

---

## 8️⃣ Fin de l'installation et redémarrage

| Installation en cours | Installation terminée |
|:-:|:-:|
| <img src="images/16-installation.png" alt="Installing system" width="420"> | <img src="images/17-installation-terminee.png" alt="Installation complete!" width="420"> |

Le journal confirme notamment `installing openssh-server`, `apply networking config` et `downloading and installing security updates`. Ensuite : **Reboot Now**.

### Retirer l'ISO

<img src="images/18-retirer-cdrom.png" alt="Failed unmounting cdrom.mount - Please remove the installation medium, then press ENTER" width="560">

Ubuntu demande **« Please remove the installation medium, then press ENTER »**. Les lignes rouges `[FAILED] Failed unmounting cdrom.mount` ne sont pas graves : le CD virtuel est encore « dans le lecteur ».

**Hardware → CD/DVD Drive (ide2) → Do not use any media** :

<img src="images/19-cdrom-retire.png" alt="CD/DVD Drive (ide2) : none,media=cdrom" width="720">

✅ `none,media=cdrom` : l'ISO est retirée. Sans cette étape, la VM pourrait redémarrer **sur l'installateur** au lieu du système installé. Puis **Entrée** dans la console.

### Premier démarrage

<img src="images/20-premier-demarrage.png" alt="Ubuntu 24.04.3 LTS vm-300154023 tty1, cloud-init SSH host keys" width="640">

**`Ubuntu 24.04.3 LTS vm-300154023 tty1`** : le système démarre. Au premier démarrage, **cloud-init** génère les **clés d'hôte SSH** du serveur et affiche leurs empreintes, dont :

```text
256 SHA256:WNK/Y5U37cv5SGD7kisoS0g6lGdHcpKt4Z+TfFVvk/c root@vm-300154023 (ED25519)
```

Je garde cette empreinte : elle sert au [§9](#9-connexion-ssh-depuis-windows).

<img src="images/21-connexion-console.png" alt="Welcome to Ubuntu 24.04.3 LTS, IPv4 address for ens18: 10.7.236.175" width="640">

Connexion avec `ubuntu` : le message d'accueil affiche **`IPv4 address for ens18: 10.7.236.175`** ✅

---

## 9️⃣ Connexion SSH depuis Windows

Depuis **PowerShell** sur mon poste :

```powershell
ssh ubuntu@10.7.236.175
```

<img src="images/22-ssh-empreinte.png" alt="ED25519 key fingerprint is SHA256:WNK/Y5U37cv5SGD7kisoS0g6lGdHcpKt4Z+TfFVvk/c" width="640">

### 🔐 Vérification de l'empreinte

À la première connexion, SSH ne connaît pas encore le serveur et affiche son empreinte :

| Source | Empreinte ED25519 |
|---|---|
| Console de la VM (cloud-init, [§8](#premier-démarrage)) | `SHA256:WNK/Y5U37cv5SGD7kisoS0g6lGdHcpKt4Z+TfFVvk/c` |
| PowerShell (`ssh`) | `SHA256:WNK/Y5U37cv5SGD7kisoS0g6lGdHcpKt4Z+TfFVvk/c` |

Les deux sont **identiques** : je parle bien à **ma** VM, et non à une machine qui se ferait passer pour elle (attaque de l'**homme du milieu**, *man-in-the-middle*). Je peux répondre `yes` en confiance. L'empreinte est alors enregistrée dans `C:\Users\<moi>\.ssh\known_hosts`, et SSH m'avertira si elle change un jour.

<img src="images/24-ssh-powershell-ok.png" alt="Welcome to Ubuntu 24.04.3 LTS via SSH, ubuntu@vm-300154023:~$" width="640">

✅ Connecté en SSH : `ubuntu@vm-300154023:~$`. Le `ping` qui échouait au [§4](#4-premier-test-réseau-depuis-mon-poste) est maintenant remplacé par une vraie connexion.

> ⛔ Le message *New release '26.04.1 LTS' available* est ignoré **volontairement** : le labo demande Ubuntu **24.04 LTS**, et une mise à niveau majeure n'est pas une opération à faire sans raison sur un serveur.

---

## 🔟 Ajout de la clé du professeur 🔑

Dans la session SSH :

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
echo 'ssh-rsa AAAAB3NzaC1yc2E...ryYkYBFWvvLRP5N b300098957@ramena' >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

*(clé complète copiée depuis le [README du cours](../README.md#references))*

| Commande | Rôle |
|---|---|
| `mkdir -p ~/.ssh` | Crée le dossier SSH de l'utilisateur `ubuntu` s'il n'existe pas |
| `chmod 700 ~/.ssh` | `drwx------` : seul `ubuntu` peut entrer dans le dossier |
| `echo '…' >> authorized_keys` | **Ajoute** la clé publique à la fin du fichier (`>>` ajoute, `>` écraserait) |
| `chmod 600 authorized_keys` | `-rw-------` : seul `ubuntu` peut lire et écrire le fichier |

### Comment fonctionne l'authentification par clé

1. Le professeur possède une **paire de clés** : une **clé privée**, qui reste secrète sur son poste (`ramena`), et une **clé publique** (`ssh-rsa AAAA…`), qu'il peut distribuer.
2. Quand il se connecte, le serveur SSH de ma VM cherche sa clé publique dans `/home/ubuntu/.ssh/authorized_keys`.
3. Le serveur lui envoie un **défi** que seule la clé privée correspondante peut signer. Si la signature est valide, la connexion est acceptée, **sans mot de passe**.

> ⚠️ Les permissions **700 / 600 sont obligatoires**. Avec l'option `StrictModes` (activée par défaut), OpenSSH **ignore** un `authorized_keys` modifiable par d'autres utilisateurs, car quelqu'un pourrait y ajouter sa propre clé.

---

## 1️⃣1️⃣ Vérifications finales

```bash
ls -ld ~/.ssh ; ls -l ~/.ssh/authorized_keys
tail -c 40 ~/.ssh/authorized_keys
ip -4 addr show ens18 | grep inet
ip route | grep default
ping -c 3 10.7.237.1
systemctl is-active ssh
```

<img src="images/25-verifications-finales.png" alt="Vérifications : permissions, clé, IP, route, ping, ssh active" width="720">

| Vérification | Résultat obtenu | Verdict |
|---|---|:-:|
| Permissions du dossier | `drwx------ ubuntu ubuntu /home/ubuntu/.ssh` | ✅ 700 |
| Permissions de la clé | `-rw------- ubuntu ubuntu 399 authorized_keys` | ✅ 600 |
| Clé du prof présente | `…ryYkYBFWvvLRP5N b300098957@ramena` | ✅ 🔑 |
| Adresse IP | `inet 10.7.236.175/23 brd 10.7.237.255 scope global ens18` | ✅ 🔗 |
| Passerelle | `default via 10.7.237.1 dev ens18 proto static` | ✅ 🚪 |
| Ping passerelle | `3 packets transmitted, 3 received, 0% packet loss` (~0,28 ms) | ✅ |
| Service SSH | `active` | ✅ |

> 💡 `proto static` confirme que la route par défaut vient de la configuration manuelle, et non du DHCP. `brd 10.7.237.255` est l'adresse de *broadcast* du réseau `/23`. Le **TTL de 255** du ping montre que la passerelle est un équipement réseau directement voisin (aucun saut de routeur).

**Test du professeur** : depuis son poste, `ssh ubuntu@10.7.236.175` doit ouvrir une session **sans demander de mot de passe**.

---

## 📋 Configuration finale

| Composant | Valeur |
|---|---|
| Serveur Proxmox | `server198` — 10.7.236.198 — Proxmox VE 9.2.2 |
| VM | **175** — `vm-300154023` |
| Système | **Ubuntu Server 24.04.3 LTS** (noyau 6.8.0-155-generic) |
| CPU / RAM | 2 cœurs (`host`) / 4 Go |
| Disque | 32 Go sur `nvme-storage` — `/boot` 2 Go + LVM `ubuntu-vg` (`/` 15 Go) |
| Carte réseau | VirtIO `BC:24:11:FA:00:8B` sur `vmbr0` → `ens18` |
| Adresse IP | **`10.7.236.175/23`** (statique) |
| Passerelle | **`10.7.237.1`** |
| DNS | `8.8.8.8` |
| Utilisateur | `ubuntu` |
| SSH | OpenSSH, port 22, `active` |
| Clé autorisée | `b300098957@ramena` (professeur) |
| Empreinte du serveur (ED25519) | `SHA256:WNK/Y5U37cv5SGD7kisoS0g6lGdHcpKt4Z+TfFVvk/c` |

---

## 🧗 Difficultés rencontrées

| # | Problème | Cause | Solution |
|:-:|---|---|---|
| 1 | Avertissement « Non sécurisé » | Certificat **auto-signé** de Proxmox | Accepter l'exception : le lien reste chiffré en HTTPS |
| 2 | `ping 10.7.236.175` → « Impossible de joindre l'hôte », mais « perte 0 % » | VM sans système ni IP ; Windows compte les erreurs ICMP comme des réponses | Lire le **contenu** des réponses. Le test réussit après l'installation |
| 3 | Risque d'échec au démarrage sur un serveur **G6** | Type de CPU par défaut trop récent pour le processeur physique | CPU de type **`host`** |
| 4 | Le DHCP donne `10.7.236.162`, l'adresse d'un autre étudiant | Le DHCP attribue n'importe quelle adresse libre | **IP statique** `10.7.236.175/23` + passerelle `10.7.237.1` |
| 5 | `[FAILED] Failed unmounting cdrom.mount` au redémarrage | L'ISO est encore branchée | **Do not use any media**, puis Entrée |
| 6 | Le texte de cloud-init s'affiche par-dessus `login:` | Messages du premier démarrage écrits sur la console | Appuyer sur **Entrée** pour réafficher l'invite |
| 7 | `Connection closed by 10.7.236.175 port 22` (voir ci-dessous) | Le mot de passe a été tapé **plus de 2 minutes** après l'invite : SSH coupe la connexion (`LoginGraceTime 120`) | Relancer `ssh` et taper le mot de passe sans attendre |

<img src="images/23-ssh-connexion-fermee.png" alt="Connection closed by 10.7.236.175 port 22" width="560">

> Ce n'est **pas** un refus du mot de passe : dans ce cas, SSH aurait affiché `Permission denied, please try again.` Ici, le serveur a simplement fermé une connexion restée trop longtemps sans authentification. C'est une protection contre les connexions laissées ouvertes à l'infini.

---

## 📚 Ce que j'ai appris

- Lire et préparer le **matériel virtuel** d'une VM Proxmox (CPU `host`, VirtIO, pont `vmbr0`, ISO)
- Installer **Ubuntu Server 24.04** : partitionnement **LVM**, utilisateur, **OpenSSH**
- Pourquoi un serveur a besoin d'une **IP statique** plutôt que d'une adresse DHCP, et comment la configurer (adresse, `/23`, passerelle, DNS, **Netplan**)
- Interpréter correctement un `ping` qui échoue sous Windows
- **Vérifier l'empreinte** d'un serveur SSH avant de lui faire confiance (*man-in-the-middle*)
- L'authentification SSH **par clé** : clé publique / clé privée, `authorized_keys`, permissions **700/600**
- Diagnostiquer une déconnexion SSH (`LoginGraceTime`) et la distinguer d'un mauvais mot de passe

---

## 📎 Références

- [README du cours — 3.VMs (clé du professeur)](../README.md)
- [Proxmox VE — Qemu/KVM Virtual Machines](https://pve.proxmox.com/wiki/Qemu/KVM_Virtual_Machines)
- [Ubuntu Server — Installation](https://documentation.ubuntu.com/server/tutorial/basic-installation/)
- [Netplan — Documentation](https://netplan.readthedocs.io/)
- [Ubuntu Server — OpenSSH](https://documentation.ubuntu.com/server/how-to/security/openssh-server/)
- [`man sshd_config`](https://man.openbsd.org/sshd_config) — `LoginGraceTime`, `StrictModes`, `AuthorizedKeysFile`
