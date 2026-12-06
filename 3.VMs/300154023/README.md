# 🏗️ 3.VMs — Création de ma machine virtuelle sur Proxmox

**300154023 · INF1085-201 Administration Linux · TSIQ · Groupe 2️⃣**

| 👥 Groupe | 🖥️ Serveur Proxmox | 🆔 VM | 🏷️ Nom | 🔗 Adresse prévue |
|:-:|---|:-:|---|---|
| 2️⃣ | `server198` — [10.7.236.198](https://10.7.236.198:8006) (DL360 G6, S/N USE025N7B5) | **175** | `vm-300154023` | `ubuntu@10.7.236.175` |

## 🎯 Objectif

Créer ma propre machine virtuelle sur le serveur Proxmox de mon groupe, lui donner une **adresse IP fixe** dans le réseau du laboratoire, puis la rendre **accessible en SSH avec la clé du professeur**.

| Étape | État |
|---|:-:|
| 1. Se connecter à l'interface web de Proxmox | ✅ |
| 2. Créer la VM 175 | ✅ |
| 3. Tester l'accès réseau à la VM | ✅ (test fait : la VM ne répond pas encore) |
| 4. Installer Ubuntu Server et fixer l'IP `10.7.236.175` | ⏳ à faire |
| 5. Ajouter la clé SSH du professeur | ⏳ à faire |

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
2. Le navigateur affiche **« Non sécurisé »**. C'est normal : Proxmox utilise un **certificat auto-signé**, que le navigateur ne reconnaît pas. On accepte l'exception pour continuer.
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
| `qemu` | Une **machine virtuelle** KVM/QEMU. L'icône verte ▶ indique qu'elle est démarrée, l'icône grise qu'elle est arrêtée. |
| `storage` | Un espace de stockage : `local` (ISO, modèles), `local-lvm` et `nvme-storage` (disques des VM) |
| `zone` | Le réseau `localnetwork` du serveur |

Plusieurs étudiants du groupe ont déjà créé leur VM sur le même serveur. Chaque VM a un **numéro unique** (VMID). Le mien est **175**, qui correspond à la fin de mon adresse IP (`10.7.236.175`).

---

## 3️⃣ Création de la VM 175

On clique sur **Create VM** (en haut à droite), puis on remplit l'assistant :

| Onglet | Paramètre | Valeur |
|---|---|---|
| **General** | Node / VM ID / Name | `server198` / **`175`** / **`vm-300154023`** |
| **OS** | ISO image | Image Ubuntu Server stockée sur `local` |
| **System** | Contrôleur SCSI | VirtIO SCSI single |
| **Disks** | Stockage / taille | Disque virtuel sur le stockage des VM (`nvme-storage` ou `local-lvm`) |
| **CPU** | Sockets / Cores | 1 / 2 |
| **Memory** | RAM | 2 à 4 Go |
| **Network** | Bridge / modèle | **`vmbr0`** / **VirtIO** |
| **Confirm** | | **Finish** |

<img src="images/04-vm-175-creee.png" alt="VM 175 (vm-300154023) créée, tâche VM 175 - Create OK" width="640">

✅ **Résultat :**
- la ligne **`qemu 175 (vm-300154023)`** apparaît dans la liste des VM ;
- le journal des tâches confirme : **`Nov 26 16:23:33 → 16:23:34 — server198 — root@pam — VM 175 - Create — OK`**.

L'icône de la VM est **grise** et la colonne *Uptime* est vide : la VM est **créée mais pas encore démarrée**.

> 🔌 **Pourquoi le pont `vmbr0` ?** `vmbr0` est un **pont réseau Linux** (*bridge*) relié à la carte physique du serveur. Une VM branchée sur `vmbr0` se comporte comme un ordinateur de plus sur le réseau du labo (`10.7.236.0/23`), avec sa propre adresse IP.

---

## 4️⃣ Test réseau depuis mon poste

<img src="images/05-ping-vm.png" alt="ping 10.7.236.175 : Réponse de 10.7.237.180 : Impossible de joindre l'hôte de destination" width="560">

```text
PS C:\WINDOWS\system32> ping 10.7.236.175

Envoi d'une requête 'Ping'  10.7.236.175 avec 32 octets de données :
Réponse de 10.7.237.180 : Impossible de joindre l'hôte de destination.
Réponse de 10.7.237.180 : Impossible de joindre l'hôte de destination.
Réponse de 10.7.237.180 : Impossible de joindre l'hôte de destination.
Réponse de 10.7.237.180 : Impossible de joindre l'hôte de destination.

Statistiques Ping pour 10.7.236.175:
    Paquets : envoyés = 4, reçus = 4, perdus = 0 (perte 0%),
```

### 🔍 Analyse

| Observation | Explication |
|---|---|
| `Réponse de 10.7.237.180` | Ce n'est **pas** la VM qui répond, mais **mon propre poste** (`10.7.237.180`). |
| `Impossible de joindre l'hôte de destination` | Mon poste et la VM sont dans le même réseau `/23`. Mon poste demande donc directement « qui a l'adresse 10.7.236.175 ? » (requête **ARP**). Personne ne répond, parce que la VM n'est pas démarrée et n'a pas encore d'adresse. |
| `reçus = 4, perte 0%` | **Piège !** Windows compte les messages d'erreur comme des « réponses ». Le test a bien **échoué**. |

➡️ **Conclusion :** la VM existe dans Proxmox, mais elle n'est pas encore joignable. Il faut la démarrer, installer le système et configurer son adresse IP.

---

## 5️⃣ Étapes suivantes : IP fixe et clé du professeur

Ces étapes ne sont **pas encore réalisées**. Voici la démarche prévue pour terminer le laboratoire.

### a) Démarrer la VM et installer Ubuntu Server

VM 175 → **Start** → **Console**. Pendant l'installation, cocher **Install OpenSSH server**. Une fois l'installation terminée : retirer l'ISO (*Hardware → CD/DVD → Do not use any media*) et redémarrer.

### b) Fixer l'adresse IP avec Netplan

Fichier `/etc/netplan/50-cloud-init.yaml` (l'interface VirtIO s'appelle généralement `ens18`) :

```yaml
network:
  version: 2
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - 10.7.236.175/23
      routes:
        - to: default
          via: 10.7.237.1
      nameservers:
        addresses: [8.8.8.8]
```

```bash
sudo netplan apply
ip -4 addr show ens18     # inet 10.7.236.175/23
ip route                  # default via 10.7.237.1
ping -c 4 10.7.237.1      # la passerelle doit répondre
```

| Paramètre | Valeur | Rôle |
|---|---|---|
| Adresse | `10.7.236.175/23` | L'adresse de ma VM dans le tableau de participation |
| Passerelle 🚪 | `10.7.237.1` | Routeur du labo, pour sortir du réseau |
| DNS | `8.8.8.8` | Résolution des noms |

> ⚠️ Avant de fixer l'adresse, il faut vérifier qu'aucune autre machine ne l'utilise déjà (un `ping 10.7.236.175` sans réponse). Sinon, il y aura un **conflit d'adresse IP**.

### c) Ajouter la clé SSH du professeur 🔑

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
nano ~/.ssh/authorized_keys      # coller la ligne « ssh-rsa AAAA... b300098957@ramena » du README du cours
chmod 600 ~/.ssh/authorized_keys
```

Le serveur SSH accepte une connexion si la **clé publique** du client se trouve dans `~/.ssh/authorized_keys`. Le professeur, qui possède la **clé privée** correspondante, pourra alors se connecter sans mot de passe :

```bash
ssh ubuntu@10.7.236.175
```

Les permissions `700` (dossier) et `600` (fichier) sont **obligatoires** : si le fichier est lisible par d'autres utilisateurs, OpenSSH refuse de l'utiliser.

---

## 🧗 Difficultés rencontrées

| # | Problème | Cause | Solution |
|:-:|---|---|---|
| 1 | Avertissement « Non sécurisé » dans le navigateur | Certificat **auto-signé** de Proxmox | Accepter l'exception : le lien reste chiffré en HTTPS |
| 2 | `ping 10.7.236.175` → « Impossible de joindre l'hôte » | VM créée mais **pas démarrée**, sans système ni adresse IP | Démarrer la VM, installer Ubuntu, configurer Netplan |
| 3 | Windows affiche « perte 0 % » alors que le test échoue | Les messages d'erreur ICMP sont comptés comme des réponses | Lire le **contenu** des réponses, pas seulement les statistiques |

---

## 📚 Ce que j'ai appris

- Se connecter à **Proxmox VE** et lire le tableau de bord (nœud, VM `qemu`, stockages)
- Créer une **VM** avec un **VMID** unique et la brancher sur le pont **`vmbr0`**
- Interpréter un `ping` qui échoue : réponse ARP absente et message d'erreur venant de son propre poste
- Préparer la configuration d'une **IP fixe** avec **Netplan** (adresse, passerelle, DNS)
- Comprendre l'authentification **SSH par clé** (`authorized_keys`, permissions 700/600)

---

## 📎 Références

- [Proxmox VE — Qemu/KVM Virtual Machines](https://pve.proxmox.com/wiki/Qemu/KVM_Virtual_Machines)
- [Netplan — Documentation](https://netplan.readthedocs.io/)
- [Ubuntu Server — OpenSSH](https://documentation.ubuntu.com/server/how-to/security/openssh-server/)
