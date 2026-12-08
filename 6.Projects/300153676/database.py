import sqlite3

connexion = sqlite3.connect("restaurant.db")
connexion.execute("PRAGMA foreign_keys = ON")
curseur = connexion.cursor()

curseur.executescript("""
CREATE TABLE IF NOT EXISTS plats (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT NOT NULL,
    categorie TEXT NOT NULL,
    prix REAL NOT NULL CHECK (prix >= 0)
);

CREATE TABLE IF NOT EXISTS commandes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    numero_table INTEGER NOT NULL,
    date_commande DATETIME DEFAULT CURRENT_TIMESTAMP,
    total REAL NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS details_commandes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    commande_id INTEGER NOT NULL,
    plat_id INTEGER NOT NULL,
    quantite INTEGER NOT NULL CHECK (quantite > 0),
    FOREIGN KEY (commande_id) REFERENCES commandes(id),
    FOREIGN KEY (plat_id) REFERENCES plats(id)
);
""")

connexion.commit()
connexion.close()

print("Base de donnees creee avec succes !")

connexion = sqlite3.connect("restaurant.db")

connexion.execute("""
CREATE TABLE IF NOT EXISTS tables_restaurant (
    numero INTEGER PRIMARY KEY,
    statut TEXT NOT NULL DEFAULT 'Libre'
    CHECK (statut IN ('Libre', 'Occupee'))
)
""")

connexion.executemany(
    "INSERT OR IGNORE INTO tables_restaurant (numero) VALUES (?)",
    [(i,) for i in range(1, 9)]
)

connexion.commit()
connexion.close()

print("Tables du restaurant initialisees !")
