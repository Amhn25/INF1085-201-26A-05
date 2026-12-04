# Projet final — Wiki Santé bilingue

**Étudiante :** Rahma Taib  
**Identifiant Boréal :** 300155909  
**Cours :** INF1085  
**Projet :** création d’un wiki éducatif en français et en arabe

## 1. Présentation du projet

Wiki Santé est un site éducatif réalisé avec MediaWiki, le logiciel utilisé par Wikipédia. Il permet de consulter des informations générales sur la santé et le bien-être en français et en arabe.

Les articles abordent cinq thèmes :

| Français | العربية |
| --- | --- |
| Alimentation et hydratation | التغذية وشرب الماء |
| Sommeil et bien-être | النوم والراحة |
| Activité physique | النشاط البدني |
| Prévention et hygiène | الوقاية والنظافة |
| Santé mentale | الصحة النفسية |

**Avertissement :** ce wiki est un projet éducatif. Son contenu est informatif et ne remplace pas les conseils d’un professionnel de la santé. Il ne doit pas contenir de renseignements médicaux personnels.

## 2. Objectifs

- Déployer une application Web sur une machine virtuelle Ubuntu.
- Installer MediaWiki et configurer une base de données SQLite.
- Créer une page d’accueil et des articles en deux langues.
- Ajouter des liens entre les versions française et arabe.
- Documenter la réalisation avec des captures d’écran.

## 3. Environnement technique

| Élément | Configuration observée |
| --- | --- |
| Hyperviseur | Proxmox VE, serveur `server46` |
| Machine virtuelle | VM 102 — Rahma |
| Système | Ubuntu 24.04.5 LTS |
| Serveur Web | Apache2 |
| Langage côté serveur | PHP 8.3 |
| Application | MediaWiki 1.47.0 |
| Base de données | SQLite |
| Habillage | Timeless |
| Langues du contenu | Français et arabe |

La VM utilise un disque sur `nvme-storage`, à la suite du laboratoire de stockage.

## 4. Préparation de la machine virtuelle

La version d’Ubuntu et l’espace disponible ont été vérifiés :

```bash
hostname
cat /etc/os-release
df -h /
ss -lnt
```

La liste des paquets a été mise à jour, puis Apache et les composants PHP ont été installés :

```bash
sudo apt update
sudo apt install apache2 libapache2-mod-php php php-mbstring php-xml php-intl php-sqlite3 php-curl php-gd
```

Vérifications effectuées :

```bash
systemctl is-active apache2
php -v | head -1
```

Apache a répondu `active` et PHP 8.3.6 a été affiché. La page par défaut d’Apache a aussi été ouverte dans le navigateur.

> Ubuntu a signalé qu’un redémarrage était nécessaire pour charger un nouveau noyau. Aucun redémarrage n’a été documenté pendant ce projet.

## 5. Installation de MediaWiki

Le paquet Ubuntu disponible proposait MediaWiki 1.39. Une version plus récente a été téléchargée depuis le site officiel :

```bash
cd ~
wget -nc https://releases.wikimedia.org/mediawiki/1.47/mediawiki-1.47.0.tar.gz
tar -xzf mediawiki-1.47.0.tar.gz
```

Après vérification que le dossier cible n’existait pas, les fichiers ont été placés dans le répertoire Web :

```bash
sudo mv -T ~/mediawiki-1.47.0 /var/www/html/wiki
sudo chown -R root:root /var/www/html/wiki
```

L’assistant d’installation a été ouvert dans le navigateur à l’adresse :

```text
http://<adresse-ip-de-la-vm>/wiki/
```

![Assistant d’installation MediaWiki et sélection de la langue](images/01-installation-langue.png)

*Capture prise pendant l’installation.*

## 6. Base de données et configuration

SQLite a été choisi pour ce petit projet de laboratoire. Son répertoire a été placé **en dehors du répertoire Web**, avec des permissions restreintes :

```bash
sudo install -d -m 700 -o www-data -g www-data /var/lib/wiki-sante
```

Le nom de la base créée pendant l’installation était `Wiki_Santé`. L’existence du fichier SQLite a été vérifiée dans `/var/lib/wiki-sante`.

L’assistant a généré le fichier `LocalSettings.php`. Après transfert vers la VM et adaptation de la configuration, il a été placé dans `/var/www/html/wiki/` avec des permissions restreintes. Le wiki utilise l’habillage **Timeless** et l’interface par défaut en français.

**Important :** `LocalSettings.php` peut contenir des clés secrètes. Il ne faut pas le publier sur GitHub ni le montrer dans une capture. Les clés qui avaient été partagées pendant le dépannage ont été remplacées avant l’activation du site.

## 7. Dépannage

### Cache inaccessible

Une erreur interne de type `Cdb\Exception` est apparue. La vérification a montré que l’utilisateur du serveur Web ne pouvait pas écrire dans le dossier de cache initial. Un répertoire de cache accessible à `www-data` a été créé en dehors du site Web, puis indiqué dans la configuration :

```bash
sudo install -d -m 700 -o www-data -g www-data /var/cache/wiki-sante
```

Après ce changement, la page du wiki s’est affichée.

### Connexion et cookies

Le navigateur a ensuite affiché un message concernant les cookies. Un stockage de session en base de données a été configuré et un préfixe de cookie sans accent a été défini. La connexion avec le compte administrateur `Rahma` a ensuite été observée. Cette séquence ne prouve pas à elle seule la cause exacte du problème.

![Connexion au wiki avec le compte Rahma](images/02-connexion-admin.png)

*Capture prise avant la création du contenu.*

## 8. Contenu bilingue

Une page d’accueil présente le projet, les thèmes et les sources. Des pages ont été créées pour les articles en français et en arabe. Des liens permettent de naviguer entre les deux langues ; les articles ont été rédigés séparément, ils ne sont pas traduits automatiquement.

Une page d’accueil arabe a aussi été créée, avec un lien permettant de revenir à l’accueil français. L’étudiante a confirmé que la navigation fonctionnait.

![Page d’accueil bilingue pendant la création](images/03-accueil-bilingue-en-cours.png)

*Capture prise pendant la création : les liens arabes encore rouges indiquaient des articles qui restaient à créer. Une capture du résultat final avec les liens fonctionnels peut être ajoutée dans `images/`.*

## 9. Accès et sécurité

- Les pages sont consultables sans connexion ; la modification a été réservée au compte administrateur dans la configuration du laboratoire.
- La base SQLite et le cache sont situés hors du répertoire Web.
- Le site du laboratoire utilise **HTTP**, sans chiffrement. Il ne convient pas à des données sensibles ni à une utilisation en production. Pour un déploiement réel, il faudrait notamment configurer HTTPS, contrôler les accès, prévoir des sauvegardes et maintenir le logiciel à jour.
- Ne jamais publier de mots de passe, de clés secrètes, de base de données ou de fichier `LocalSettings.php`.

## 10. Vérifications et résultat

| Vérification | Résultat |
| --- | --- |
| Apache | Service actif observé |
| Wiki | Page d’accueil accessible depuis le navigateur |
| Compte administrateur | Connexion `Rahma` observée |
| Page en français | Création et lien bleu observés |
| Contenu arabe | Accueil bilingue observé ; création des pages et navigation confirmées par l’étudiante |
| Interface | Timeless affiché |

## 11. Sources

- [Documentation officielle MediaWiki](https://www.mediawiki.org/wiki/MediaWiki/fr)
- [Installation de MediaWiki](https://www.mediawiki.org/wiki/Manual:Installing_MediaWiki/fr)
- [Santé Canada](https://www.canada.ca/fr/sante-canada.html)
- [Organisation mondiale de la santé — français](https://www.who.int/fr)
- [منظمة الصحة العالمية — العربية](https://www.who.int/ar)
- [Guide alimentaire canadien](https://guide-alimentaire.canada.ca/fr/)

## Conclusion

Ce projet a permis de déployer MediaWiki sur une VM Ubuntu et de construire un wiki éducatif bilingue. Il a aussi permis de pratiquer l’administration Linux, l’installation d’un serveur Web, la configuration de SQLite, le dépannage et la documentation sur GitHub.
