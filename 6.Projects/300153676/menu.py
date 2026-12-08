import sqlite3

connexion = sqlite3.connect("restaurant.db")
curseur = connexion.cursor()

plats = [
    ("Salade César", "Entrées", 8.99),
    ("Soupe du chef", "Entrées", 6.99),
    ("Bruschetta", "Entrées", 7.99),
    ("Burger Signature", "Plats principaux", 18.99),
    ("Pizza Margherita", "Plats principaux", 16.99),
    ("Poulet grillé", "Plats principaux", 22.99),
    ("Saumon grillé", "Plats principaux", 26.99),
    ("Pâtes Alfredo", "Plats principaux", 17.99),
    ("Tiramisu", "Desserts", 8.99),
    ("Fondant au chocolat", "Desserts", 9.99),
    ("Jus d'orange", "Boissons", 4.99),
    ("Café espresso", "Boissons", 3.49)
]

curseur.execute("SELECT COUNT(*) FROM plats")

if curseur.fetchone()[0] == 0:
    curseur.executemany(
        "INSERT INTO plats (nom, categorie, prix) VALUES (?, ?, ?)",
        plats
    )

connexion.commit()

for plat in curseur.execute("SELECT * FROM plats"):
    print(plat)

connexion.close()
