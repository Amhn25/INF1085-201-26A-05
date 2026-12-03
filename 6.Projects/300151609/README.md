#300151609
Vaultwarden sur Ubuntu avec Docker Compose et Caddy
Déploiement d'un gestionnaire de mots de passe auto-hébergé sur une machine virtuelle Ubuntu, accessible en HTTPS depuis un réseau local.

Vaultwarden est un serveur non officiel compatible avec les clients Bitwarden. Dans ce projet, Docker Compose gère les conteneurs et Caddy assure le reverse proxy HTTPS.

Projet de laboratoire sur réseau privé. Ce dépôt ne constitue pas un guide complet de mise en production. L'adresse 192.168.1.50 est un exemple : remplacez-la par l'adresse de votre VM dans les fichiers et dans les commandes. Les adresses réelles du réseau de l'établissement ne sont pas publiées.

1. Objectifs et périmètre
Exécuter Vaultwarden avec Docker Compose.
Accéder au coffre depuis un navigateur, en HTTPS.
Conserver les données indépendamment du cycle de vie des conteneurs.
Utiliser une adresse IP privée, sans domaine public.
Ne publier ni les données du coffre ni les clés privées sur GitHub.
La configuration ne prévoit pas de serveur SMTP, de jeton d'administration, de haute disponibilité ou de sauvegarde automatisée.

Versions utilisées
Composant	Version / image
Système hôte	Ubuntu Server sur une VM
Docker Engine observé dans le laboratoire	29.1.3
Orchestration	Docker Compose v2
Vaultwarden	vaultwarden/server:1.37.5
Caddy	caddy:2-alpine
Client de test	Windows avec un navigateur et PowerShell
L'image Vaultwarden est épinglée à la version testée. Le tag Caddy suit la branche majeure 2 : il n'est pas figé à une version corrective précise. Consultez les versions et avis de sécurité des projets avant de réutiliser cette configuration.

2. Architecture
text

Navigateur Windows
        |
        | HTTPS :443
        v
      Caddy -------- HTTP :80, réseau Docker privé -------> Vaultwarden
        |                                                       |
        v                                                       v
 ./caddy-data/                                               ./data/
 ./caddy-config/
Seul Caddy publie des ports sur la VM. Le port HTTP interne de Vaultwarden n'est pas publié directement.

Port de la VM	Utilisation
80/tcp	Redirection HTTP vers HTTPS
443/tcp	Accès HTTPS
443/udp	HTTP/3, lorsque le réseau le permet
Avec tls internal, Caddy utilise sa propre autorité de certification (AC). Son certificat racine public doit être vérifié puis approuvé sur chaque poste client concerné.

Le paramètre default_sni permet de sélectionner le certificat de l'adresse IP dans ce déploiement derrière Docker, notamment lorsque le client ne transmet pas de nom SNI.

3. Organisation des fichiers
text

.
├── README.md
├── docker-compose.yml
├── Caddyfile
└── .gitignore
Les répertoires suivants sont créés à l'exécution et restent hors de Git :

Répertoire	Contenu
data/	Base SQLite et fichiers persistants de Vaultwarden
caddy-data/	État TLS, certificats et clés privées de Caddy
caddy-config/	État de configuration de Caddy
Ne supprimez pas ces répertoires pour résoudre un problème de conteneur. Supprimer data/ peut entraîner la perte du coffre. Supprimer caddy-data/ peut provoquer la création d'une nouvelle AC, qui ne sera plus celle approuvée par les clients.

4. Prérequis
Une VM Ubuntu avec une adresse IP stable et un accès SSH.
Docker Engine et le plugin Docker Compose v2 installés.
Un compte autorisé à administrer Docker.
Git pour récupérer le dépôt, ou une copie des fichiers du projet.
Les ports 80 et 443 disponibles et accessibles depuis le poste client.
Une passerelle et des serveurs DNS adaptés au réseau de la VM.
Les blocs bash s'exécutent dans le terminal SSH Ubuntu. Les blocs powershell s'exécutent sur Windows, pas dans SSH. Exécutez les commandes dans l'ordre et arrêtez-vous en cas d'erreur.

Vérification dans Ubuntu :

Bash

docker --version
docker compose version
Si Docker est déjà installé avec les paquets Ubuntu et que seul Compose manque :

Bash

sudo apt update
sudo apt install -y docker-compose-v2
Si Docker provient d'un autre dépôt, utilisez le plugin correspondant à cette installation plutôt que de mélanger les sources de paquets.

5. Installation sur une nouvelle VM
Pour une instance déjà fonctionnelle, conservez le dossier existant et ses données. Ne démarrez pas une deuxième copie utilisant les mêmes ports. Les fichiers de ce dépôt sont un modèle réutilisable, pas une commande de migration automatique.

5.1 Récupérer le projet
Remplacez VOTRE_COMPTE et VOTRE_DEPOT par les valeurs de votre dépôt GitHub :

Bash

git clone https://github.com/VOTRE_COMPTE/VOTRE_DEPOT.git vaultwarden-lab
cd vaultwarden-lab
chmod 700 .
5.2 Adapter l'adresse IP
Remplacez les trois valeurs de configuration suivantes :

Fichier	Valeur à adapter

docker-compose.yml
DOMAIN: "https://192.168.1.50"

Caddyfile
default_sni 192.168.1.50

Caddyfile
L'adresse du site https://192.168.1.50
Ces valeurs doivent désigner la même VM. Conservez le préfixe https:// lorsqu'il est présent.

5.3 Autoriser temporairement le premier compte
Les inscriptions sont désactivées par défaut dans ce dépôt. Pour une installation neuve, activez-les uniquement le temps de créer votre compte :

Bash

sed -i 's/SIGNUPS_ALLOWED: "false"/SIGNUPS_ALLOWED: "true"/' docker-compose.yml
5.4 Valider et démarrer
Vérifiez que le 
Caddyfile
 existe bien avant de démarrer les conteneurs.

Bash

docker compose config -q
docker compose up -d
docker compose ps
Le premier démarrage télécharge les images. L'état health: starting de Vaultwarden peut apparaître brièvement pendant son initialisation.

6. Vérifier HTTPS et approuver l'AC sur Windows
6.1 Exporter uniquement le certificat public — Ubuntu
Depuis le dossier du projet :

Bash

docker compose cp caddy:/data/caddy/pki/authorities/local/root.crt ./caddy-root.crt
curl --noproxy '*' --cacert ./caddy-root.crt -I --connect-timeout 10 --max-time 20 https://192.168.1.50/
sha256sum ./caddy-root.crt
Une réponse HTTP 200 confirme que la page répond avec une vérification TLS fondée sur cette AC.

N'exportez jamais root.key ni le répertoire complet caddy-data/ vers un dépôt ou un poste client. Seul root.crt, le certificat public, est nécessaire.

6.2 Copier et vérifier le certificat — PowerShell Windows
Adaptez UTILISATEUR_VM, l'adresse IP et le chemin distant si votre dossier de projet porte un autre nom :

PowerShell

scp UTILISATEUR_VM@192.168.1.50:~/vaultwarden-lab/caddy-root.crt "$env:USERPROFILE\Downloads\vaultwarden-root.crt"
Attendez la fin du transfert, puis calculez l'empreinte du fichier copié :

PowerShell

(Get-FileHash "$env:USERPROFILE\Downloads\vaultwarden-root.crt" -Algorithm SHA256).Hash
Comparez-la avec le résultat de sha256sum obtenu par SSH. Les deux empreintes de fichier doivent être identiques ; les différences de majuscules/minuscules n'ont pas d'importance. En cas de différence, n'importez pas le certificat.

6.3 Approuver le certificat — PowerShell Windows
Cette action ajoute l'AC locale de la VM aux autorités approuvées de l'utilisateur Windows courant. Les certificats émis par cette AC seront alors reconnus par les applications qui utilisent ce magasin de confiance. Faites-le uniquement sur un ordinateur que vous administrez ou avec l'autorisation nécessaire.

Après vérification de l'empreinte :

PowerShell

certutil.exe -user -addstore Root "$env:USERPROFILE\Downloads\vaultwarden-root.crt"
Confirmez uniquement l'installation du certificat Caddy vérifié. Ouvrez ou redémarrez Edge/Chrome, puis accédez à :

text

https://192.168.1.50
La page de connexion doit s'afficher sans alerte de certificat. Ne contournez pas une alerte et ne désactivez pas la vérification TLS pour la masquer.

7. Créer le compte et fermer les inscriptions
Ouvrez la page HTTPS sans alerte.
Créez votre compte depuis l'interface.
Choisissez un mot de passe maître unique et robuste. Ne le placez jamais dans les fichiers du projet ou dans GitHub.
Désactivez immédiatement les nouvelles inscriptions :
Bash

sed -i 's/SIGNUPS_ALLOWED: "true"/SIGNUPS_ALLOWED: "false"/' docker-compose.yml
docker compose up -d
Utilisez bien up -d : un simple docker compose restart ne prend pas en compte une modification des variables d'environnement du fichier Compose.

Aucun serveur SMTP n'est configuré dans ce projet ; les fonctions nécessitant l'envoi d'e-mails ne sont donc pas mises en place.

8. Vérifier la persistance
Les données sont stockées sur la VM grâce aux montages de répertoires, et non uniquement dans la couche du conteneur.

Pour tester cette propriété :

Créez une entrée fictive dans le coffre, sans vrai secret.
Depuis le dossier du projet, recréez les conteneurs :
Bash

docker compose down
docker compose up -d
docker compose ps
Reconnectez-vous au navigateur et vérifiez que l'entrée existe toujours.
Vérifiez également que le certificat reste approuvé : l'état de l'AC est conservé dans caddy-data/.
La persistance n'est pas une sauvegarde. Une suppression des dossiers ou une panne du disque de la VM peut toujours entraîner une perte de données. Aucune sauvegarde automatisée n'est incluse ici.

9. Commandes d'exploitation
À exécuter dans le dossier du projet :

Action	Commande
État des conteneurs	docker compose ps
Derniers journaux	docker compose logs --tail=80 vaultwarden caddy
Démarrer / appliquer une modification Compose	docker compose up -d
Arrêter les services sans supprimer les dossiers de données	docker compose down
Recréer Caddy après modification du Caddyfile	docker compose up -d --force-recreate caddy
Pour une mise à jour, consultez d'abord les notes de version et prévoyez une sauvegarde cohérente des données. Modifiez le tag Vaultwarden épinglé si vous souhaitez changer sa version, puis :

Bash

docker compose pull
docker compose up -d
docker compose ps
Un pull seul ne change pas une version Vaultwarden explicitement épinglée dans le fichier.

10. Dépannage et difficultés rencontrées
Lors du déploiement de laboratoire, les difficultés d'accès à Internet provenaient des paramètres DNS et de routage de la VM. Après correction avec les valeurs adaptées au réseau, Docker Hub a été accessible directement. Cela ne signifie pas qu'un proxy est inutile sur tous les réseaux : vérifiez la politique de votre établissement.

Diagnostic réseau — Ubuntu
Bash

ip -4 route
resolvectl --no-pager status
curl --noproxy '*' -4 -I --connect-timeout 10 --max-time 20 https://registry-1.docker.io/v2/
Pour cette dernière URL uniquement, une réponse 401 Unauthorized est normale sans authentification : elle confirme que le point d'entrée du registre est joignable. Les autres hôtes utilisés pour l'authentification et le téléchargement des images doivent aussi rester accessibles.

Symptôme	Vérifications
docker: unknown command: docker compose	Installer le plugin Compose v2 correspondant à l'installation Docker.
Resolving timed out	Vérifier les serveurs DNS et leur accessibilité. Un réseau d'établissement peut imposer ses DNS internes.
Connection timeout après résolution DNS	Vérifier la passerelle, les règles réseau et l'éventuelle obligation de proxy. Ne pas changer de passerelle au hasard.
Échec TLS lors d'un accès par IP	Vérifier la cohérence entre DOMAIN, l'adresse du site Caddy et default_sni.
Alerte de certificat dans le navigateur	Vérifier l'AC importée, son empreinte, le magasin de l'utilisateur Windows et l'adresse utilisée.
Coffre inutilisable sur une URL HTTP distante	Utiliser HTTPS avec un certificat approuvé ; les fonctions WebCrypto nécessitent un contexte sécurisé.
Réponse 502	Attendre l'initialisation puis consulter les journaux de Vaultwarden et Caddy.
Port déjà utilisé	Vérifier les services qui occupent les ports 80/443 avant de modifier ou d'arrêter un service existant.
Réseau perdu après un redémarrage de la VM	Vérifier la gestion persistante du réseau, notamment si le fichier Netplan est généré par cloud-init.
Pour les modifications réseau à distance, sauvegardez la configuration et privilégiez netplan try plutôt qu'une application aveugle. Si cloud-init gère le réseau, utilisez la méthode de configuration approuvée pour votre VM ; ne désactivez pas tous ses services. Ce dépôt ne modifie pas automatiquement le réseau de l'hôte.

11. Validation du laboratoire et contrôles restants
Les points suivants ont été observés pendant le déploiement :

Téléchargement des images et démarrage des deux conteneurs.
Réponse HTTPS 200 avec vérification du certificat par l'AC exportée.
Correspondance des empreintes SHA256 entre la VM et la copie Windows.
Accès au navigateur Windows confirmé après l'approbation du certificat.
À contrôler sur chaque installation avant de considérer le déploiement terminé :

 Premier compte créé et inscriptions refermées.
 Entrée de test conservée après recréation des conteneurs.
 Réseau de la VM conservé après redémarrage ou reprovisionnement.
 Accès réseau limité au périmètre souhaité.
Les ports publiés par Docker doivent être pris en compte dans la politique de filtrage de l'hôte et du réseau. Ne supposez pas qu'une adresse privée suffit à constituer un contrôle d'accès. Ce projet ne doit pas être exposé directement à Internet sans revue de sa configuration et de sa sécurité.
