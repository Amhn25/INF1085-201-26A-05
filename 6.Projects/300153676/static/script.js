const panier = {};

document.querySelectorAll(".btn-ajouter[data-id]").forEach(bouton => {
    bouton.addEventListener("click", () => {
        const id = bouton.dataset.id;
        const nom = bouton.dataset.nom;
        const prix = Number(bouton.dataset.prix);
        const quantite = Number(document.getElementById("qte-" + id).value);

        if (!Number.isInteger(quantite) || quantite < 1 || quantite > 99) {
            alert("Quantité invalide.");
            return;
        }

        if (panier[id]) {
            panier[id].quantite += quantite;
        } else {
            panier[id] = { nom, prix, quantite };
        }

        afficherPanier();
    });
});

function modifierQuantite(id, variation) {
    panier[id].quantite += variation;

    if (panier[id].quantite <= 0) {
        delete panier[id];
    }

    afficherPanier();
}

function supprimerPlat(id) {
    delete panier[id];
    afficherPanier();
}

function afficherPanier() {
    const contenu = document.getElementById("contenu-panier");
    let total = 0;

    contenu.replaceChildren();

    Object.entries(panier).forEach(([id, plat]) => {
        const sousTotal = plat.prix * plat.quantite;
        total += sousTotal;

        const ligne = document.createElement("div");
        ligne.className = "ligne-panier";

        const texte = document.createElement("strong");
        texte.textContent = plat.nom + " × " + plat.quantite;

        const prix = document.createElement("span");
        prix.textContent = sousTotal.toFixed(2) + " $";

        const actions = document.createElement("div");

        [["−", () => modifierQuantite(id, -1)],
         ["+", () => modifierQuantite(id, 1)],
         ["Supprimer", () => supprimerPlat(id)]].forEach(([nom, action]) => {
            const bouton = document.createElement("button");
            bouton.textContent = nom;
            bouton.onclick = action;
            actions.appendChild(bouton);
        });

        ligne.append(texte, prix, actions);
        contenu.appendChild(ligne);
    });

    if (Object.keys(panier).length === 0) {
        contenu.textContent = "Votre panier est vide.";
    }

    document.getElementById("total-panier").textContent =
        total.toFixed(2) + " $";
}

const boutonValider = document.getElementById("valider-commande");
const ancienAffichage = afficherPanier;
let enregistrement = false;

afficherPanier = function() {
    ancienAffichage();
    boutonValider.disabled =
        enregistrement || Object.keys(panier).length === 0;
};

boutonValider.addEventListener("click", async () => {
    if (enregistrement) return;

    const commande = {
        table: Number(document.getElementById("numero-table").value),
        articles: Object.entries(panier).map(([id, plat]) => ({
            id: Number(id),
            quantite: plat.quantite
        }))
    };

    enregistrement = true;
    boutonValider.disabled = true;

    try {
        const reponse = await fetch("/commande", {
            method: "POST",
            headers: {"Content-Type": "application/json"},
            body: JSON.stringify(commande)
        });

        const resultat = await reponse.json();

        if (reponse.ok && resultat.succes) {
            alert(
                "Commande #" + resultat.commande_id +
                " enregistree avec succes !\nTotal : " +
                resultat.total.toFixed(2) + " $"
            );

            window.location.reload();
        } else {
            alert(resultat.erreur || "Erreur de commande.");
        }
    } catch (erreur) {
        alert("Erreur de connexion au serveur.");
    } finally {
        enregistrement = false;
        afficherPanier();
    }
});

afficherPanier();

async function libererTable(numero) {
    if (!confirm("Voulez-vous libérer la table " + numero + " ?")) {
        return;
    }

    try {
        const reponse = await fetch("/liberer-table/" + numero, {
            method: "POST"
        });

        const resultat = await reponse.json();

        if (reponse.ok && resultat.succes) {
            window.location.reload();
        } else {
            alert("Impossible de libérer la table.");
        }
    } catch (erreur) {
        alert("Erreur de connexion au serveur.");
    }
}
