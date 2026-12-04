# TP6 — Supervision d'une VM Linux avec Prometheus et Grafana

**Étudiant :** Yahia Benkara — 300157275  
**Cours :** INF1085-201-26A-05 — Automne 2026

## 1. Objectif

Mettre en place une solution de supervision sur ma machine virtuelle Ubuntu afin de suivre les ressources du système. Node Exporter expose les métriques, Prometheus les collecte et Grafana les visualise.

```mermaid
flowchart LR
 A[VM Ubuntu] --> B[Node Exporter :9100]
 B --> C[Prometheus :9090]
 C --> D[Grafana :3000]
 D --> E[Navigateur]
```

## 2. Environnement

| Paramètre | Valeur |
|---|---|
| VM | 101 — yahiabenkara |
| OS | Ubuntu 24.04.5 LTS |
| IP | 10.7.236.188/23 |
| Interface | ens18 |
| CPU | 2 cœurs |
| RAM | 4 Gio |
| Disque virtuel | 32 Gio |
| Système de fichiers racine | 15 Gio |

Connexion depuis PowerShell :

```powershell
ssh ubuntu@10.7.236.188
```

```bash
hostname; cat /etc/os-release; ip -br a; free -h; df -h /
```


## 3. Node Exporter

```bash
sudo apt update
sudo apt install -y prometheus-node-exporter
sudo systemctl enable --now prometheus-node-exporter
systemctl status prometheus-node-exporter --no-pager
```

Le service est actif et activé au démarrage. Il expose les métriques Linux sur le port 9100.

![Service Node Exporter](images/02-node-exporter.png)

## 4. Prometheus

```bash
sudo apt install -y prometheus
sudo systemctl enable --now prometheus
```

Version installée : 2.45.3+ds-2ubuntu0.3. Le fichier `/etc/prometheus/prometheus.yml` contenait déjà les deux cibles locales. Aucune modification n'a été nécessaire.

```bash
curl -s http://localhost:9090/api/v1/targets | python3 -c 'import sys,json; [print(t["scrapeUrl"], t["health"]) for t in json.load(sys.stdin)["data"]["activeTargets"]]'
```

| Cible | État |
|---|---|
| localhost:9100 | up |
| localhost:9090 | up |

![Cibles Prometheus](images/03-prometheus-targets.png)

## 5. Grafana

```bash
sudo apt install -y apt-transport-https wget gnupg
sudo mkdir -p /etc/apt/keyrings
wget -q -O - https://apt.grafana.com/gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/grafana.gpg
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | sudo tee /etc/apt/sources.list.d/grafana.list
sudo apt update
sudo apt install -y grafana
sudo systemctl daemon-reload && sudo systemctl enable --now grafana-server
```

Grafana 13.3.2 est accessible sur `http://10.7.236.188:3000`. Dans Connections > Data sources, j'ai ajouté Prometheus avec l'adresse `http://localhost:9090`. Le test Save & test a réussi.

![Connexion Prometheus](images/04-connexion-prometheus.png)

## 6. Tableau de bord et résolution du problème d'importation

J'ai choisi le tableau communautaire Node Exporter Full (ID 1860, auteur rfmoz). L'importation par l'interface Web n'a pas abouti. Les journaux Grafana montraient notamment une erreur HTTP 501 sur l'API de quotas, sans établir la cause exacte de l'échec. J'ai utilisé le provisionnement par fichier JSON :

```bash
wget -O /tmp/node-exporter-full.json https://grafana.com/api/dashboards/1860/revisions/latest/download
sudo mkdir -p /var/lib/grafana/dashboards
sudo install -m 644 /tmp/node-exporter-full.json /var/lib/grafana/dashboards/node-exporter-full.json
sudo tee /etc/grafana/provisioning/dashboards/monitoring.yaml > /dev/null <<'YAML'
apiVersion: 1
providers:
  - name: Linux Monitoring
    orgId: 1
    type: file
    disableDeletion: false
    editable: true
    options:
      path: /var/lib/grafana/dashboards
YAML
sudo systemctl restart grafana-server
```

Le tableau est ensuite apparu dans Grafana. La source prometheus, le job node, le nom yahiabenkara et l'instance localhost:9100 sont sélectionnés. La période de 15 minutes permet de visualiser les données récemment collectées.

![Tableau de bord fonctionnel](images/05-grafana-dashboard.png)

## 7. Validation finale

```bash
systemctl is-active prometheus-node-exporter prometheus grafana-server
```

Résultat : trois lignes `active`. Le tableau de bord affiche 2 cœurs, 4 Gio de RAM, 3 Gio de swap, 15 Gio de stockage racine et environ 23,8 heures de fonctionnement. Les graphiques CPU et mémoire affichent des données réelles.

## 8. Limites et améliorations

Le projet supervise uniquement ma VM, conformément à la consigne générale. Le serveur physique partagé n'a pas été modifié. Le test de charge volontaire, la configuration UFW, HTTPS et la validation après redémarrage complet de la VM restent à réaliser. L'accès Grafana utilise HTTP sur le réseau local ; aucun mot de passe n'est publié. La configuration des alertes et la restriction des ports de monitoring sont des améliorations possibles.

## 9. Conclusion

La chaîne Node Exporter, Prometheus et Grafana fonctionne sur ma VM Ubuntu. Ce projet m'a permis de pratiquer la gestion des services systemd, la collecte des métriques et le diagnostic d'un problème d'importation de tableau de bord.

## Références

- [Consigne du professeur](../README.md)
- [Rapport de référence — Ouassim Ahmed Benamira](../300150564/README.md) (structure et choix des outils ; résultats et captures propres à ma VM)
- [Node Exporter Full — rfmoz](https://grafana.com/grafana/dashboards/1860-node-exporter-full/)
- [Prometheus](https://prometheus.io/docs/)
- [Grafana](https://grafana.com/docs/)
