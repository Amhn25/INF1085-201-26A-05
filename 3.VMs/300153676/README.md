# Installation de ma VM Ubuntu Server

Lyes Medjahed · 300153676 · Groupe 2

## Installation et première connexion

J’ai terminé l’installation d’Ubuntu Server et ouvert une session avec le compte `lyes`. La console de la nouvelle VM affiche Ubuntu 24.04.3 LTS, le nom `ubuntu-300153676` et l’adresse `10.7.236.41` sur `ens18`.

![Fin de l’installation Ubuntu](images/installation.png)

![Première connexion sur la nouvelle VM](images/connexion.png)

## Vérification initiale en DHCP

J’ai testé `10.7.236.174` avec `arping` avant de l’utiliser. Un premier essai a reçu une réponse. Un [second essai](../../6.Projects/300153676/images/journal-http.png) en a reçu zéro. Pendant la démonstration, `hostname -I` affichait toujours `10.7.236.41`. La configuration Netplan visible ci-dessous utilise DHCP. La vérification suivante montre l’adresse utilisée par la VM et la route par défaut fournie par DHCP.

```text
$ ip -4 -br addr show ens18
ens18            UP             10.7.236.41/23 metric 100
$ ip route show default
default via 10.7.237.1 dev ens18 proto dhcp src 10.7.236.41 metric 100
```

Avant le passage en IP statique, l’adresse observée sur `ens18` était `10.7.236.41/23` et la passerelle est `10.7.237.1`. Le test `arping` sur `10.7.236.174` vérifie si un équipement répond à cette adresse sans modifier la configuration de la VM.

![Premier essai de détection de doublon sur ens18](images/test-adresse.png)

## Adresse statique et connexion depuis Windows

J’ai désactivé DHCP dans Netplan et accepté la configuration avec `sudo netplan try`. Depuis Windows PowerShell, je me suis connecté avec `ssh lyes@10.7.236.174`. La VM répond sous le nom `ubuntu-300153676`. L’interface `ens18` affiche `10.7.236.174/23` et la route par défaut passe par `10.7.237.1` avec `proto static`.

![Connexion SSH depuis PowerShell et vérification de l’adresse statique et de la passerelle](images/ssh-ip-statique.png)

## Accès SSH du professeur

J’ai ajouté la clé publique du professeur dans `~lyes/.ssh/authorized_keys`. Après correction du fichier Netplan, `netplan generate` termine sans erreur et `systemctl is-active ssh` affiche `active`. L’empreinte affichée par `ssh-keygen` correspond à la clé publiée dans les [consignes du labo](../README.md).

![Service SSH actif et empreinte de la clé installée pour lyes](images/cle-prof.png)

Le [contrôle du cours](../.scripts/Check.md) cible `ubuntuserver@10.7.236.174`. La capture valide la connexion par mot de passe avec le compte `lyes`. La connexion par clé avec le compte `ubuntuserver` reste à vérifier.
