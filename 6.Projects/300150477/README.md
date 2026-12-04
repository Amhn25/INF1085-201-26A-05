\# Point de reprise



\*\*Anis Benabbas · 300150477 · Groupe 1\*\*  

INF1085 — Administration Linux · Collège Boréal



Point de reprise automatise la sauvegarde d’un dossier de test sur Ubuntu et vérifie que le fichier sauvegardé peut être restauré à l’identique. Un tableau de bord en lecture seule présente la dernière sauvegarde, la prochaine exécution, le résultat de la restauration et les cinq archives les plus récentes.



\## Environnement



| Élément | Configuration |

|---|---|

| Hôte Proxmox | `server197` |

| Machine virtuelle | `111` — `trafalgar-300150477` |

| Système | Ubuntu |

| Tableau de bord | \[Point de reprise](http://10.7.236.164:8080/) depuis le réseau du labo |

| Horaire de sauvegarde | Tous les jours à 02 h 00 UTC |

| Actualisation du tableau de bord | Toutes les minutes |



\## 1. Sauvegarde et restauration manuelles



J’ai créé `rapport-test.txt` et enregistré son empreinte SHA-256 avant de l’archiver. J’ai ensuite restauré le fichier dans un dossier séparé et comparé son empreinte à la référence. La commande de vérification a affiché `restauration/rapport-test.txt: OK`.



!\[Contenu de la première archive](images/01-premiere-sauvegarde.png)



!\[Vérification SHA-256 du fichier restauré](images/02-restauration-verifiee.png)



\## 2. Sauvegarde automatisée



Le script \[`sauvegarder.sh`](sauvegarder.sh) crée une archive `.tar.gz` horodatée à partir du dossier `donnees`. Il vérifie que l’archive est lisible avant de lui donner son nom final. Un service `systemd` exécute le script sous le compte `trafalgar`, et un minuteur déclenche la sauvegarde chaque jour.



!\[Exécution du script de sauvegarde](images/03-script-sauvegarde.png)



!\[Journal de sauvegarde et prochaine exécution planifiée](images/04-planification-systemd.png)



\## 3. Restauration automatique et tableau de bord



Le script \[`actualiser.py`](actualiser.py) extrait `rapport-test.txt` de la dernière archive vers un dossier temporaire. Il calcule l’empreinte SHA-256 du fichier restauré et la compare à la référence. Il génère ensuite `web/etat.json`, que le tableau de bord utilise pour afficher le verdict et l’historique. La page affiche les heures au fuseau de Toronto.



Le serveur Web et les deux minuteurs sont gérés par `systemd`. J’ai vérifié que la page restait accessible après avoir fermé la session SSH.



!\[Tableau de bord avec le verdict de restauration et l’historique](images/05-tableau-de-bord.png)



!\[Serveur Web actif et deux minuteurs planifiés](images/06-services-actifs.png)



\## 4. Démonstration



1\. Ouvrir le \[tableau de bord](http://10.7.236.164:8080/) depuis un poste qui accède au réseau du labo.

2\. Depuis la VM, lancer une nouvelle sauvegarde et actualiser les résultats.



&#x20;  ```bash

&#x20;  sudo systemctl start point-de-reprise.service

&#x20;  sudo systemctl start point-de-reprise-etat.service

&#x20;  sudo journalctl -u point-de-reprise.service -n 10 --no-pager

&#x20;  ```



3\. Actualiser la page. Vérifier que la nouvelle archive apparaît en tête de l’historique et que la carte de restauration affiche \*\*Réussi\*\*.

4\. Afficher les deux minuteurs et leur prochaine exécution.



&#x20;  ```bash

&#x20;  systemctl list-timers 'point-de-reprise\*.timer' --no-pager

&#x20;  ```



\## Fichiers du projet



| Fichier ou dossier | Rôle |

|---|---|

| `sauvegarder.sh` | Crée et vérifie les archives |

| `actualiser.py` | Teste la restauration et génère les données du tableau de bord |

| `web/` | Page HTML, JavaScript et logo |

| `systemd/` | Services et minuteurs utilisés sur la VM |

| `images/` | Captures de réalisation et de validation |



Les archives sont stockées sur la même VM que les données de test. La démonstration couvre la récupération d’un fichier depuis une archive locale. Pour pouvoir récupérer les données après une perte complète de la VM, il faudrait conserver une copie sur un stockage distinct.

