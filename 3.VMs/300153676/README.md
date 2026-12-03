# Installation de ma VM Ubuntu Server

Lyes Medjahed · 300153676 · Groupe 2

## Installation et première connexion

J’ai terminé l’installation d’Ubuntu Server et ouvert une session avec le compte `lyes`. La console de la nouvelle VM affiche Ubuntu 24.04.3 LTS, le nom `ubuntu-300153676` et l’adresse `10.7.236.41` sur `ens18`.

![Fin de l’installation Ubuntu](images/installation.png)

![Première connexion sur la nouvelle VM](images/connexion.png)

## Adresse IP et passerelle

J’ai testé `10.7.236.174` avec `arping` avant de l’utiliser. Un premier essai a reçu une réponse. Un [second essai](../../6.Projects/300153676/images/journal-http.png) en a reçu zéro. Pendant la démonstration, `hostname -I` affichait toujours `10.7.236.41`. La configuration Netplan visible ci-dessous utilise DHCP. J’ai ensuite corrigé l’adresse IP. L’adresse finale et la passerelle restent à documenter.

![Premier essai de détection de doublon sur ens18](images/test-adresse.png)

## Accès SSH du professeur

J’ai ajouté la clé publique du professeur dans `~lyes/.ssh/authorized_keys`. Après correction du fichier Netplan, `netplan generate` termine sans erreur et `systemctl is-active ssh` affiche `active`. L’empreinte affichée par `ssh-keygen` correspond à la clé publiée dans les [consignes du labo](../README.md).

![Service SSH actif et empreinte de la clé installée pour lyes](images/cle-prof.png)

Le [contrôle du cours](../.scripts/Check.md) cible `ubuntuserver@10.7.236.174`. L’ancienne VM était documentée à `10.7.237.162`, adresse indiquée au laboratoire. Le compte et l’adresse à utiliser pour la correction de la nouvelle VM restent à confirmer.
