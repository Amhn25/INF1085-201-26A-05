# 4.Root — Compte administrateur Proxmox

Yanis Nait Idir · 300157374 · INF1085

## Objectif

Créer un compte administrateur individuel sur `server56` pour associer chaque opération à son auteur. Le compte `root@pam` sert à la maintenance et à la récupération.

## Configuration réalisée

```bash
useradd --create-home --shell /bin/bash B300157374
passwd B300157374
pveum user add B300157374@pam
pveum aclmod / -user B300157374@pam -role Administrator
```

## Vérifications

| Contrôle | Résultat observé |
| --- | --- |
| `id B300157374` | UID et GID 1006 sur `server56` |
| `passwd -S B300157374` | État `P` après la définition du mot de passe |
| `pveum acl list` | Rôle `Administrator` sur `/` pour `B300157374@pam`, avec propagation |
| Connexion Web | Authentification Linux PAM réussie. Le compte apparaît dans l’en-tête de Proxmox. |
| Shell Web | L’ouverture apparaît dans le journal sous le compte individuel. L’invite du Shell a expiré. |
| SSH | Connexion et authentification Ed25519 à valider. |

## Preuve de connexion Web

La capture recadrée montre le compte individuel dans l’en-tête de la session Proxmox.

![Compte B300157374@pam connecté à Proxmox](connexion-proxmox.png)

## Preuve du rôle Administrator

La sortie de `pveum acl list` confirme le rôle `Administrator` sur `/` pour `B300157374@pam`.

![Rôle Administrator attribué à B300157374@pam](role-administrateur.png)
