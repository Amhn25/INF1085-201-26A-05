# 🔐 INF1085 — 4.Root : Comptes administrateurs Proxmox

**Tarek Akli** · 🆔 300155086 · :octocat: [@ynsakliii](https://github.com/ynsakliii)

Collège Boréal — Toronto · Automne 2026

![Proxmox](https://img.shields.io/badge/Proxmox-9.2.2-E57000?style=for-the-badge&logo=proxmox&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-PAM-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![SSH](https://img.shields.io/badge/SSH-ED25519-333333?style=for-the-badge)

## 📑 Table des matières

- [Objectif](#objectif)
- [Configuration](#configuration)
- [Création du compte Linux](#linux)
- [Déclaration dans Proxmox](#pam)
- [Permissions ACL](#acl)
- [Connexion Web](#web)
- [Clé SSH personnelle](#cles)
- [Connexion SSH](#ssh)
- [Vérifications](#verification)
- [Dépannage et bilan](#bilan)

<a id="objectif"></a>
## 🎯 Objectif

Créer un compte administrateur personnel sur le serveur Proxmox du groupe 2 pour limiter l'utilisation du compte partagé `root@pam`, améliorer la traçabilité des actions et utiliser une authentification SSH par clé publique.

<a id="configuration"></a>
## 🖥️ Configuration

| Élément | Valeur |
|---|---|
| Groupe | 2 |
| Serveur | `server198` |
| Adresse du serveur | `10.7.236.198` |
| Proxmox VE | 9.2.2 |
| Système hôte | Debian GNU/Linux |
| Noyau hôte | `7.0.2-6-pve` |
| Compte Linux | `B300155086` |
| Compte Proxmox | `B300155086@pam` |
| Rôle Proxmox | `Administrator` |
| Poste client | Windows PowerShell 5.1 |
| Authentification SSH | ED25519, clé privée protégée par une phrase secrète |

> Ce laboratoire concerne le serveur physique et non ma VM Ubuntu 105 (`10.7.236.176`).

<a id="linux"></a>
## 👤 1. Création du compte Linux

La connexion SSH initiale avec `root` a été refusée. J'ai donc utilisé le Shell intégré à l'interface Web de Proxmox, dans ma session administrateur autorisée.

```bash
id B300155086
adduser B300155086
id B300155086
```

Le compte n'existait pas avant sa création. J'ai renseigné mon nom et choisi un mot de passe personnel, non publié dans ce document.

Résultat obtenu :

```text
uid=1003(B300155086) gid=1003(B300155086) groups=1003(B300155086),100(users)
```

![Création et vérification du compte Linux](images/01-creation-utilisateur.png)

<a id="pam"></a>
## 🖥️ 2. Déclaration dans Proxmox

```bash
pveum user add B300155086@pam
pveum user list
```

Le compte apparaît dans la liste des utilisateurs avec `enable = 1` et le domaine `pam`. PAM permet à Proxmox de s'appuyer sur l'authentification Linux du serveur.

![Compte personnel déclaré dans Proxmox](images/02-utilisateur-proxmox.png)

<a id="acl"></a>
## 🔑 3. Attribution des permissions ACL

Conformément aux consignes du laboratoire, j'ai attribué le rôle Administrator à mon compte :

```bash
pveum aclmod / -user B300155086@pam -role Administrator
pveum acl list
```

| Chemin | Rôle | Type | Utilisateur | Propagation |
|---|---|---|---|---|
| `/` | Administrator | user | B300155086@pam | 1 |

La propagation applique les permissions aux ressources situées sous le chemin `/`. Ce rôle donne des droits étendus sur Proxmox ; il doit être utilisé uniquement dans le cadre autorisé du laboratoire. Il ne confère pas automatiquement les droits root dans le Shell Linux.

![Vérification du rôle Administrator](images/03-permissions-administrateur.png)

<a id="web"></a>
## 🌐 4. Connexion à l'interface Web

J'ai ouvert une fenêtre InPrivate dans Microsoft Edge pour tester mon compte sans interrompre la session initiale.

| Champ | Valeur |
|---|---|
| Adresse | [https://10.7.236.198:8006](https://10.7.236.198:8006) |
| User name | B300155086 |
| Realm | Linux PAM standard authentication |
| Password | Mot de passe personnel |

Le compte `B300155086@pam` apparaît en haut à droite de l'interface : la connexion est réussie.

![Connexion Web avec mon compte personnel](images/04-connexion-web.png)

<a id="cles"></a>
## 🔐 5. Génération d'une clé SSH personnelle

Depuis PowerShell sur Windows :

```powershell
ssh-keygen -t ed25519 -f "$env:USERPROFILE\.ssh\id_ed25519_boreal"
```

J'ai choisi un nom spécifique pour ne pas écraser une autre paire de clés et protégé la clé privée avec une phrase secrète.

| Fichier | Fonction |
|---|---|
| `id_ed25519_boreal` | Clé privée conservée sur mon PC |
| `id_ed25519_boreal.pub` | Clé publique à transmettre au serveur |

![Génération de la paire de clés ED25519](images/05-generation-cle-ssh.png)

<a id="ssh"></a>
## 💻 6. Installation de la clé publique et connexion SSH

Depuis PowerShell, j'ai transféré uniquement la clé publique vers mon compte personnel :

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519_boreal.pub" | ssh B300155086@10.7.236.198 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

Le mot de passe du compte a été demandé lors du transfert initial. J'ai ensuite testé la connexion avec ma clé :

```powershell
ssh -i "$env:USERPROFILE\.ssh\id_ed25519_boreal" -o IdentitiesOnly=yes -o PasswordAuthentication=no B300155086@10.7.236.198
```

La phrase secrète de ma clé privée a été demandée, mais pas le mot de passe du compte Linux. La connexion a réussi.

```bash
whoami
hostname
```

Résultats : `B300155086` et `server198`.

![Connexion SSH par clé réussie](images/06-connexion-ssh.png)

<a id="verification"></a>
## 🔍 7. Vérification finale

```bash
whoami
hostname
id
ls -ld ~/.ssh
ls -l ~/.ssh/authorized_keys
ssh-keygen -lf ~/.ssh/authorized_keys
```

| Vérification | Résultat observé |
|---|---|
| Utilisateur | B300155086 |
| Serveur | server198 |
| UID / GID | 1003 / 1003 |
| Dossier `.ssh` | `drwx------` (700) |
| Fichier `authorized_keys` | `-rw-------` (600) |
| Propriétaire | B300155086 |
| Algorithme | ED25519, 256 bits |
| Empreinte | Identique à celle générée sur Windows |

![Vérification finale du compte et de la clé SSH](images/07-verification-finale.png)

<a id="bilan"></a>
## 🛠️ Dépannage et bilan

| Problème rencontré | Solution appliquée |
|---|---|
| Connexion SSH initiale avec root refusée | Utilisation du Shell Web Proxmox autorisé, sans modification de la politique SSH |
| Risque d'écraser une clé SSH existante | Utilisation d'un nom de fichier spécifique |
| Transfert de la clé depuis Windows | Utilisation de Get-Content et du tube PowerShell |

### Bonnes pratiques

| Pratique | État |
|---|---|
| Compte Linux personnel créé | ✅ |
| Compte PAM déclaré | ✅ |
| ACL Administrator vérifiée | ✅ |
| Connexion Web personnelle | ✅ |
| Clé privée protégée par phrase secrète | ✅ |
| Connexion SSH par clé | ✅ |
| Permissions SSH vérifiées | ✅ |

Le compte root reste disponible pour la maintenance et les urgences. Je privilégie désormais mon compte personnel. Aucune désactivation globale de l'authentification par mot de passe ou modification des accès des autres étudiants n'a été réalisée.

## 💡 Ce que j'ai appris

- Créer et vérifier un utilisateur Linux avec `adduser` et `id`.
- Comprendre le rôle de PAM et des ACL dans Proxmox.
- Attribuer et vérifier un rôle administrateur avec `pveum`.
- Générer une paire de clés ED25519 et protéger la clé privée.
- Configurer `authorized_keys` avec les bonnes permissions.
- Tester une connexion distante sans mot de passe du compte Linux.
- Distinguer les droits Proxmox des privilèges root sous Linux.

## 🔗 Références

- [Consignes du laboratoire 4.Root](https://github.com/CollegeBoreal/INF1085-201-26A-05/tree/main/4.Root)
- [Participation du groupe 2](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/4.Root/.scripts/Participation-group2.md)

---

**Tarek Akli — 300155086** · Collège Boréal · INF1085 — Administration Linux
