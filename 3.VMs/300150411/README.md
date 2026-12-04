# 300150411 — Rapport de la machine virtuelle Ubuntu

## Résultat

La VM Ubuntu Server du groupe est installée et démarre sur le serveur Proxmox **server197**. Son adresse attribuée par le professeur est configurée de façon statique et vérifiée dans la console.

| Élément | Configuration |
|---|---|
| Nœud Proxmox | `server197` — [10.7.236.197:8006](https://10.7.236.197:8006) |
| VMID / nom | `104` / `bourhane` |
| Système | Ubuntu Server 24.04.5 LTS |
| Processeur | 1 vCPU, type `kvm64` |
| Mémoire | 2 Gio |
| Disque système | 32 Gio |
| Interface réseau | `ens18` sur le pont `vmbr0` |
| Adresse IPv4 | `10.7.236.163/23` |
| Passerelle | `10.7.237.1` |
| DNS configuré | `8.8.8.8` |
| Compte Linux | `ubuntu` |
| SSH | Activé au démarrage et actif sur le port 22 |

Le mot de passe du compte n’est pas enregistré dans ce dépôt.

## Travail réalisé

1. Vérification de la VM `104 (bourhane)` sur le nœud Proxmox `server197`.
2. Résolution de l’erreur de démarrage QEMU liée à la fonction AES non prise en charge par l’hôte : le type de processeur de la VM a été changé de `host` à `kvm64`.
3. Installation d’Ubuntu Server 24.04.5 LTS sur le disque virtuel de 32 Gio, avec LVM et sans chiffrement.
4. Création du compte `ubuntu` et installation d’OpenSSH Server pendant l’installation.
5. Activation du démarrage automatique et démarrage du service SSH avec `sudo systemctl enable --now ssh`.
6. Configuration Netplan de l’adresse attribuée par le professeur : `10.7.236.163/23`, passerelle `10.7.237.1`, DNS `8.8.8.8`. Le réglage a été appliqué depuis la console Proxmox avec `sudo netplan apply`.
7. Ajout de la clé publique fournie par le professeur dans `/home/ubuntu/.ssh/authorized_keys`. Le dossier `.ssh` a les permissions `700` et le fichier de clés `600`.
8. Connexion SSH depuis Windows à `ubuntu@10.7.236.163` vérifiée avec succès.

## Vérifications

Dans Ubuntu, les commandes suivantes ont confirmé la configuration :

```bash
ip -4 addr show ens18
systemctl status ssh --no-pager
wc -l ~/.ssh/authorized_keys
```

L’adresse affichée par `ip -4 addr show ens18` est `10.7.236.163/23`. Le service SSH est indiqué `active (running)` et `enabled`; il écoute sur le port 22. Le fichier `authorized_keys` contient une ligne, soit la clé publique du professeur.

La connexion depuis Windows a été vérifiée avec :

```powershell
ssh ubuntu@10.7.236.163
```

## Captures d’écran

La première capture montre la VM 104 sur le bon nœud avant son premier démarrage; elle était alors à l’état arrêté. Les deux autres captures documentent l’installation et l’adresse appliquée ensuite.

![Création initiale de la VM 104 sur le nœud server197](images/proxmox-vm104-created.png)

![Service SSH actif et à l’écoute sur le port 22](images/ssh-service-active.png)

![Adresse statique 10.7.236.163/23 appliquée à ens18](images/ipv4-163-verified.png)
