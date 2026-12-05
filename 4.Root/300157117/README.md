# 🔐 Mon compte administrateur Proxmox

**Étudiant :** Rayan Lounis  
**Matricule :** 300157117  
**GitHub :** [lounisrayan](https://github.com/lounisrayan)  
**Groupe :** 4  
**Cours :** INF1085 — Administration Linux  

---

## 🎯 Objectif

Ne plus travailler avec le compte partagé `root`, mais avec **mon propre compte administrateur** sur le serveur Proxmox du groupe : un utilisateur Linux, un utilisateur Proxmox avec le rôle **Administrator**, et une connexion **SSH par clé**.

| Élément | Valeur |
|---|---|
| Serveur | `server56` — [10.7.236.200](https://10.7.236.200:8006) |
| Utilisateur Linux | `B300157117` |
| Utilisateur Proxmox | `B300157117@pam` |
| Rôle | `Administrator` sur `/` (tout le serveur) |
| Connexion SSH | par clé `ed25519` (sans mot de passe) |

> 💡 **Pourquoi ?** Avec un compte par administrateur, on sait **qui a fait quoi** (le journal des tâches affiche le nom de l'utilisateur), et on peut retirer l'accès d'une personne sans changer le mot de passe `root` de tout le monde.

---

## 1️⃣ Créer l'utilisateur Linux

```bash
adduser --allow-bad-names B300157117
```

- Le mot de passe est demandé deux fois (il ne s'affiche pas).
- `--allow-bad-names` est nécessaire car, par défaut, Debian refuse les noms d'utilisateur avec une **majuscule** (le `B` du compte Boréal).

<img src="images/01-adduser.png" width="75%" alt="adduser">

Vérification :

```bash
id B300157117
# uid=1005(B300157117) gid=1005(B300157117) groups=1005(B300157117),100(users)
```

## 2️⃣ Ajouter l'utilisateur à Proxmox et lui donner les droits

```bash
pveum user add B300157117@pam
pveum aclmod / -user B300157117@pam -role Administrator
```

| Commande | Rôle |
|---|---|
| `pveum user add B300157117@pam` | crée l'utilisateur dans Proxmox, authentifié par **PAM** (le mot de passe Linux) |
| `pveum aclmod / -user ... -role Administrator` | ajoute une règle d'accès (ACL) : rôle **Administrator** sur `/`, donc sur tout le serveur |

Vérification :

```bash
pveum user list | grep B300157117
pveum acl list  | grep B300157117
# | / | Administrator | user | B300157117@pam | 1 |
```

<img src="images/02-pveum-acl.png" width="75%" alt="pveum user list et acl list">

## 3️⃣ Connexion SSH par clé

Ma clé publique (`ma_cle.pub`, créée dans le cours INF1083) est copiée dans le compte :

```bash
mkdir -p /home/B300157117/.ssh
cp /root/rayan.pub /home/B300157117/.ssh/authorized_keys
chown -R B300157117:B300157117 /home/B300157117/.ssh
chmod 700 /home/B300157117/.ssh
chmod 600 /home/B300157117/.ssh/authorized_keys
```

> Les permissions `700` (dossier) et `600` (fichier) sont obligatoires : SSH refuse une clé si d'autres utilisateurs peuvent lire ou modifier ces fichiers.

Test depuis mon PC :

```powershell
ssh -i $HOME\.ssh\ma_cle B300157117@10.7.236.200
```

```bash
whoami && hostname
# B300157117
# server56
```

✅ Aucun mot de passe demandé.

<img src="images/03-ssh-compte.png" width="75%" alt="Connexion SSH avec mon compte">

## 4️⃣ Connexion à l'interface web

Sur **https://10.7.236.200:8006** :

- **Nom d'utilisateur :** `B300157117`
- **Domaine :** *Linux PAM standard authentication*

Je suis connecté en **`B300157117@pam`** (en haut à droite). On voit ma VM **103 (VM-300157117)** et, dans les tâches, sa création, son redimensionnement et son démarrage.

<img src="images/04-interface-web.png" width="90%" alt="Interface web Proxmox">

> ⚠️ Le navigateur affiche « Votre connexion n'est pas privée » parce que Proxmox utilise un **certificat auto-signé**. Sur le réseau privé du laboratoire, on peut continuer.

---

## ✅ Résultat

| Vérification | Résultat |
|---|---|
| Utilisateur Linux `B300157117` | ✅ uid 1005 |
| Utilisateur Proxmox `B300157117@pam` | ✅ |
| ACL `Administrator` sur `/` | ✅ |
| SSH par clé sans mot de passe | ✅ |
| Connexion à l'interface web | ✅ |

## 📝 Conclusion

J'ai maintenant mon propre compte d'administration sur le serveur du groupe. J'ai appris la différence entre l'utilisateur **Linux** (`adduser`) et l'utilisateur **Proxmox** (`pveum`), le rôle des **ACL** pour donner des droits, et l'importance des permissions des fichiers SSH.
