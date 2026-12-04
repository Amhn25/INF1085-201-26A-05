# Projet Root — compte administrateur Proxmox

## Objectif

Créer un compte personnel sur le serveur Proxmox, lui attribuer les droits demandés dans le laboratoire et vérifier l’accès web ainsi que l’accès SSH par clé.

## Environnement

| Élément | Valeur |
|---|---|
| Serveur Proxmox | `server197` |
| Adresse de gestion Proxmox | `10.7.236.197` |
| Version affichée | Proxmox VE 9.2.2 |
| Compte créé | `b300150411` / `b300150411@pam` |

L’adresse `10.7.236.163` est celle de ma VM Ubuntu; elle est distincte de l’adresse de gestion Proxmox `10.7.236.197`.

## Travail réalisé

### 1. Création du compte Linux

Le compte personnel a été créé sur `server197` avec `adduser` :

```bash
adduser b300150411
```

La vérification `id b300150411` a confirmé le compte, avec UID et GID `1005`.

### 2. Ajout du compte dans Proxmox

Le compte PAM a été enregistré dans Proxmox :

```bash
pveum user add b300150411@pam
```

La liste des utilisateurs Proxmox a ensuite montré `b300150411@pam`.

### 3. Attribution et vérification du rôle

Le rôle demandé dans le laboratoire a été appliqué au chemin racine de Proxmox :

```bash
pveum aclmod / -user b300150411@pam -role Administrator
```

La vérification a retourné :

```text
/  Administrator  user  b300150411@pam
```

Le rôle `Administrator` donne des droits très étendus sur Proxmox. Il a été attribué pour cet exercice; en production, il faut accorder uniquement les permissions nécessaires.

### 4. Connexion à l’interface Web

La connexion à `https://10.7.236.197:8006` a réussi avec `b300150411@pam` et le realm **Linux PAM standard authentication**. La capture dans `images/` montre la présence de mon compte dans la liste des utilisateurs Proxmox.

### 5. Connexion SSH avec une clé Ed25519

Une clé Ed25519 déjà présente sur mon poste Windows a été utilisée. Seule la clé publique a été installée dans `~/.ssh/authorized_keys` du compte `b300150411`; la clé privée reste sur mon poste.

La connexion a été vérifiée depuis PowerShell en désactivant l’authentification par mot de passe :

```powershell
ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no -i "$env:USERPROFILE\.ssh\id_ed25519" b300150411@10.7.236.197
```

La session SSH s’est ouverte sous `b300150411@server197` sans demander de mot de passe.

## Résultat

Le compte Linux existe, son identité PAM est enregistrée dans Proxmox, le rôle `Administrator` est appliqué, et les connexions web et SSH par clé ont été vérifiées.

## Preuve

![Compte personnel dans Proxmox](images/01-compte-proxmox.png)

La capture est recadrée pour ne montrer que la ligne de mon compte, sans exposer les comptes des autres étudiants.
