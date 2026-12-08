# 🏗️ 3.VMs — Ma machine virtuelle sur Proxmox

| | |
|---|---|
| **Étudiant** | Madjid Bouamara |
| **Matricule** | 300157424 |
| **Cours** | INF1085 — Administration Linux |
| **Serveur Proxmox** | `server56` — [10.7.236.200](https://10.7.236.200:8006) (Proxmox VE 9.2.2) |
| **VM** | **105 — `VM-300157424`** |
| **Accès** | `ssh ubuntu@10.7.236.193` |

---

## 🎯 Objectif

Créer ma propre machine virtuelle Ubuntu Server sur le serveur Proxmox de mon groupe, lui donner une **adresse IP fixe** et la rendre accessible en SSH avec la **clé publique du prof**.

---

## 📋 Résumé de la VM

| Paramètre | Valeur |
|---|---|
| VM ID / Nom | `105` / `VM-300157424` |
| Système | Ubuntu Server **24.04.5 LTS** (noyau 6.8.0-155) |
| Processeur | 1 socket × **2 cœurs**, type **`host`** |
| Mémoire | **4 Gio** |
| Disque | **32 Gio** sur `local-lvm` (VirtIO SCSI single) |
| Réseau | VirtIO, pont `vmbr0` |
| Nom d'hôte | `vm-300157424` |
| Adresse IP | **`10.7.236.193/23`** (statique) |
| Passerelle / DNS | `10.7.237.1` / `8.8.8.8` |
| Utilisateur | `ubuntu` |
| SSH | OpenSSH, clé du prof dans `~/.ssh/authorized_keys` |

---

## 1️⃣ Connexion à Proxmox

Depuis le réseau du labo, j'ouvre `https://10.7.236.200:8006` dans Edge, j'accepte le certificat auto-signé et je me connecte avec le compte du cours (realm *Linux PAM*).

> 💡 Depuis chez moi et depuis le Wi-Fi général du collège (`10.7.140.x`), le serveur ne répond pas : le réseau `10.7.236.0/23` du labo est isolé. Test utilisé :
>
> ```powershell
> Test-NetConnection 10.7.236.200 -Port 8006   # TcpTestSucceeded : True une fois sur le bon réseau
> ```

---

## 2️⃣ Image ISO

L'image `ubuntu-24.04.5-live-server-amd64.iso` est déjà présente dans le stockage `local` → **ISO Images**.

![ISO Ubuntu](images/01-iso-ubuntu.png)

---

## 3️⃣ Création de la VM (Create VM)

| Onglet | Choix |
|---|---|
| General | Node `server56`, VM ID `105`, Name `VM-300157424` |
| OS | ISO `ubuntu-24.04.5-live-server-amd64.iso`, Linux 7.x – 2.6 Kernel |
| System | VirtIO SCSI single, SeaBIOS, **Qemu Agent** coché |
| Disks | `local-lvm`, 32 Gio |
| CPU | 1 socket, 2 cœurs |
| Memory | 2048 Mio (augmentée à 4096 plus tard, voir problème n° 2) |
| Network | `vmbr0`, VirtIO |

![Confirmation](images/02-confirmation-vm.png)

---

## 4️⃣ Installation d'Ubuntu Server

Dans la **Console** de la VM :

| Écran | Choix |
|---|---|
| Langue / clavier | English / **English (US)** (mon clavier est en anglais US) |
| Type | Ubuntu Server |
| **Réseau** | `ens18` → Edit IPv4 → **Manual** |
| Proxy | vide |
| Stockage | Disque entier + **LVM** (racine `/` de 15 Gio, `/boot` de 2 Gio) |
| Profil | `Madjid Bouamara` / `vm-300157424` / `ubuntu` |
| Ubuntu Pro | Skip for now |
| SSH | **Install OpenSSH server** |

Configuration réseau statique :

| Champ | Valeur |
|---|---|
| Subnet | `10.7.236.0/23` |
| Address | `10.7.236.193` |
| Gateway | `10.7.237.1` |
| Name servers | `8.8.8.8` |

![Réseau IP fixe](images/05-reseau-ip-fixe.png)

![Installation terminée](images/06-installation-terminee.png)

Après l'installation, j'ai **retiré l'ISO** (*CD/DVD Drive → Do not use any media*) pour que la VM démarre sur son disque.

![Premier démarrage](images/07-premier-demarrage.png)

---

## 5️⃣ Connexion SSH et clé du prof

Depuis PowerShell sur mon PC :

```powershell
ssh ubuntu@10.7.236.193
```

![Connexion SSH](images/08-connexion-ssh.png)

Ajout de la clé publique du prof :

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
echo "ssh-rsa AAAAB3NzaC1yc2E...LRP5N b300098957@ramena" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
cat ~/.ssh/authorized_keys
```

| Élément | Droits | Pourquoi |
|---|---|---|
| `~/.ssh` | `700` (`drwx------`) | Seul `ubuntu` peut y entrer |
| `authorized_keys` | `600` (`-rw-------`) | SSH refuse la clé si le fichier est lisible par d'autres |

![Clé du prof](images/09-cle-du-prof.png)

---

## 6️⃣ Vérifications

```bash
hostnamectl
ip -4 addr show ens18
ip route
systemctl status ssh --no-pager | head -5
ls -la ~/.ssh
```

![Vérifications](images/10-verifications.png)

| Vérification | Résultat |
|---|---|
| Système | Ubuntu 24.04.5 LTS, virtualisation `kvm` |
| Adresse | `inet 10.7.236.193/23` sur `ens18` |
| Route par défaut | `default via 10.7.237.1 dev ens18 proto static` |
| SSH | `active (running)` |
| Clé | `authorized_keys` présent, droits `600` |

![Matériel final](images/04-materiel-final.png)

---

## 🛠️ Problèmes rencontrés et solutions

### Problème 1 — La VM refuse de démarrer (CPU)

```text
kvm: warning: host doesn't support requested feature: CPUID[eax=01h].ECX.aes [bit 25]
TASK ERROR: start failed: QEMU exited with code 1
```

![Erreur CPU](images/03-erreur-cpu-aes.png)

**Cause :** Proxmox 9 crée les VM avec le type de CPU `x86-64-v2-AES`, qui exige l'instruction **AES-NI**. Les processeurs du serveur (HP ProLiant DL360 G6, Xeon de 2009) ne l'ont pas.

**Solution :** *Hardware → Processors → Type : `host`*. La VM utilise alors exactement les capacités du vrai processeur.

### Problème 2 — L'installation échoue à « installing kernel »

**Cause probable :** avec **2 Gio** de RAM, l'installateur (qui tourne entièrement en mémoire) en manque pendant l'installation du noyau.

**Solution :** arrêt forcé (*Stop* + « Overrule active shutdown tasks »), **Memory → 4096 Mio**, puis nouvelle installation. Elle s'est terminée sans erreur.

### Problème 3 — La VM démarre sur l'ancien disque au lieu de l'installateur

**Solution :** *Options → Boot Order* : `ide2` (CD) avant `scsi0`. Ce changement ne s'applique qu'après un **arrêt complet** (Stop puis Start), pas après un Reset.

### Problème 4 — Le Wi-Fi ne donne pas accès aux serveurs

Le Wi-Fi général du collège (`10.7.140.x`) est isolé du réseau du labo. Une fois connecté au réseau du labo (adresse `10.7.236.220`), `Test-NetConnection` affiche `TcpTestSucceeded : True`.

---

## ✅ Conclusion

Ma VM `VM-300157424` fonctionne sur `server56` avec Ubuntu Server 24.04.5, l'adresse fixe `10.7.236.193` et le service SSH actif. La clé publique du prof est installée dans `~/.ssh/authorized_keys` avec les bons droits. Les problèmes rencontrés (CPU AES, mémoire, ordre de démarrage, réseau isolé) m'ont appris à lire les journaux de tâches de Proxmox et à adapter la configuration d'une VM au matériel réel.
