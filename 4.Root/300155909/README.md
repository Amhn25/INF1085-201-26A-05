
# Sécuriser l'accès à Proxmox VE

**Compte administrateur individuel et connexion SSH par clé**

Documentation de laboratoire --- **Rahma Taib**

## Informations du laboratoire

  Élément                  Valeur
  ------------------------ -----------------------------------
  Compte Boréal            `B300155909`
  Compte Proxmox           `B300155909@pam`
  Serveur Proxmox          `server46` --- `10.7.236.199`
  Poste utilisé pour SSH   `ubuntu-sever` --- `10.7.236.180`
  Version observée         `pve-manager 9.2.2`
  Rôle attribué            `Administrator` sur `/`

## Objectif

Utiliser un compte personnel plutôt que de partager `root@pam`, puis
établir une connexion SSH au serveur Proxmox avec une clé. Les comptes
individuels facilitent la traçabilité des actions.

## 1. Vérifier le serveur Proxmox

Connexion administrative au serveur, puis vérification du logiciel et de
l'adresse :

``` bash
ssh root@10.7.236.199
pveversion
ip -br address
```

**Résultat observé :** le serveur s'appelle `server46`,
`pve-manager/9.2.2` est installé et `vmbr0` porte l'adresse
`10.7.236.199/23`.

## 2. Créer et vérifier le compte Linux

Depuis la session `root` sur `server46`, le compte a été créé avec un B
majuscule :

``` bash
adduser --allow-bad-names B300155909
id B300155909
```

Un mot de passe personnel a été défini pendant la création.

**Résultat observé :**

``` text
uid=1006(B300155909) gid=1006(B300155909) groups=1006(B300155909),100(users)
```

## 3. Ajouter le compte et configurer les droits Proxmox

Toujours sur `server46` en tant que `root` :

``` bash
pveum user add B300155909@pam
pveum aclmod / -user B300155909@pam -role Administrator
pveum acl list
```

**Résultat observé dans les ACL :**

``` text
path roleid       type ugid               propagate
/    Administrator user B300155909@pam   1
```

Le rôle `Administrator` sur `/` donne des droits très étendus dans
Proxmox. Il ne donne pas automatiquement des droits `root` ou `sudo`
dans Linux.

## 4. Tester l'interface Web

Ouvrir <https://10.7.236.199:8006> depuis un navigateur ayant accès au
serveur.

Informations de connexion : - **Utilisateur :** `B300155909` - **Realm
:** `Linux PAM` - **Mot de passe :** le mot de passe du compte Linux

**Résultat :** connexion réussie à l'interface Proxmox VE avec le compte
personnel `B300155909@pam`.

## 5. Créer et installer une clé SSH

Ces commandes ont été exécutées depuis la session `rahma` sur
`ubuntu-sever` (`10.7.236.180`) :

``` bash
ssh-keygen -t ed25519
ssh-copy-id -i ~/.ssh/id_ed25519.pub B300155909@10.7.236.199
```

La clé privée a été enregistrée dans `/home/rahma/.ssh/id_ed25519` et la
clé publique dans `/home/rahma/.ssh/id_ed25519.pub`.

La commande de copie a confirmé :

``` text
Number of key(s) added: 1
```

**Sécurité :** ne jamais partager la clé privée. Une phrase secrète peut
être demandée lors de son utilisation. La clé créée sur Ubuntu n'est pas
automatiquement disponible sur le Mac.

## 6. Tester la connexion SSH

Depuis Ubuntu :

``` bash
ssh B300155909@10.7.236.199
```

**Résultat observé :** la session s'ouvre sur le serveur sous le compte
personnel :

``` text
B300155909@server46:~$
```

Le mot de passe du compte distant ne devrait pas être demandé lorsque
l'authentification par clé fonctionne. Selon la configuration, la phrase
secrète de la clé privée peut être demandée.

## 7. Vérifications complémentaires

Depuis une session disposant des permissions nécessaires sur Proxmox :

``` bash
pveum user list
pveum role list
pveum acl list
```

L'ACL a été vérifiée. Les sorties de `pveum user list` et
`pveum role list` n'ont pas été fournies et restent à vérifier si elles
sont exigées par le cours.

## Conclusion

Le compte personnel a été créé, son rôle Proxmox a été confirmé, la
connexion SSH depuis Ubuntu a été testée avec succès et l'accès à
l'interface Web a été confirmé avec le compte `B300155909@pam`.

Le compte `root` doit rester réservé aux opérations qui le nécessitent.

## Preuve finale --- Connexion à Proxmox

La capture d'écran ci-dessous montre l'interface Proxmox ouverte avec le
compte personnel `B300155909@pam`.

La capture d’écran de la connexion réussie est disponible dans le dépôt GitHub sous le nom `proxmox-login-success.png`.

