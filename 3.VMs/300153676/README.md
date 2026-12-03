# Installation de ma VM Ubuntu Server

Lyes Medjahed · 300153676 · Groupe 2

## Installation et première connexion

J’ai terminé l’installation d’Ubuntu Server et ouvert une session avec le compte `lyes`. Au premier démarrage, la console affichait Ubuntu 24.04.3 LTS, le nom `ubuntu-300153676` et l’adresse `10.7.236.41` sur `ens18`.

![Fin de l’installation Ubuntu](images/installation.png)

## Adresse statique et connexion depuis Windows

J’ai désactivé DHCP dans Netplan et accepté la configuration avec `sudo netplan try`. Depuis Windows PowerShell, je me suis connecté avec `ssh lyes@10.7.236.174`. La VM répond sous le nom `ubuntu-300153676`. L’interface `ens18` affiche `10.7.236.174/23` et la route par défaut passe par `10.7.237.1` avec `proto static`.

![Connexion SSH depuis PowerShell et vérification de l’adresse statique et de la passerelle](images/ssh-ip-statique.png)

## Accès SSH du professeur

J’ai ajouté la clé publique du professeur dans `~lyes/.ssh/authorized_keys`. Après correction du fichier Netplan, `netplan generate` termine sans erreur et `systemctl is-active ssh` affiche `active`. L’empreinte affichée par `ssh-keygen` correspond à la clé publiée dans les [consignes du labo](../README.md).

![Service SSH actif et empreinte de la clé installée pour lyes](images/cle-prof.png)

Le [contrôle du cours](../.scripts/Check.md) cible `ubuntuserver@10.7.236.174`. La capture valide la connexion par mot de passe avec le compte `lyes`. La connexion par clé avec le compte `ubuntuserver` reste à vérifier.
