# 6.Projects — Serveur Web Nginx

## Réalisation

J’ai installé Nginx sur Ubuntu Server avec `sudo apt-get install -y nginx`, puis ajouté une page d’accueil personnalisée dans `/var/www/html/index.html`.

## Vérifications

- `sudo nginx -t` a confirmé que la configuration est valide.
- `systemctl is-active nginx` a retourné `active`.
- `curl -I http://localhost` a retourné `HTTP/1.1 200 OK`.
- Le navigateur a affiché la page « Projet INF1085 - Serveur Web Nginx sur Ubuntu Server ».

## Capture du test dans Edge

![Page du projet servie par Nginx](nginx-projet.jpeg)
