# Installation de la VM Ubuntu Server

Lyes Medjahed · 300153676 · Groupe 2

## Installation

J’ai installé Ubuntu Server 24.04.3 LTS. La première capture montre l’installation du système sur le disque.

![Installation d’Ubuntu Server](images/installation.png)

## Première connexion

J’ai ouvert une session avec le compte `lyes` sur `ubuntuserver`. La console affiche l’adresse `10.7.237.162` pour l’interface `ens18`.

![Session ouverte sur ubuntuserver](images/connexion.png)

## Vérification de la VM 101

Le [contrôle du 3 décembre](../.scripts/Check.md) identifie ma VM 101 sur l’hôte Proxmox `10.7.236.198`. Il indique un échec de connexion SSH pour `ubuntuserver@10.7.236.174`.

Sur la capture ci-dessus, le compte ouvert est `lyes` et l’adresse affichée pour `ens18` est `10.7.237.162`. C’est l’adresse indiquée par le professeur au laboratoire. L’accès SSH à cette adresse, la passerelle et l’accès avec la clé du professeur restent à vérifier.
