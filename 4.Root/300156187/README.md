# Créer un utilisateur avec droit Administratif sur Proxmox

**Étudiant :** CHILI Idir Islam — 300156187
**Cours :** INF1085-201-26A-05 — Administration Linux
**Serveur :** `10.7.236.199` (server46, groupe 3)

## 🎯 Objectif

Créer un utilisateur personnel avec droits administratifs sur le serveur Proxmox,
afin de ne plus partager le compte `root` entre tous les étudiants.

## 📖 Contexte

Des déconnexions SSH à répétition ont été constatées sur le serveur.
Après consultation du professeur, la cause identifiée : trop de connexions
simultanées sur le même compte `root`. Consigne : chaque étudiant crée son
propre utilisateur avec son ID, avec droits administrateur (via `sudo`).

## 📋 Étapes réalisées

### 1. Création de l'utilisateur

Connecté en `root` (dernière fois), création de l'utilisateur avec mon ID :

```bash
adduser b300156187
```

L'outil demande un mot de passe (à noter et garder), puis des informations
optionnelles (nom complet, etc.) — ignorées avec Entrée, confirmation avec `Y`.

### 2. Attribution des droits administrateur

Ajout de l'utilisateur au groupe `sudo` :

```bash
usermod -aG sudo b300156187
```

Vérification :

```bash
id b300156187
# uid=1001(b300156187) gid=1001(b300156187) groups=1001(b300156187),27(sudo),100(users)
```

Le groupe `sudo` (27) est bien présent. ✔

### 3. Problème rencontré : `sudo` non installé

Premier test avec le nouveau compte :

```bash
sudo ls -lh /var/lib/vz/template/iso/
# -bash: sudo: command not found
```

Le groupe `sudo` existe sur Proxmox VE, mais **le paquet `sudo` n'est pas
installé par défaut**. Installation nécessaire (en root) :

```bash
su -
apt update && apt install -y sudo
exit
```

### 4. Vérification finale

Reconnecté avec le nouveau compte, test des droits admin :

```bash
ssh b300156187@10.7.236.199
sudo qm list   # demande le mot de passe, puis affiche les VMs ✔
```

L'utilisateur `b300156187` dispose désormais des pleins droits administrateur
via `sudo`, sans partager le compte `root`.

### 5. Enregistrement de l'utilisateur dans Proxmox

Commandes exécutées en `root` sur server46 (via SSH). Avant de donner des droits dans Proxmox, il faut enregistrer le compte Linux dans Proxmox (realm `pam`) :

```bash
pveum user add b300156187@pam
# create user failed: user 'b300156187@pam' already exists
```

L'utilisateur existait déjà dans Proxmox — il avait été ajouté avant, mais pas documenté.

### 6. Attribution du rôle Administrator (ACL)

C'est l'étape qui manquait : donner le rôle `Administrator` sur `/` (racine) :

```bash
pveum aclmod / -user b300156187@pam -role Administrator
```

Vérification :

```bash
pveum acl list
```

| path | roleid | type | ugid | propagate |
| --- | --- | --- | --- | --- |
| / | Administrator | user | b300156187@pam | 1 |

La ligne `/ | Administrator | b300156187@pam` est bien présente. ✔

### 7. Autres vérifications Proxmox

```bash
pveum user list
# b300156187@pam, enable 1, realm-type pam ✔

pveum role list
# le rôle Administrator existe, avec tous les droits ✔
```

### 8. Connexion à l'interface Web

Adresse : `https://10.7.236.199:8006`

- User name : `b300156187` (sans `@pam`)
- Realm : `Linux PAM standard authentication`
- Password : le mot de passe Linux du compte

⚠️ Piège rencontré : en tapant `b300156187@pam` dans le champ User name avec le Realm sur PAM, Proxmox ajoute `@pam` une deuxième fois et cherche l'utilisateur `b300156187@pam@pam` — « Login failed ». Le journal l'a confirmé (`journalctl`) : `msg=no such user ('b300156187@pam@pam')`. Il faut taper seulement `b300156187` et laisser le Realm sur PAM.

Le message « No valid subscription » à la connexion est normal (version gratuite).

### 9. Connexion SSH avec clé publique

Création de la paire de clés :

```bash
ssh-keygen -t ed25519
# C:\Users\ISLAM\.ssh\id_ed25519 already exists. Overwrite (y/n)? n
```

La clé ed25519 existait déjà sur le poste — elle a été gardée, pas écrasée.

`ssh-copy-id` n'existe pas sur Windows. La clé publique a été copiée avec :

```cmd
type C:\Users\ISLAM\.ssh\id_ed25519.pub | ssh b300156187@10.7.236.199 "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

Test :

```bash
ssh b300156187@10.7.236.199
# connexion directe, aucun mot de passe demandé ✔
```

### 10. Le compte root

Le compte `root@pam` est conservé uniquement pour le dépannage, la réinitialisation de mots de passe et la maintenance d'urgence. Au quotidien, c'est le compte personnel `b300156187@pam` qui est utilisé.

## ✅ Vérifications

| Test | Résultat |
| --- | --- |
| Utilisateur `b300156187` créé | ✔ |
| Membre du groupe `sudo` (`id`) | ✔ |
| Paquet `sudo` installé | ✔ |
| `sudo qm list` fonctionne avec le nouveau compte | ✔ |
| Utilisateur `b300156187@pam` enregistré dans Proxmox | ✔ |
| Rôle `Administrator` sur `/` (`pveum acl list`) | ✔ |
| Connexion Web en `b300156187@pam` | ✔ |
| SSH sans mot de passe (clé ed25519) | ✔ |

## 📸 Captures d'écran

Les captures sont dans le dossier [`images/`](images/) :

![Création de l'utilisateur](images/Création_doer.png)
![Configuration des droits sudo et vérifications](images/Création_doer_1.png)
![Liste des ACL Proxmox](images/acl_list.png)
![Liste des rôles Proxmox](images/list.png)
![Connexion Web en b300156187@pam](images/web_pam.png)
![Connexion SSH sans mot de passe](images/ssh_sans_mdp.png)

© 2026 Idir Islam Chili — Tous droits réservés
