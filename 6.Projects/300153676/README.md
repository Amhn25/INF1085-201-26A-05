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

## Lancement sur une nouvelle VM Ubuntu

Depuis le dossier contenant `app.py`, je prépare l’environnement Python, puis j’initialise les tables et le menu avant de démarrer Flask.

```bash
python3 -m venv venv
source venv/bin/activate
python -m pip install Flask
python database.py
python menu.py
python app.py
```

## Démonstration

Pour la table 1, j’ai ajouté un Burger Signature (18,99 $), une Pizza Margherita (16,99 $) et un jus d’orange (4,99 $). La commande nº 1 totalise 40,97 $. La vérification SQLite montre une commande et trois lignes de détail.

| Étape | Capture |
|---|---|
| Choisir parmi les 12 plats et boissons | [Menu](images/02-menu-restaurant.png) |
| Vérifier le panier de la table 1 | [Panier](images/03-panier-commande.png) |
| Enregistrer la commande | [Confirmation](images/04-commande-validee.png) |
| Retrouver la commande dans SQLite | [Vérification SQLite](images/05-verification-sqlite.png) |
| Voir la table 1 occupée | [Gestion de la salle](images/06-gestion-des-tables.png) |
| Libérer la table 1 | [Huit tables disponibles](images/07-table-liberee.png) |
| Consulter les articles et le total | [Facture nº 0001](images/08-facture-restaurant.png) |
| Retrouver la facture dans l’historique | [Historique des commandes](images/09-historique-commandes.png) |
