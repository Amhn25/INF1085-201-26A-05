# Vaultwarden — Gestionnaire de mots de passe auto-hébergé

**Déploiement sur une machine virtuelle Ubuntu Server avec Docker Compose et accès HTTPS via Caddy.**

## Présentation

Ce projet présente la mise en place d'un gestionnaire de mots de passe auto-hébergé dans un environnement virtualisé. Il repose sur **Vaultwarden**, un serveur non officiel compatible avec les clients Bitwarden, et sur **Caddy**, utilisé comme reverse proxy HTTPS.

L'objectif est de fournir un accès au coffre depuis un navigateur du réseau local, tout en séparant les services et en conservant les données sur la machine virtuelle.

> Ce déploiement correspond à un environnement de laboratoire sur réseau privé. Il ne constitue pas une configuration de production entièrement durcie. Les informations propres au réseau de l'établissement et les données sensibles ne sont pas publiées.

## Objectifs du projet

- Déployer Vaultwarden à l'aide de Docker Compose.
- Permettre un accès web en HTTPS, sans domaine public.
- Conserver les données indépendamment du cycle de vie des conteneurs.
- Comprendre les interactions entre DNS, routage, conteneurs et certificats.
- Vérifier le fonctionnement du service depuis un poste Windows.
- Documenter les choix techniques, les difficultés rencontrées et les limites du déploiement.

## Environnement technique

| Composant | Technologie utilisée |
| --- | --- |
| Virtualisation | Proxmox VE |
| Système de la VM | Ubuntu Server |
| Moteur de conteneurs observé | Docker Engine 29.1.3 |
| Orchestration | Docker Compose v2 |
| Serveur de coffre | `vaultwarden/server:1.37.5` |
| Reverse proxy | `caddy:2-alpine` |
| Administration distante | SSH |
| Poste client | Windows, PowerShell et navigateur web |

La version Vaultwarden est épinglée à celle utilisée lors du déploiement. Le tag Caddy suit la branche majeure 2 et peut évoluer lors d'un téléchargement d'image.

## Architecture

```mermaid
flowchart LR
    Client["Navigateur Windows"]
    subgraph VM["Machine virtuelle Ubuntu"]
        Caddy["Caddy — Reverse proxy HTTPS"]
        Vaultwarden["Vaultwarden"]
        TLS["État TLS persistant"]
        Data["Données persistantes du coffre"]
        Caddy -->|"HTTP :80 — réseau Docker privé"| Vaultwarden
        Caddy --- TLS
        Vaultwarden --- Data
    end
    Client -->|"HTTPS :443"| Caddy
```

Le navigateur communique avec Caddy en HTTPS. Caddy transmet ensuite les requêtes à Vaultwarden sur le réseau interne du projet Docker.

Vaultwarden ne publie pas directement son port HTTP sur la VM. Seul Caddy expose les ports nécessaires :

| Port | Utilisation |
| --- | --- |
| `80/tcp` | Redirection HTTP vers HTTPS |
| `443/tcp` | Accès HTTPS au service |
| `443/udp` | HTTP/3 lorsque le réseau le permet |

Le chiffrement TLS se termine sur Caddy ; le lien entre Caddy et Vaultwarden utilise HTTP sur le réseau Docker privé.

## Mise en œuvre

### Préparation de la machine virtuelle

La première étape a consisté à vérifier l'accès SSH, l'installation de Docker et la connectivité réseau. Les contrôles ont porté sur la route par défaut, les serveurs DNS et l'accès au registre Docker Hub.

Des difficultés de résolution et de connexion ont été identifiées. L'utilisation de serveurs DNS adaptés au réseau et la correction du routage ont permis de rétablir l'accès direct à Docker Hub. Les changements réseau ont été précédés d'une sauvegarde et appliqués avec la confirmation temporisée de `netplan try`.

Le plugin Docker Compose v2 a ensuite été installé afin de gérer les services à partir d'un fichier unique.

### Déploiement des conteneurs

Deux services sont définis :

- **Vaultwarden**, chargé du serveur de coffre et de l'interface web ;
- **Caddy**, chargé de l'accès HTTPS et de la transmission des requêtes.

La configuration prévoit des montages persistants et une politique de redémarrage `unless-stopped`. Le chemin de stockage existant de Vaultwarden a été conservé lors de l'adaptation du fichier Compose.

Depuis le dossier du projet, les commandes suivantes permettent de valider la configuration et de démarrer les services :

```bash
docker compose config -q
docker compose up -d
docker compose ps
```

Ces commandes s'exécutent dans le terminal Ubuntu, et non directement dans PowerShell Windows.

### Configuration de l'accès HTTPS

Le service étant accessible par une adresse IP privée, Caddy utilise une autorité de certification locale avec la directive `tls internal`.

Trois éléments doivent rester cohérents :

- l'URL `DOMAIN` déclarée dans Vaultwarden ;
- l'adresse du site configurée dans Caddy ;
- la valeur `default_sni`, nécessaire dans ce déploiement par IP derrière Docker pour sélectionner le certificat lorsque le client n'envoie pas de nom SNI.

Le certificat racine public de Caddy a été exporté, puis copié vers Windows par SCP. Les empreintes SHA256 des fichiers ont été comparées afin de vérifier leur intégrité avant import.

L'autorité a ensuite été approuvée dans le magasin de certificats de **l'utilisateur Windows courant**, ce qui a permis l'accès au service dans le navigateur. Cette opération établit une confiance envers les certificats émis par cette AC ; elle doit être effectuée uniquement sur un poste autorisé.

La clé privée de l'autorité de certification reste sur la VM et n'est jamais nécessaire sur le poste client.
<image src=images/Screenshot%201.png
 width=100% height=50% > </image>
## Gestion des données

Les données sont stockées dans des répertoires de la VM montés dans les conteneurs :

| Répertoire | Fonction |
| --- | --- |
| `data/` | Base SQLite et fichiers persistants de Vaultwarden |
| `caddy-data/` | Certificats, clés et état TLS de Caddy |
| `caddy-config/` | État de configuration de Caddy |

Cette organisation permet de conserver les données lors du remplacement des conteneurs, sous réserve de préserver les dossiers et les chemins des montages.

**La persistance ne remplace pas une sauvegarde.** Une suppression des répertoires ou une panne du stockage peut entraîner une perte de données. Aucune sauvegarde automatisée n'est configurée dans le périmètre de ce projet.

## Résultats de validation

Les vérifications suivantes ont été réalisées pendant le déploiement :

| Contrôle | Résultat observé |
| --- | --- |
| Téléchargement des images | Images Vaultwarden et Caddy récupérées |
| Démarrage des services | Les deux conteneurs ont démarré |
| Vérification HTTPS avec le certificat de l'AC | Réponse HTTP `200` |
| Intégrité du certificat copié vers Windows | Empreintes SHA256 identiques |
| Accès depuis le navigateur Windows | Fonctionnement confirmé après approbation du certificat |

Ces résultats valident le démarrage et l'accès HTTPS. Ils ne constituent pas, à eux seuls, une validation de la restauration des données ou de la disponibilité après redémarrage de la VM.

## Difficultés rencontrées et solutions

| Difficulté | Analyse et solution |
| --- | --- |
| Commande `docker compose` indisponible | Installation du plugin Compose v2 adapté à Docker |
| Expiration des requêtes DNS | Utilisation de serveurs DNS adaptés au réseau de la VM |
| Expiration des connexions après résolution DNS | Vérification du routage et validation d'une passerelle fonctionnelle |
| Présence d'une configuration Compose existante | Sauvegarde du fichier et conservation du chemin des données |
| Accès HTTPS par IP derrière Docker | Mise en cohérence de `DOMAIN`, de l'adresse Caddy et de `default_sni` |
| Certificat non reconnu par Windows | Vérification de l'empreinte puis approbation de l'AC locale pour l'utilisateur |

Une réponse `401 Unauthorized` sur le point d'entrée `/v2/` de Docker Hub est normale sans authentification : elle a été utilisée pour vérifier que le registre était joignable. Elle ne doit pas être confondue avec un échec du coffre Vaultwarden.

## Exploitation courante

Les principales commandes d'administration, à exécuter depuis le dossier du projet, sont :

| Action | Commande |
| --- | --- |
| Consulter l'état | `docker compose ps` |
| Lire les derniers journaux | `docker compose logs --tail=80 vaultwarden caddy` |
| Démarrer ou appliquer une modification Compose | `docker compose up -d` |
| Arrêter les services | `docker compose down` |
| Recréer Caddy après modification de sa configuration | `docker compose up -d --force-recreate caddy` |

Une modification des variables d'environnement nécessite l'application de la configuration avec `up -d` ; un simple `restart` ne suffit pas.

Avant une mise à jour, il convient de consulter les notes de version, de prévoir une sauvegarde cohérente des données et de vérifier la compatibilité des nouvelles images.

## Sécurité et limites

Les mesures suivantes sont indispensables pour poursuivre l'utilisation du service :

- désactiver les inscriptions après la création du premier compte avec `SIGNUPS_ALLOWED: "false"`, puis appliquer la configuration ;
- utiliser un mot de passe maître unique et robuste ;
- conserver les données du coffre et les clés privées hors de GitHub ;
- vérifier les accès réseau réels, une adresse privée ne constituant pas un pare-feu ;
- maintenir le système et les images à jour selon une procédure maîtrisée ;
- ne jamais contourner une alerte TLS pour saisir des identifiants.

Le périmètre ne comprend pas de serveur SMTP, de jeton d'administration, de haute disponibilité ni de sauvegarde automatisée.

<image src=images/Screenshot%202.png
 width=100% height=50% > </image>
### Contrôles restant à confirmer

- [ ] Création du premier compte et fermeture effective des inscriptions.
- [ ] Conservation d'une entrée fictive après recréation des conteneurs.
- [ ] Persistance du réseau de la VM après redémarrage ou reprovisionnement, notamment si cloud-init gère Netplan.
- [ ] Définition d'une stratégie de sauvegarde avant l'utilisation de données réelles.

Ces éléments ne sont pas présentés comme des tests déjà réalisés.

## Conclusion

Le projet a permis de mettre en place une instance Vaultwarden accessible en HTTPS depuis Windows, avec une séparation claire entre le reverse proxy, l'application et les données persistantes.

Il met en pratique l'administration d'une VM Linux, le diagnostic réseau, l'orchestration de conteneurs et la gestion d'une autorité de certification locale. Il fournit une base fonctionnelle de laboratoire, dont les contrôles complémentaires et les limites sont explicitement documentés avant toute évolution vers un usage plus exigeant.
