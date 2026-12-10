# Laboratoire 4.Root — Gestion des utilisateurs, privilèges et accès Proxmox VE

**Cours :** INF1085 — Administration système Linux et virtualisation
**Étudiant :** Abdenour (`B300157301` / `300157301`)
**Serveur :** `server56` (`10.7.236.200`)

---

## Objectif du laboratoire

Mettre en place un compte d'administration nominatif sur l'hôte Proxmox VE (`server56`) afin de limiter l'utilisation directe du compte `root`, tout en assurant l'élévation de privilèges via `sudo`, l'attribution des droits d'administration dans Proxmox VE (`Administrator`) et la sécurisation de l'accès SSH.

---

## Étapes réalisées

### 1. Configuration de l'utilisateur système Linux (`B300157301`)
* Vérification et mise à jour des informations du compte système `B300157301` (`uid=1009`, `gid=1009`).
* Ajout de l'utilisateur au groupe `sudo` (`usermod -aG sudo B300157301`) afin d'autoriser l'exécution de commandes privilégiées.
* Contrôle des groupes et des informations système avec `id B300157301` et `/etc/passwd`.

### 2. Création de l'utilisateur Proxmox VE et attribution des ACL
* Déclaration de l'utilisateur `B300157301@pam` dans Proxmox VE sous le domaine d'authentification Linux PAM (`pam`).
* Attribution du rôle **`Administrator`** sur la racine `/` avec propagation (`propagate = 1`) pour permettre la gestion complète du nœud `server56` et de ses machines virtuelles.
* Validation de la configuration avec `pveum user list` et `pveum acl list`.

### 3. Sécurisation de l'accès SSH et vérification `sudo`
* Création du répertoire `/home/B300157301/.ssh` avec les permissions `700` (`drwx------`) et du fichier `authorized_keys` en mode `600` (`-rw-------`), appartenant exclusivement à `B300157301:B300157301`.
* Validation de l'élévation de privilèges depuis le compte `B300157301` (`whoami` → `B300157301`, `sudo whoami` → `root`).

---

## Commandes de vérification

```bash
id B300157301
grep B300157301 /etc/passwd
pveum user list | grep B300157301
pveum acl list | grep B300157301
ls -la /home/B300157301/.ssh
```

---

## Captures d'écran

Toutes les captures d'écran justificatives des étapes réalisées se trouvent dans le dossier [`images/`](images/).
