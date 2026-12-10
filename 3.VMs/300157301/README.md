# 🐧 Installation de ma VM Ubuntu
**nom* Abdenour Mehani
**Matricule** · 300157301  
**Groupe** · 4

## 💿 Installation

J’ai installé Ubuntu Server 24.04.5 LTS sur une machine virtuelle Proxmox avec un disque virtuel de 20 Go. J’ai sélectionné le stockage guidé avec LVM et activé OpenSSH pendant l’installation.

![Fin de l’installation Ubuntu avec le bouton de redémarrage](images/installation-ubuntu.png)

## 🌐 Réseau

J’ai configuré l’interface ens18 avec l’adresse statique 10.7.236.189/23. Après le redémarrage, j’ai vérifié le compte, le nom de la machine et l’adresse réseau avec les commandes whoami, hostname et ip -br -4 address show ens18.

![Configuration de l’adresse IPv4 statique](images/configuration-ipv4.png)

![Interface ens18 active avec l’adresse 10.7.236.189/23](images/verification-reseau.png)

## 🔑 Accès SSH

Je me suis connecté à la VM depuis Windows PowerShell avec le compte abdenour. J’ai créé le compte ubuntu prévu pour la correction, puis j’ai vérifié la présence de la clé publique du professeur dans son fichier authorized_keys.

![Vérification de la présence de la clé publique pour le compte ubuntu](images/cle-ssh-professeur-ubuntu.png)
