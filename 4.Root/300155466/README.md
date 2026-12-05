
# 🔐 4.Root : Compte administrateur Proxmox

**Numéro étudiant :** 300155466  
**Cours :** INF1085 – Administration Linux  
**Version :** Proxmox VE 9.2  
**Compte personnel :** B300155466@pam

## 1. Objectif

L'objectif de ce laboratoire est de sécuriser l'accès à Proxmox en utilisant un compte administrateur personnel au lieu du compte root.

## 2. Création du compte Linux

Création de mon utilisateur Linux :

```bash
adduser --allow-bad-names B300155466
```

Vérification du compte :

```bash
id B300155466
```

![Création du compte](images/root1.png)

## 3. Ajout du compte dans Proxmox

```bash
pveum user add B300155466@pam
pveum user list
```

![Liste des utilisateurs](images/root2.png)

## 4. Attribution des droits administrateur

```bash
pveum aclmod / -user B300155466@pam -role Administrator
pveum acl list
```

![Permissions administrateur](images/root3.png)

## 5. Vérification des rôles

```bash
pveum role list
```

![Liste des rôles](images/root4.png.jpeg)

## 6. Vérification finale

```bash
pveum user list
pveum acl list
```
![Vérification finale](images/root5.png.jpeg)


## 7. Connexion SSH par clé

Création d'une clé SSH :

```bash
ssh-keygen -t ed25519
```

Test de connexion après installation de la clé publique :

```bash
ssh B300155466@IP_DU_SERVEUR
```

![Connexion SSH](images/root6.png.jpeg)

## 8. Résultats attendus

- Création d'un compte administrateur personnel.
- Attribution du rôle Administrator.
- Vérification des permissions.
- Sécurisation de la connexion SSH.
- Réservation du compte root aux urgences.

## 9. Conclusion

Ce laboratoire permet de comprendre l'importance des comptes administrateurs individuels pour sécuriser Proxmox et assurer la traçabilité des actions.
