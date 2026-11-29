
## INF1085 – Administration Linux
### Sujet : Comptes administrateurs Proxmox 


---

## 1. Introduction

Proxmox VE est une plateforme de virtualisation qui permet de gérer des machines virtuelles, des conteneurs et les ressources d'un serveur à partir d'une interface centralisée.

La sécurité des accès est très importante dans un environnement Proxmox. L'utilisation d'un seul compte administrateur, comme `root@pam`, par plusieurs personnes peut entraîner des problèmes de sécurité et rendre difficile l'identification des utilisateurs qui effectuent des modifications.

Dans ce laboratoire, le sujet principal est la création de comptes administrateurs individuels afin d'améliorer la sécurité et la gestion des accès au serveur Proxmox.

## 2. Objectifs du laboratoire

Les objectifs principaux sont :

- Comprendre le fonctionnement des comptes utilisateurs dans Proxmox.
- Créer un utilisateur Linux personnel.
- Ajouter cet utilisateur dans Proxmox VE.
- Attribuer les permissions administratives nécessaires.
- Comprendre le fonctionnement des ACL.
- Préparer une authentification SSH sécurisée.
- Vérifier les comptes et les permissions.
- Appliquer les bonnes pratiques de sécurité.

## 3. Présentation de l'environnement

L'environnement utilisé comme référence pour ce laboratoire est un serveur Proxmox VE.

D'après la capture d'écran du serveur utilisée pour comprendre l'environnement, les informations visibles sont les suivantes :

| Élément | Information |
|---|---|
| Nom du serveur | server197 |
| Adresse IP | 10.7.236.197 |
| Version Proxmox | 9.2.2 |
| Compte affiché | root@pam |
| Processeurs | 16 CPU |
| Mémoire affichée | 62,88 Gio |

Le compte `root@pam` est le compte administrateur principal du système. Il possède des permissions très étendues.

L'objectif du laboratoire est de mettre en place un compte personnel pour éviter de dépendre uniquement de ce compte principal.

## 4. Création d'un utilisateur Linux

La première étape consiste à créer un utilisateur personnel directement sur le système Linux du serveur Proxmox.

La commande à utiliser est :

```bash
adduser b300150411
```

Cette commande permet de créer un nouvel utilisateur Linux.

Le système demande ensuite de définir un mot de passe et quelques informations facultatives.

Pour vérifier la création du compte, on utilise :

```bash
id b300150411
```

Cette commande affiche les informations de l'utilisateur, notamment son UID, son GID et ses groupes.

**Explication :**

Chaque administrateur doit posséder son propre compte. Cela permet de mieux contrôler les accès et d'éviter le partage d'un même identifiant entre plusieurs personnes.

Le nom d'utilisateur est écrit en minuscules afin de respecter les conventions habituelles des comptes Linux.

## 5. Ajout de l'utilisateur dans Proxmox VE

Après la création du compte Linux, il faut déclarer l'utilisateur dans le système de gestion des utilisateurs de Proxmox.

La commande est :

```bash
pveum user add b300150411@pam
```

Le suffixe `@pam` indique que l'authentification utilise le système Linux PAM.

Pour afficher la liste des utilisateurs Proxmox, on utilise :

```bash
pveum user list
```

Cette commande permet de consulter les comptes enregistrés dans Proxmox.

**Explication :**

La création d'un utilisateur Linux et son ajout dans Proxmox sont deux étapes liées, mais différentes. Le compte Linux permet l'authentification sur le système, tandis que l'entrée Proxmox permet de gérer les autorisations dans l'environnement Proxmox.

## 6. Attribution du rôle Administrator

Une fois l'utilisateur ajouté dans Proxmox, il faut lui attribuer un rôle.

La commande utilisée est :

```bash
pveum aclmod / -user b300150411@pam -role Administrator
```

Cette commande attribue le rôle `Administrator` à l'utilisateur sur le chemin racine `/` de Proxmox.

Voici l'explication des éléments de la commande :

- `pveum` : outil de gestion des utilisateurs et des permissions Proxmox.
- `aclmod` : permet de modifier les règles d'accès.
- `/` : représente le niveau racine de Proxmox.
- `-user` : indique l'utilisateur concerné.
- `-role Administrator` : attribue le rôle administrateur.

Le rôle Administrator donne des permissions très étendues. Il doit donc être attribué uniquement aux personnes autorisées.

Pour vérifier les permissions, on utilise :

```bash
pveum acl list
```

Cette commande affiche les règles d'accès configurées dans Proxmox.

**Explication :**

Les ACL (Access Control Lists) permettent de contrôler les actions qu'un utilisateur peut effectuer sur les ressources Proxmox.

## 7. Préparation de l'authentification SSH

SSH signifie Secure Shell. C'est un protocole qui permet de se connecter à distance à un serveur de manière sécurisée.

Sur un ordinateur Windows, on peut vérifier la disponibilité du client SSH avec PowerShell :

```powershell
ssh -V
```

Pour créer une paire de clés SSH, la commande suivante peut être utilisée :

```powershell
ssh-keygen -t ed25519
```

Cette commande génère deux clés :

- La clé privée : elle doit rester secrète sur l'ordinateur de l'utilisateur.
- La clé publique : elle peut être installée sur le serveur pour permettre l'authentification.

Pour afficher la clé publique dans PowerShell :

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub"
```

Après l'installation de la clé publique dans le fichier `authorized_keys` du compte Linux sur le serveur, la connexion peut être testée avec :

```powershell
ssh b300150411@10.7.236.197
```

Cette commande suppose que le serveur indiqué est bien celui attribué à l'utilisateur et qu'il est accessible depuis le réseau utilisé.

**Explication :**

L'utilisation des clés SSH permet de renforcer la sécurité des connexions à distance. Il ne faut jamais communiquer sa clé privée à une autre personne.

## 8. Vérification de la configuration

La vérification est une étape importante après la configuration des comptes et des permissions.

Les commandes suivantes permettent de contrôler les éléments du laboratoire.

**Vérifier l'utilisateur Linux :**

```bash
id b300150411
```

**Afficher les utilisateurs Proxmox :**

```bash
pveum user list
```

**Afficher les rôles disponibles :**

```bash
pveum role list
```

**Afficher les permissions ACL :**

```bash
pveum acl list
```

Ces commandes permettent de vérifier les informations des utilisateurs, les rôles disponibles et les permissions configurées.

Les résultats attendus sont la présence du compte personnel dans les listes correspondantes et l'attribution du rôle Administrator au bon utilisateur.

## 9. Bonnes pratiques de sécurité

Pour améliorer la sécurité d'un serveur Proxmox, plusieurs recommandations doivent être respectées :

1. Créer un compte personnel pour chaque administrateur.
2. Éviter de partager les identifiants du compte `root@pam`.
3. Utiliser des mots de passe robustes.
4. Privilégier les clés SSH pour les connexions à distance.
5. Protéger les clés privées SSH.
6. Vérifier régulièrement les utilisateurs et leurs permissions.
7. Attribuer les rôles uniquement aux personnes autorisées.
8. Conserver le compte `root@pam` pour les opérations de maintenance et les situations d'urgence.

Une bonne gestion des utilisateurs permet de réduire les risques et de mieux contrôler l'accès aux ressources.

## 10. Difficultés rencontrées et limites

Une difficulté concerne l'accès au serveur Proxmox depuis un réseau extérieur au Collège Boréal.

Les adresses IP utilisées dans le laboratoire sont des adresses privées. Elles nécessitent généralement une connexion au réseau de l'établissement ou un accès VPN autorisé.

La capture de référence permet d'identifier le serveur `server197` et sa version de Proxmox, mais elle ne permet pas de confirmer la création d'un compte personnel ni l'attribution des permissions.

Les commandes présentées dans ce rapport constituent donc la procédure technique à appliquer sur le serveur autorisé. Les vérifications doivent être effectuées sur ce serveur pour confirmer les résultats.

## 11. Conclusion

Ce laboratoire permet de comprendre l'importance de la sécurité des comptes administrateurs dans Proxmox VE.

La création d'un compte Linux personnel, son ajout dans Proxmox, l'attribution d'un rôle et la gestion des permissions ACL sont des étapes importantes pour contrôler les accès au serveur.

L'authentification SSH avec une clé Ed25519 constitue également une bonne pratique pour sécuriser les connexions à distance.

En conclusion, l'utilisation de comptes individuels permet d'améliorer la sécurité, la traçabilité et l'administration d'un environnement Proxmox. Le compte `root@pam` doit rester réservé aux opérations nécessitant les privilèges principaux du système.
<image src=images/00099.png width=50% height=50% > </image>

