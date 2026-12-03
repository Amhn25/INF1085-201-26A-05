# 🐧 Ubuntu Server sur Proxmox

- **Cours** · INF1085-201 — Administration Linux
- **Matricule** · 300157330
- **Groupe** · 4

## 🖥️ Configuration de la machine virtuelle

| Élément | Configuration |
|---|---|
| Serveur Proxmox | `server56` |
| Machine virtuelle | `102 (VM-300157330)` |
| Système | Ubuntu Server 24.04.5 LTS |
| Processeur virtuel | 1 socket, 1 cœur, type `x86-64-v2` |
| Mémoire | 2 Gio |
| Disque virtuel | 32 Gio sur `local-lvm` |
| Réseau | VirtIO sur `vmbr0`, interface Ubuntu `ens18` |
| Adresse IPv4 | `10.7.236.190/23` |

Le premier démarrage a échoué parce que le type de processeur `x86-64-v2-AES` exigeait une fonction AES indisponible sur le serveur. J’ai sélectionné `x86-64-v2`, puis la VM a démarré.

## 💿 Installation d’Ubuntu Server

J’ai installé Ubuntu Server avec le partitionnement LVM guidé et le serveur OpenSSH. J’ai ensuite détaché l’ISO du lecteur virtuel et redémarré la VM sur son disque.

![Fin de l’installation d’Ubuntu Server et d’OpenSSH](images/01-installation-ubuntu.png)

## 🔑 Connexion SSH depuis PowerShell

Depuis PowerShell, j’ai ouvert une session avec `ssh ubuntu@10.7.236.190`. L’invite `ubuntu@b300157330:~$` a confirmé la connexion à ma VM.

![Session SSH ouverte depuis PowerShell](images/02-session-ssh.png)

J’ai ajouté la clé publique de l’enseignant à `~/.ssh/authorized_keys` dans le compte `ubuntu`. La commande `ssh-keygen -lf ~/.ssh/authorized_keys` a confirmé que la clé était enregistrée. La connexion avec cette clé reste à tester par l’enseignant.

## 🌐 Vérification du réseau

Depuis ma session SSH, j’ai testé la connexion à la passerelle du labo :

```bash
ping -c 4 10.7.237.1
```

Résultat · **4 paquets envoyés, 4 reçus, 0 % de perte**. La VM a pu joindre la passerelle.

![Vérification de la clé publique et test de la passerelle réussi](images/03-test-passerelle.png)