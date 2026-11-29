# 🖥️ Installation de Proxmox VE sur un HP ProLiant DL360 G6

**Étudiant :** Rayan Lounis  
**Matricule :** 300157117  
**GitHub :** [lounisrayan](https://github.com/lounisrayan)  
**Groupe :** 4  
**Cours :** INF1085 — Administration Linux  

---

## 🎯 Objectif

Installer l'hyperviseur **Proxmox Virtual Environment (VE)** sur le serveur HP ProLiant DL360 G6 réparé au laboratoire précédent, pour pouvoir ensuite y créer des **machines virtuelles**.

## 🌐 Paramètres réseau du laboratoire

| Paramètre | Valeur |
|---|---|
| Réseau | `10.7.236.0/23` |
| Passerelle | `10.7.237.1` |
| DNS | `8.8.8.8` |
| Interface web Proxmox | `https://<IP-du-serveur>:8006` |

---

## 1️⃣ Démarrage du serveur

Le serveur affiche le logo **HP ProLiant** pendant les tests matériels (POST).

<img src="images/01-demarrage-hp.jpg" width="55%" alt="Démarrage HP ProLiant">

Le POST confirme que les **deux processeurs** sont maintenant détectés :

- `2 Processor(s) detected, 8 total cores enabled`
- `Proc 1 : Intel(R) Xeon(R) CPU E5540 @ 2.53GHz`
- `Proc 2 : Intel(R) Xeon(R) CPU E5540 @ 2.53GHz`
- `16 GB Installed`

<img src="images/02-post-2-processeurs.jpg" width="55%" alt="POST deux processeurs">

## 2️⃣ Vérification dans le BIOS (RBSU)

Avec **F9**, on ouvre le **ROM-Based Setup Utility** pour vérifier le matériel avant l'installation : modèle DL360 G6, **16384 Mo** de mémoire et les deux processeurs à **2,53 GHz**.

<img src="images/03-rbsu.jpg" width="45%" alt="RBSU">

## 3️⃣ Lancement de l'installateur Proxmox

Le serveur démarre sur la **clé USB** (menu **F11** → *USB Drive*). Le menu de Proxmox VE s'affiche ; on choisit **Install Proxmox VE (Graphical)**.

<img src="images/04-menu-installation.jpg" width="55%" alt="Menu d'installation Proxmox">

> 💡 Sur ce vieux serveur, le cours recommande d'ajouter `nomodeset acpi=off` à la ligne `linux` du démarrage (touche **e**, puis **Ctrl+X**) :
> - `nomodeset` : garde un mode d'affichage simple, compatible avec la vieille carte vidéo ;
> - `acpi=off` : désactive l'ACPI, qui pose problème entre ce BIOS de 2009 et un noyau Linux récent.

## 4️⃣ Mot de passe `root` et courriel

L'installateur demande le **mot de passe administrateur `root`** (au moins 8 caractères) et une **adresse courriel** pour les alertes du serveur (échec de sauvegarde, etc.).

<img src="images/05-mot-de-passe-root.jpg" width="55%" alt="Mot de passe root">

Les autres écrans configurent :

- 💽 le **disque cible** (le volume du contrôleur Smart Array) ;
- 🌍 le **pays**, le fuseau horaire et le clavier ;
- 🌐 le **réseau** : nom d'hôte, adresse IP, passerelle `10.7.237.1` et DNS `8.8.8.8`.

## 5️⃣ Premier démarrage

Après l'installation et le redémarrage, Proxmox affiche l'**adresse de l'interface web** et l'invite de connexion du serveur **`server46`**.

<img src="images/06-premier-demarrage.jpg" width="45%" alt="Premier démarrage">

## 6️⃣ Connexion en `root`

On se connecte en **`root`** sur la console. Le système est un **Debian GNU/Linux** avec le noyau Proxmox **`7.0.2-6-pve`**.

```text
server46 login: root
Linux server46 7.0.2-6-pve #1 SMP PREEMPT_DYNAMIC PMX 7.0.2-6 x86_64
root@server46:~#
```

<img src="images/07-connexion-root.jpg" width="55%" alt="Connexion root">

## 7️⃣ Vérification du réseau

On vérifie la configuration réseau puis la connexion avec la passerelle :

```bash
ip route
ping 10.7.237.1
```

- `default via 10.7.237.1 dev vmbr0` : la passerelle passe par le **pont réseau `vmbr0`** créé par Proxmox pour les VMs.
- `10.7.236.0/23 dev vmbr0 ... src 10.7.237.24` : le serveur est bien dans le réseau du laboratoire.
- Le `ping` reçoit toutes les réponses (environ **0,2 ms**) : le réseau fonctionne ✅

<img src="images/08-reseau-ping.jpg" width="55%" alt="ip route et ping">

---

## 🧪 Commandes de vérification

| Commande | Rôle |
|---|---|
| `cat /proc/cmdline` | Voir les paramètres de démarrage du noyau (`nomodeset acpi=off`) |
| `lscpu` | Voir les processeurs, sockets et cœurs |
| `nproc` | Nombre de processeurs logiques détectés |
| `free -h` | Mémoire disponible |
| `lsblk` | Disques et partitions |
| `ip a` / `ip route` | Adresses IP et routes |
| `ping 10.7.237.1` | Tester la passerelle |

## 📝 Conclusion

Proxmox VE est installé sur le serveur HP ProLiant DL360 G6 : les deux processeurs et les 16 Go de mémoire sont reconnus, et le serveur communique avec le réseau du collège. Il est prêt à héberger les **machines virtuelles** de notre groupe, que nous administrerons depuis l'interface web sur le port **8006**.
