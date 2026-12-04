
# Compte personnel sur Proxmox

Lyes Medjahed · 300153676 · Groupe 2

## Objectif

Sécuriser l’accès à Proxmox en utilisant un compte administrateur personnel plutôt que le compte root.

## Compte personnel

- Serveur : server198
- Adresse IP : 10.7.236.198
- Compte Linux : B300153676
- Compte Proxmox : B300153676@pam

### Vérification des comptes

```bash
id B300153676
pveum user list
```

![Vérification des comptes](images/compte-proxmox.png)

## Droits administrateur

Mon compte B300153676@pam possède le rôle Administrator sur la racine /.

```bash
pveum acl list
```

![Droits administrateur](images/role-administrator.png)

## Connexion SSH par clé

J’ai installé ma clé publique Ed25519 dans le fichier ~/.ssh/authorized_keys de mon compte personnel.

La connexion SSH par clé fonctionne sans utiliser le mot de passe du compte. La clé privée est protégée par une passphrase.

![Connexion SSH par clé](images/connexion-ssh-cle.png)

## Connexion à l’interface Web

Je me suis connecté à Proxmox avec mon compte personnel B300153676@pam dans le domaine Linux PAM.

![Connexion à Proxmox](images/connexion-web-proxmox.png)

## Résultat

- [x] Compte Linux personnel fonctionnel
- [x] Compte Proxmox personnel fonctionnel
- [x] Rôle Administrator vérifié
- [x] Connexion SSH par clé réussie
- [x] Connexion à l’interface Web réussie
- [x] Compte root conservé pour les urgences
