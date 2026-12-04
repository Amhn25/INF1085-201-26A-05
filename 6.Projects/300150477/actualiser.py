import hashlib
import json
import subprocess
import tarfile
from shutil import copyfileobj
from tempfile import TemporaryDirectory
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

racine = Path(__file__).resolve().parent
toronto = ZoneInfo("America/Toronto")

def afficher_date(timestamp):
    return datetime.fromtimestamp(timestamp, toronto).strftime("%d/%m/%Y à %H:%M")

archives = sorted(
    (racine / "sauvegardes").glob("point-de-reprise-*.tar.gz"),
    key=lambda fichier: fichier.stat().st_mtime,
    reverse=True,
)

historique = [
    f"{afficher_date(archive.stat().st_mtime)} — {archive.name}"
    for archive in archives[:5]
]

minuteur = subprocess.run(
    ["systemctl", "show", "point-de-reprise.timer",
     "-p", "NextElapseUSecRealtime", "--value"],
    capture_output=True,
    text=True,
    check=True,
).stdout.strip()

restauration = "Aucune archive à vérifier"
if archives:
    empreinte = (racine / "empreinte-originale.sha256").read_text().split()[0]
    try:
        with TemporaryDirectory(prefix="point-de-reprise-") as dossier:
            destination = Path(dossier) / "rapport-test.txt"
            with tarfile.open(archives[0], "r:gz") as archive:
                entree = archive.getmember("./rapport-test.txt")
                if not entree.isfile():
                    raise tarfile.ReadError("Le fichier de test est absent")
                with archive.extractfile(entree) as source, destination.open("wb") as sortie:
                    copyfileobj(source, sortie)

            with destination.open("rb") as fichier_restaure:
                resultat = hashlib.file_digest(fichier_restaure, "sha256").hexdigest()
        restauration = (
            "Fichier restauré · SHA-256 identique"
            if resultat == empreinte else "Échec · empreinte différente"
        )
    except (tarfile.TarError, OSError, KeyError, EOFError):
        restauration = "Échec · fichier absent ou archive illisible"

etat = {
    "actualise": afficher_date(datetime.now(toronto).timestamp()),
    "derniere": afficher_date(archives[0].stat().st_mtime) if archives else "Aucune archive",
    "prochaine": minuteur if minuteur and minuteur != "n/a" else "Aucune exécution planifiée",
    "restauration": restauration,
    "historique": historique,
}

temporaire = racine / ".etat.json.tmp"
temporaire.write_text(json.dumps(etat, ensure_ascii=False), encoding="utf-8")
temporaire.replace(racine / "web" / "etat.json")
print(json.dumps(etat, ensure_ascii=False, indent=2))
