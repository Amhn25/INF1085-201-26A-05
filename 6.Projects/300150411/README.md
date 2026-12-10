# Projet final — Aide-mémoire Linux interactif

**Étudiant :** Bourhane Kessouri  
**Matricule :** 300150411  
**Cours :** INF1085 — Administration Linux

## Objectif

Déployer sur une machine virtuelle Ubuntu un petit site Web qui aide à retrouver des commandes courantes d’administration Linux. Le site permet de rechercher et filtrer les commandes par catégorie, puis de les copier pour les utiliser dans le terminal.

Ce projet met en pratique la mise en place d’un serveur Web Nginx, sa configuration et la documentation de son exploitation.

## Fonctionnalités

- Recherche dans les commandes et leurs descriptions.
- Filtres Système, Réseau, Stockage et Services.
- Copie d’une commande avec un bouton.
- Mise en page adaptée aux téléphones et ordinateurs.
- En-têtes de sécurité et refus d’accès aux fichiers de configuration dans Nginx.

## Fichiers

- `site/` : page Web, styles et interactions.
- `nginx/linux-pratique.conf` : configuration du site dans Nginx sur le port 8080.
- `install.sh` : installe Nginx, copie les fichiers et valide la configuration avant le démarrage.

## Installation sur Ubuntu

Copier le dossier `300150411` sur la VM, puis exécuter :

```bash
cd 300150411
sudo bash install.sh
```

Si le pare-feu UFW est actif, autoriser le port du site tout en gardant l’accès SSH :

```bash
sudo ufw allow OpenSSH
sudo ufw allow 8080/tcp
sudo ufw status
```

Depuis un appareil connecté au réseau du collège, ouvrir `http://ADRESSE_DE_LA_VM:8080` en remplaçant l’adresse par celle affichée dans Proxmox ou Ubuntu.

## Vérifications sur la VM

```bash
sudo nginx -t
systemctl status nginx --no-pager
ss -ltnp | grep ':8080'
curl -I http://127.0.0.1:8080
```

Les résultats et les captures d’écran seront ajoutés après l’installation et la vérification sur la VM. Le site n’est pas encore déployé; son accès dépend de la disponibilité de la VM et du réseau du collège.

## Sécurité et limites

Le serveur écoute sur le réseau local du laboratoire en HTTP et ne doit pas recevoir de mots de passe ni de données personnelles. La configuration ajoute des en-têtes de sécurité et masque la version de Nginx. HTTPS n’est pas configuré : une utilisation publique demanderait un nom de domaine et un certificat TLS.