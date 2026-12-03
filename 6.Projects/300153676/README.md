# Page Web du laboratoire Linux

Lyes Medjahed · 300153676 · Groupe 2

J’ai publié la page [index.html](index.html) depuis ma VM Ubuntu. Elle affiche le titre du cours, mon nom, mon numéro étudiant et mon groupe.

## Démarrage et essai

Depuis le dossier `6.Projects/300153676` sur la VM, j’ai lancé le serveur avec la commande suivante.

```bash
python3 -m http.server 8080 --bind 0.0.0.0
```

Depuis le navigateur du poste client, j’ai ouvert `http://10.7.236.41:8080/index.html`.

![Page du projet affichée dans le navigateur](images/page-web.png)

Le journal montre que la requête `GET /index.html` a reçu le code HTTP `200`. J’ai ensuite arrêté le serveur avec Ctrl+C. La commande `hostname -I` confirme l’adresse de la VM au moment du test.

![Réponse HTTP 200 et vérification de l’adresse sur la VM](images/journal-http.png)
