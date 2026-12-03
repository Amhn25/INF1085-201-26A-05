
# Installation de ma VM Ubuntu Server

Lyes Medjahed · 300153676 · Groupe 2

## Installation et première connexion

J’ai installé Ubuntu Server 24.04.3 LTS sur ma VM 104, nommée ubuntu-300153676.

![Installation Ubuntu](images/installation.png)

## Adresse IP statique

J’ai configuré une adresse IP statique avec Netplan.

- Adresse IP : 10.7.236.174/23
- Passerelle : 10.7.237.1
- Interface : ens18

![Vérification de l'adresse statique](images/ssh-ip-statique.png)

## Accès SSH du professeur

J’ai créé le compte ubuntuserver et installé la clé publique du professeur dans :

`/home/ubuntuserver/.ssh/authorized_keys`

Les permissions du dossier .ssh sont 700 et celles du fichier authorized_keys sont 600.

Le service SSH est actif et l’empreinte de la clé correspond à celle du professeur.

![Clé SSH du professeur](images/cle-prof-ubuntuserver.png)

## Vérification de la connexion SSH

Depuis Windows PowerShell, je me suis connecté avec la commande :

`ssh ubuntuserver@10.7.236.174`

![Connexion SSH réussie](images/connexion-ubuntuserver.png)

## Résultat

La VM 104 est opérationnelle avec une adresse IP statique. Le compte ubuntuserver est accessible par SSH avec un mot de passe et la clé publique du professeur est installée.

La validation de la connexion par clé privée du professeur reste à confirmer.
