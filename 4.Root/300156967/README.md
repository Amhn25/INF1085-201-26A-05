# 4.Root — Compte administrateur individuel

J’ai créé un compte Linux individuel, puis je l’ai ajouté dans Proxmox avec le domaine PAM. Le rôle `Administrator` sur `/` a été confirmé dans les ACL de Proxmox.

- `id` a confirmé l’existence du compte Linux.
- `pveum acl list` a confirmé le rôle et la propagation de l’ACL.
- Le mot de passe du compte a été défini dans la console.

La connexion Web et SSH avec le compte individuel et les captures de remise restent à vérifier.
