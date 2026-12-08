from flask import Flask, render_template, request, jsonify
import sqlite3

app = Flask(__name__)

@app.route("/")
def accueil():
    connexion = sqlite3.connect("restaurant.db")
    connexion.row_factory = sqlite3.Row

    plats = connexion.execute(
        "SELECT * FROM plats"
    ).fetchall()

    nombre_commandes = connexion.execute(
        "SELECT COUNT(*) FROM commandes"
    ).fetchone()[0]

    chiffre_affaires = connexion.execute(
        "SELECT COALESCE(SUM(total), 0) FROM commandes"
    ).fetchone()[0]

    tables = connexion.execute(
        "SELECT * FROM tables_restaurant ORDER BY numero"
    ).fetchall()

    tables_libres = sum(
        1 for table in tables if table["statut"] == "Libre"
    )

    historique = connexion.execute(
        "SELECT * FROM commandes ORDER BY id DESC"
    ).fetchall()

    connexion.close()

    return render_template(
        "index.html",
        plats=plats,
        historique=historique,
        tables=tables,
        tables_libres=tables_libres,
        nombre_plats=len(plats),
        nombre_commandes=nombre_commandes,
        chiffre_affaires=chiffre_affaires
    )


@app.route("/commande", methods=["POST"])
def enregistrer_commande():
    donnees = request.get_json(silent=True) or {}
    numero = donnees.get("table")
    articles = donnees.get("articles")

    if type(numero) is not int or numero not in range(1, 9):
        return jsonify(erreur="Table invalide"), 400

    if not isinstance(articles, list) or not articles:
        return jsonify(erreur="Panier vide"), 400

    connexion = sqlite3.connect("restaurant.db")
    connexion.execute("PRAGMA foreign_keys = ON")

    try:
        total = 0
        details = []

        for article in articles:
            identifiant = article["id"]
            quantite = article["quantite"]

            if type(quantite) is not int or not 1 <= quantite <= 99:
                raise ValueError("Quantite invalide")

            plat = connexion.execute(
                "SELECT prix FROM plats WHERE id = ?",
                (identifiant,)
            ).fetchone()

            if plat is None:
                raise ValueError("Plat introuvable")

            total += round(plat[0] * 100) * quantite
            details.append((identifiant, quantite))

        total = total / 100

        curseur = connexion.execute(
            "INSERT INTO commandes (numero_table, total) VALUES (?, ?)",
            (numero, total)
        )

        commande_id = curseur.lastrowid

        for identifiant, quantite in details:
            connexion.execute(
                """INSERT INTO details_commandes
                (commande_id, plat_id, quantite)
                VALUES (?, ?, ?)""",
                (commande_id, identifiant, quantite)
            )

        connexion.execute(
            "UPDATE tables_restaurant SET statut = 'Occupee' WHERE numero = ?",
            (numero,)
        )

        connexion.commit()

        return jsonify(
            succes=True,
            commande_id=commande_id,
            total=total
        )

    except (ValueError, KeyError, TypeError):
        connexion.rollback()
        return jsonify(erreur="Commande invalide"), 400

    except sqlite3.Error:
        connexion.rollback()
        return jsonify(erreur="Erreur de base de donnees"), 500

    finally:
        connexion.close()


@app.route("/liberer-table/<int:numero>", methods=["POST"])
def liberer_table(numero):
    if numero not in range(1, 9):
        return jsonify(erreur="Table invalide"), 400

    connexion = sqlite3.connect("restaurant.db")
    connexion.execute(
        "UPDATE tables_restaurant SET statut = 'Libre' WHERE numero = ?",
        (numero,)
    )
    connexion.commit()
    connexion.close()

    return jsonify(succes=True)


@app.route("/facture/<int:numero>")
def facture(numero):
    connexion = sqlite3.connect("restaurant.db")
    connexion.row_factory = sqlite3.Row

    commande = connexion.execute(
        "SELECT * FROM commandes WHERE id = ?",
        (numero,)
    ).fetchone()

    if commande is None:
        connexion.close()
        return "Facture introuvable", 404

    articles = connexion.execute("""
        SELECT plats.nom, plats.prix,
               details_commandes.quantite,
               plats.prix * details_commandes.quantite AS sous_total
        FROM details_commandes
        JOIN plats ON plats.id = details_commandes.plat_id
        WHERE details_commandes.commande_id = ?
    """, (numero,)).fetchall()

    connexion.close()

    return render_template(
        "facture.html",
        commande=commande,
        articles=articles
    )

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
