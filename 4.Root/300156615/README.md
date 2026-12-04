\# 4.Root : compte administrateur Proxmox B300156615



\*\*Cours :\*\* INF1085, Administration Linux

\*\*Serveur :\*\* server46 (10.7.236.199), Proxmox VE 9.2.2



\## Objectif



Créer un compte administrateur personnel (`B300156615@pam`) plutôt que d'utiliser `root@pam` pour toutes les actions, afin que chaque action soit traçable et que le mot de passe root ne soit pas partagé.



\## 1. Utilisateur Linux et compte Proxmox



Connexion au serveur en SSH avec `root`, puis création du compte Linux :



`adduser --allow-bad-names B300156615`



L'option `--allow-bad-names` est nécessaire, car le nom commence par une majuscule et `adduser` le refuse autrement (règle `NAME\_REGEX`).



`id B300156615` confirme la création : `uid=1007(B300156615)`.



Ajout du compte dans Proxmox :



`pveum user add B300156615@pam`



`pveum user list`



!\[Création du compte et liste des utilisateurs](images/root3.png)



\## 2. Droits administrateur (ACL)



`pveum aclmod / -user B300156615@pam -role Administrator`



`pveum acl list`



!\[Permission Administrator](images/root4.png)



La liste des permissions montre le chemin `/`, le rôle `Administrator`, le type `user`, l'identifiant `B300156615@pam` et `propagate 1`.



\## 3. Rôles disponibles



`pveum role list`



!\[Liste des rôles](images/root5.png)



Le rôle `Administrator` figure parmi les rôles prédéfinis, avec `GrafanaRead`, `NoAccess` et les rôles `PVE...` (`PVEAdmin`, `PVEAuditor`, `PVEVMAdmin`, `PVEVMUser`).



\## 4. Vérification finale



!\[Utilisateurs et permissions](images/root6.png)



`B300156615@pam` est activé (`enable 1`) et possède le rôle `Administrator` sur `/`.



\## 5. Connexion SSH par clé



Copie de ma clé publique vers le compte, puis connexion :



`type $HOME\\.ssh\\id\_ed25519.pub | ssh B300156615@10.7.236.199 "mkdir -p \~/.ssh \&\& chmod 700 \~/.ssh \&\& cat >> \~/.ssh/authorized\_keys \&\& chmod 600 \~/.ssh/authorized\_keys"`



`ssh B300156615@10.7.236.199`



!\[Connexion SSH sans mot de passe](images/root7.png)



Le mot de passe n'a été demandé qu'une fois, pour copier la clé. La connexion suivante s'est faite directement, sans mot de passe.



\## 6. Problèmes rencontrés et solutions



| # | Problème | Cause | Solution |

|---|---|---|---|

| 1 | `ssh root@10.7.236.199` répondait `Connection refused` | Le service SSH du serveur n'était pas joignable depuis mon PC | Utilisation du Shell de l'interface web, puis SSH rétabli |

| 2 | `adduser` refusait le nom (`NAME\_REGEX`) | Le nom commence par une majuscule | Option `--allow-bad-names` |

| 3 | `qm` et `pveum` introuvables dans une VM | Ces commandes n'existent que sur le serveur Proxmox | Exécution sur `root@server46` |



\## Résultat



\- Compte Linux `B300156615` créé

\- Compte Proxmox `B300156615@pam` créé

\- Rôle `Administrator` accordé sur `/`

\- Connexion SSH par clé, sans mot de passe

\- `root@pam` est réservé au dépannage et aux urgences



\## Conclusion



J'ai appris à créer un compte administrateur individuel sur Proxmox avec `pveum` : un compte par administrateur rend les actions traçables et évite de partager le mot de passe root. J'ai aussi configuré une connexion SSH par clé, plus sûre qu'un mot de passe.

