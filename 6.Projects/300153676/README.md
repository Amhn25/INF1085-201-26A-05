# RestoManager sur Ubuntu Server

Lyes Medjahed · 300153676 · Groupe 2

## Tableau de bord

J’ai lancé RestoManager sur ma VM Ubuntu. Depuis le réseau du laboratoire, l’application est accessible à l’adresse `http://10.7.236.174:8080`.

Le tableau de bord affiche les commandes, le chiffre d’affaires, les tables disponibles et les plats au menu.

![Tableau de bord de RestoManager](images/page-web.png)

## Vérification de l’adresse de ma VM

Depuis Windows PowerShell, j’ai vérifié le nom de la VM et son adresse avec cette commande.

```powershell
ssh lyes@10.7.236.174 "hostname; ip -4 -br addr show ens18"
```

La VM se nomme `ubuntu-300153676`. Son interface `ens18` est active avec l’adresse `10.7.236.174/23`.

![Nom de la VM et adresse IPv4 affichés dans PowerShell](images/journal-http.png)
