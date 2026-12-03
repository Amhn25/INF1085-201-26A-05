# TP4 – Comptes administrateurs Proxmox : bonnes pratiques

**Nom :** Yahia Benkara  
**Matricule :** 300157275  
**Cours :** INF1085 – Administration Linux

## Objectif

Configurer un compte administrateur individuel sur Proxmox VE afin de limiter l'utilisation quotidienne du compte partagé `root@pam` et de faciliter la traçabilité des actions.

## 1. Création du compte Linux

Sur le serveur `server56` (10.7.236.200), depuis le Shell root :

```bash
adduser B300157275
id B300157275
```

Le mot de passe a été configuré. La saisie des renseignements facultatifs a été interrompue, mais la commande `id` a confirmé la création du compte (UID et GID 1003).

## 2. Ajout à Proxmox et attribution des permissions

```bash
pveum user add B300157275@pam
pveum aclmod / -user B300157275@pam -role Administrator
id B300157275; pveum user list | grep B300157275; pveum acl list | grep B300157275
```

Le compte PAM est actif et possède le rôle `Administrator` sur `/`, avec propagation activée (1).

![Compte et ACL](images/01-compte-et-acl.png)

## 3. Connexion à l'interface Web

J'ai ouvert `https://10.7.236.200:8006` et utilisé mon compte `B300157275` avec le domaine Linux PAM. La connexion a réussi et le compte personnel apparaît en haut à droite.

![Interface Proxmox](images/02-interface-proxmox.png)

## 4. Connexion SSH avec mot de passe

Depuis Windows PowerShell :

```powershell
ssh B300157275@10.7.236.200
```

Après authentification, j'ai vérifié mon identité :

```bash
whoami; id
```

Résultat : `B300157275`, UID 1003, GID 1003.

![Connexion SSH](images/03-connexion-ssh.png)

## 5. Configuration de la clé SSH

J'ai réutilisé ma paire de clés Ed25519 existante. Après avoir quitté la session SSH, j'ai identifié la clé publique et l'ai ajoutée au compte distant :

```powershell
Get-ChildItem "$HOME\.ssh\*.pub"
Get-Content "$HOME\.ssh\id_ed25519.pub" | ssh B300157275@10.7.236.200 "mkdir -p ~/.ssh; chmod 700 ~/.ssh; cat >> ~/.ssh/authorized_keys; chmod 600 ~/.ssh/authorized_keys"
```

La clé privée reste sur mon ordinateur. Seule la clé publique est copiée sur le serveur.

## 6. Test SSH sans mot de passe

```powershell
ssh -o PasswordAuthentication=no -i "$HOME\.ssh\id_ed25519" B300157275@10.7.236.200
```

La connexion a réussi sans demander le mot de passe du compte Linux. J'ai ensuite vérifié l'identité et les permissions :

```bash
whoami; id; ls -ld ~/.ssh ~/.ssh/authorized_keys
```

Le dossier `.ssh` possède les permissions 700 et le fichier `authorized_keys` les permissions 600.

![SSH par clé et permissions](images/04-ssh-par-cle.png)

## 7. Vérifications et limites

La commande `pveum role list | grep Administrator` exécutée depuis mon compte Linux personnel a retourné `pveum: command not found`. La liste complète des rôles n'a donc pas été vérifiée séparément. En revanche, la commande `pveum acl list` exécutée depuis root a confirmé l'attribution du rôle Administrator. Les droits Proxmox ne signifient pas que le compte Linux possède les privilèges root.

## Configuration finale

| Élément | Résultat |
|---|---|
| Serveur | server56 |
| Adresse IP | 10.7.236.200 |
| Compte Linux | B300157275 |
| Compte Proxmox | B300157275@pam |
| Rôle Proxmox | Administrator |
| ACL | / (propagation 1) |
| Connexion Web | Réussie |
| SSH avec mot de passe | Réussi |
| SSH par clé | Réussi |
| Permissions SSH | 700 / 600 |

## Bonnes pratiques et conclusion

Un compte individuel permet de mieux identifier les actions de chaque administrateur. L'authentification par clé réduit la dépendance aux mots de passe pour SSH. Le compte root doit être réservé au dépannage, à la maintenance d'urgence, à la réinitialisation des mots de passe et à la récupération du système. Le compte personnel et les connexions Web et SSH ont été configurés et testés avec succès.

## Références

- [Consignes du professeur](../README.md)
- [Structure de référence : Ouassim Ahmed Benamira](../300150564/README.md)

Les résultats et captures présentés proviennent de mes propres manipulations.
