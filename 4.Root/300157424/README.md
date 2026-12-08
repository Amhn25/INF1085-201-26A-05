# 🔐 4.Root — Mon compte administrateur Proxmox

| | |
|---|---|
| **Étudiant** | Madjid Bouamara |
| **Matricule** | 300157424 |
| **Cours** | INF1085 — Administration Linux |
| **Serveur** | `server56` — [10.7.236.200](https://10.7.236.200:8006) (Proxmox VE 9.2.2) |
| **Mon compte** | **`B300157424@pam`** — rôle **Administrator** sur `/` |

---

## 🎯 Objectif

Arrêter d'utiliser le compte partagé `root@pam` et créer **mon propre compte administrateur** sur Proxmox, avec une connexion SSH par **clé publique**.

| ❌ Mauvaise pratique | ✅ Bonne pratique |
|---|---|
| Tout le monde utilise `root@pam` | Un compte par administrateur (`B300157424@pam`) |
| Mot de passe partagé | Chacun a son mot de passe |
| Impossible de savoir qui a fait quoi | Chaque action est associée à un nom dans les journaux |
| SSH par mot de passe | SSH par clé ed25519 |

---

## 1️⃣ Créer l'utilisateur Linux

Dans **server56 → Shell** (connecté en `root`) :

```bash
adduser B300157424
```

![adduser](images/01-adduser.png)

Vérification :

```bash
id B300157424
# uid=1008(B300157424) gid=1008(B300157424) groups=1008(B300157424),100(users)
```

---

## 2️⃣ Déclarer l'utilisateur dans Proxmox

Le realm **`pam`** utilise le compte et le mot de passe Linux créés juste avant.

```bash
pveum user add B300157424@pam
pveum user list
```

![pveum user add](images/02-pveum-user-add.png)

> 💡 **Problème rencontré :** dans le Shell web de Proxmox, le collage a ajouté les caractères invisibles `^[[200~ … ~` autour de ma commande (*bracketed paste*), ce qui a donné `command not found`. Solution : taper la commande au clavier, ou se connecter en SSH depuis PowerShell, où le collage fonctionne normalement.

---

## 3️⃣ Donner le rôle Administrator

```bash
pveum aclmod / -user B300157424@pam -role Administrator
pveum acl list
```

| path | roleid | type | ugid | propagate |
|---|---|---|---|---|
| `/` | Administrator | user | **B300157424@pam** | 1 |

- **`/`** : les droits s'appliquent à tout le Datacenter ;
- **propagate = 1** : ils sont hérités par tous les objets en dessous (nœuds, VM, stockages).

![acl](images/03-acl-administrator.png)

Les rôles disponibles :

```bash
pveum role list
```

![roles](images/06-roles.png)

---

## 4️⃣ Connexion à l'interface Web avec mon compte

`https://10.7.236.200:8006` → User name `B300157424`, realm **Linux PAM standard authentication**.

En haut à droite, on voit **`B300157424@pam`** au lieu de `root@pam`, et j'ai accès à tout le Datacenter.

![Connexion web](images/04-connexion-web-B300157424.png)

---

## 5️⃣ Connexion SSH par clé publique

Sur mon PC (PowerShell) :

```powershell
# 1. Créer la paire de clés (Entrée 3 fois)
ssh-keygen -t ed25519

# 2. Copier la clé publique sur le serveur
#    (ssh-copy-id n'existe pas sous Windows : on passe par type + ssh)
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh B300157424@10.7.236.200 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"

# 3. Tester
ssh B300157424@10.7.236.200
```

| Fichier | Où | Rôle |
|---|---|---|
| `id_ed25519` | mon PC | **Clé privée**, ne doit jamais être partagée |
| `id_ed25519.pub` | mon PC → serveur | **Clé publique**, copiée dans `~/.ssh/authorized_keys` |

✅ La deuxième connexion se fait **sans mot de passe** :

```text
B300157424@server56:~$ whoami
B300157424
B300157424@server56:~$ hostname
server56
```

![Clé SSH](images/05-cle-ssh-sans-mot-de-passe.png)

---

## 🚨 Le compte root

Le compte `root@pam` est conservé, mais seulement pour :

- 🔧 le dépannage ;
- 🔄 la réinitialisation des mots de passe ;
- 🛠️ la maintenance d'urgence ;
- 🚑 la récupération du système.

---

## ✅ Résultat

| Attendu | Résultat |
|---|---|
| Chaque administrateur possède son propre compte | ✅ `B300157424@pam` |
| Les actions sont traçables | ✅ Les tâches affichent `B300157424@pam` au lieu de `root@pam` |
| Les accès SSH sont sécurisés | ✅ Clé ed25519, connexion sans mot de passe |
| `root` réservé aux urgences | ✅ |
| Proxmox plus sécuritaire | ✅ Droits donnés par ACL |

## 🧠 Conclusion

Avec un compte nominatif, Proxmox sait **qui** a fait chaque action, et on n'a plus besoin de partager le mot de passe `root`. Les ACL (`pveum aclmod`) permettent de donner exactement les droits voulus. Ici, c'est le rôle Administrator, mais on pourrait donner un rôle plus limité, comme `PVEVMUser`, à un utilisateur qui gère seulement ses VM.
