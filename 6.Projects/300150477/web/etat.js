const parId = id => document.getElementById(id);

function heureToronto(valeur) {
  const utc = valeur.match(/\b(\d{4}-\d{2}-\d{2}) (\d{2}:\d{2}:\d{2}) UTC$/);
  if (!utc) return valeur;
  const date = new Date(`${utc[1]}T${utc[2]}Z`);
  return new Intl.DateTimeFormat("fr-CA", {
    timeZone: "America/Toronto",
    dateStyle: "medium",
    timeStyle: "short",
  }).format(date);
}

function ligneHistorique(date, archive) {
  const ligne = document.createElement("tr");
  for (const valeur of [date, archive]) {
    const cellule = document.createElement("td");
    cellule.textContent = valeur;
    ligne.append(cellule);
  }
  return ligne;
}

async function afficherEtat() {
  try {
    const reponse = await fetch("./etat.json", { cache: "no-store" });
    if (!reponse.ok) throw new Error("État indisponible");
    const etat = await reponse.json();

    parId("derniere").textContent = etat.derniere;
    parId("prochaine").textContent = heureToronto(etat.prochaine);

    const badge = document.createElement("span");
    badge.className = "badge";
    badge.textContent = "En attente";
    if (etat.restauration.startsWith("Fichier restauré")) {
      badge.classList.add("badge-ok");
      badge.textContent = "Réussi";
    } else if (etat.restauration.startsWith("Échec")) {
      badge.classList.add("badge-erreur");
      badge.textContent = "Échec";
    }
    parId("restauration").replaceChildren(badge, " ", etat.restauration);

    const lignes = etat.historique.map(operation =>
      ligneHistorique(...operation.split(" — ", 2)));
    parId("historique").replaceChildren(
      ...(lignes.length ? lignes : [ligneHistorique("—", "Aucune archive")])
    );
    parId("actualisation").textContent =
      `Dernière actualisation le ${etat.actualise ?? "—"} · Heure de Toronto`;
  } catch {
    for (const id of ["derniere", "prochaine", "restauration"]) {
      parId(id).textContent = "État indisponible";
    }
    parId("historique").replaceChildren();
    parId("actualisation").textContent = "Impossible de charger les données.";
  }
}

afficherEtat();
setInterval(afficherEtat, 60_000);
