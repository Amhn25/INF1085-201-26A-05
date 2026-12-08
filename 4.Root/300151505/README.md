# 🔐 Labo 4 : Compte administrateur Proxmox individuel

| | |
|---|---|
| 👤 **Étudiant** | Arezki Aidene |
| 🆔 **Numéro** | 300151505 |
| 📚 **Cours** | INF1085-201 – Administration Linux |
| 🖥️ **Serveur Proxmox** | [10.7.236.198](https://10.7.236.198:8006) |

## 🎯 Objectif

Ne plus utiliser le compte partagé `root@pam` au quotidien. Je crée mon propre compte administrateur `B300151505@pam` pour que mes actions soient traçables, et je me connecte en SSH avec une clé plutôt qu'un mot de passe.

## 📋 Étapes réalisées

### 1️⃣ Création de l'utilisateur Linux (sur le serveur Proxmox, en root)

```bash
adduser B300151505
```

![adduser](images/01-adduser.png)

### 2️⃣ Vérification

```bash
id B300151505
```

![id](images/02-id.png)

### 3️⃣ Ajout de l'utilisateur à Proxmox

Commande équivalente :

```bash
pveum user add B300151505@pam
pveum user list
```

Le terminal web ne prenait pas bien mon clavier. J'ai donc fait cette étape dans l'interface web : **Datacenter → Permissions → Users → Add** (User name `B300151505`, Realm *Linux PAM standard authentication*). Le compte apparaît avec le realm `pam`, activé.

![Liste des utilisateurs Proxmox](images/03-pveum-user-list.png)

### 4️⃣ Droits administrateur

Commande équivalente :

```bash
pveum aclmod / -user B300151505@pam -role Administrator
pveum acl list
```

Dans l'interface : **Datacenter → Permissions → Add → User Permission** (Path `/`, User `B300151505@pam`, Role `Administrator`, Propagate ✅). Ma première tentative avait Propagate à `false`. Je l'ai supprimée et recréée avec `true`, comme pour les autres administrateurs.

![Permissions : B300151505@pam Administrator, propagate true](images/04-pveum-acl-list.png)

### 5️⃣ Connexion à l'interface web

`https://10.7.236.198:8006` — utilisateur `B300151505`, realm **Linux PAM standard authentication**.

![Connexion web avec mon compte](images/05-connexion-web.png)

### 6️⃣ Clé SSH (depuis mon poste)

```powershell
ssh-keygen -t ed25519
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh B300151505@10.7.236.198 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
ssh B300151505@10.7.236.198
```

La clé a été générée dans `C:\Users\atech\.ssh\id_ed25519`. Le mot de passe n'a été demandé qu'une fois, pour copier la clé. La connexion suivante s'ouvre directement sur `B300151505@server198:~$`, sans mot de passe.

![Connexion SSH par clé](images/06-ssh-cle.png)

## 🧠 Pourquoi c'est une bonne pratique

| Méthode | Recommandation |
|---|---|
| Tout le monde sur `root@pam` | ❌ aucune traçabilité, mot de passe partagé |
| Un compte par administrateur | ✅ chaque action est associée à une personne |
| SSH avec clé publique | ✅ pas de mot de passe qui circule |
| `root@pam` | 🚑 seulement pour le dépannage et les urgences |

## ⚠️ Incident à signaler

Le **8 décembre 2026 vers 11 h 12**, pendant ce laboratoire, j'ai **redémarré le serveur `server198` (10.7.236.198) par erreur**. En voulant relancer le Shell de la page du nœud, j'ai cliqué sur le bouton **Reboot** en haut de l'interface, puis j'ai confirmé.

Conséquences :
- Proxmox a arrêté proprement les VM en marche (100, 102, 103, 104, 175, 197, 201), puis a redémarré le serveur.
- Aucune donnée n'a été supprimée.
- Le serveur est revenu vers 11 h 45. Comme toutes les VM étaient arrêtées, je les ai relancées vers 12 h 00 : 100, 102, 103, 104, 175, 197 et 201. Les VM 101 et 200, qui étaient déjà arrêtées avant l'incident, ont été remises à l'arrêt.

Ce que j'en retiens : c'est justement une bonne illustration de ce laboratoire. Avec le compte `root@pam`, un seul clic suffit pour couper le service de tout le groupe. Avec un compte individuel, l'action aurait été tracée à mon nom, et des droits plus limités auraient pu l'empêcher.

## ✅ Résultat

- ✅ Compte `B300151505@pam` créé avec le rôle Administrator
- ✅ Connexion web et SSH avec mon propre compte
- ✅ `root` réservé aux urgences
