# 🔐 Compte administrateur personnel dans Proxmox

- **Cours** · INF1085-201 — Administration Linux
- **Matricule** · 300157330
- **Groupe** · 4
- **Serveur Proxmox** · `server56`

## 👤 Création du compte

J’ai créé le compte Linux `B300157330` sur le serveur Proxmox. La commande `id B300157330` a confirmé que le compte existe et que son UID est `1004`.

J’ai ensuite ajouté `B300157330@pam` dans Proxmox et lui ai attribué le rôle `Administrator` sur le chemin `/`, comme demandé dans le labo. La commande `pveum acl list` a confirmé cette attribution.

## 💻 Connexion SSH depuis PowerShell

Je me suis connecté en SSH avec mon compte personnel. La commande `whoami` a affiché `B300157330`.

![Connexion SSH et résultat de whoami](images/connexion-ssh.png)

## 🌐 Connexion à l’interface Proxmox

J’ai ouvert une session Web avec le domaine d’authentification Linux PAM. Le compte `B300157330@pam` apparaît en haut à droite de l’interface.

![Compte personnel connecté à Proxmox](images/connexion-proxmox.png)