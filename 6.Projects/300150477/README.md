# Point de reprise

![Logo de Point de reprise](web/logo.png)

**Anis Benabbas · 300150477 · Groupe 1**  
INF1085 — Administration Linux · Collège Boréal

## Présentation

Point de reprise automatise la sauvegarde d’un dossier de test sur Ubuntu et vérifie que le fichier sauvegardé peut être restauré à l’identique. Un tableau de bord en lecture seule affiche la dernière sauvegarde, la prochaine exécution, le verdict du test de restauration et les cinq archives les plus récentes lorsqu’elles sont disponibles.

## Environnement

| Élément | Configuration |
| --- | --- |
| Nœud Proxmox | `server197` |
| Machine virtuelle | `111` — `trafalgar-300150477` |
| Système | Ubuntu |
| Tableau de bord | [Point de reprise](http://10.7.236.164:8080/) depuis le réseau du labo |
| Horaire de sauvegarde | Tous les jours à 02 h 00 UTC |
| Actualisation des données | Toutes les minutes |
| Fuseau affiché sur le tableau de bord | `America/Toronto` |

## 1. Sauvegarde et restauration manuelles

J’ai créé `rapport-test.txt` et enregistré son empreinte SHA-256 avant de l’archiver. J’ai ensuite extrait le fichier dans le dossier `restauration` et comparé son empreinte à la référence enregistrée. Le résultat `restauration/rapport-test.txt: OK` confirme que le contenu restauré est identique à l’original.

![Contenu de la première archive](images/01-premiere-sauvegarde.png)

![Vérification SHA-256 du fichier restauré](images/02-restauration-verifiee.png)

## 2. Sauvegarde automatisée avec systemd

Le script [`sauvegarder.sh`](sauvegarder.sh) crée une archive `.tar.gz` horodatée à partir du dossier `donnees`. Il écrit d’abord dans un fichier temporaire, vérifie que l’archive est lisible, puis la place sous son nom final dans le dossier `sauvegardes`.

Le service `point-de-reprise.service` exécute le script sous le compte `trafalgar`. Le minuteur `point-de-reprise.timer` lance la sauvegarde chaque jour à 02 h 00 UTC et rattrape une exécution manquée au prochain démarrage de la VM.

![Exécution du script de sauvegarde](images/03-script-sauvegarde.png)

![Journal de sauvegarde et prochaine exécution planifiée](images/04-planification-systemd.png)

## 3. Test de restauration automatique et tableau de bord

Le script [`actualiser.py`](actualiser.py) extrait `rapport-test.txt` de la dernière archive dans un dossier temporaire. Il calcule l’empreinte SHA-256 du fichier restauré sur disque et la compare à la référence. Il génère ensuite le fichier `web/etat.json`, que le tableau de bord lit pour afficher le verdict et l’historique des archives.

Le minuteur `point-de-reprise-etat.timer` actualise ces données chaque minute. Le serveur Web tourne sous `systemd` et j’ai vérifié que le tableau de bord restait accessible après la fermeture de la session SSH.

![Tableau de bord avec le verdict de restauration et l’historique](images/05-tableau-de-bord.png)

![Serveur Web actif et deux minuteurs planifiés](images/06-services-actifs.png)

## 4. Démonstration

1. Ouvrir le [tableau de bord](http://10.7.236.164:8080/) depuis un poste connecté au réseau du labo.
2. Sur la VM, lancer une sauvegarde à la demande, actualiser les données et consulter le journal.

   ```bash
   sudo systemctl start point-de-reprise.service
   sudo systemctl start point-de-reprise-etat.service
   sudo journalctl -u point-de-reprise.service -n 10 --no-pager
   ```

3. Actualiser la page. Vérifier que la nouvelle archive apparaît en tête de l’historique et que la carte **Test de restauration** affiche **Réussi · Fichier restauré · SHA-256 identique**.
4. Afficher la prochaine exécution des deux minuteurs.

   ```bash
   systemctl list-timers 'point-de-reprise*.timer' --no-pager
   ```

## Fichiers du projet

| Fichier ou dossier | Rôle |
| --- | --- |
| [`sauvegarder.sh`](sauvegarder.sh) | Crée et vérifie les archives |
| [`actualiser.py`](actualiser.py) | Teste la restauration et génère les données du tableau de bord |
| [`web/`](web/) | Page HTML, JavaScript et logo |
| [`systemd/`](systemd/) | Services et minuteurs utilisés sur la VM |
| [`images/`](images/) | Six captures de réalisation et de validation |

## Portée du projet

Les archives sont conservées sur la même VM que les données de test. La démonstration couvre la récupération d’un fichier depuis une archive locale. Une copie sur un stockage distinct permettrait de récupérer les données après une perte complète de la VM.