# 🎀✨ Déploiement d'une application Flutter Web ✨🎀
🌸 Projet INF1085 | Collège Boréal
💗 Étudiante : Mouna Kaci
🎓 Programme : Techniques des systèmes informatiques
📚 Cours : INF1085
🐧 Machine virtuelle : Kali Linux
🌐 Serveur Web : Nginx
💻 Adresse IP : 10.7.236.183

# 🌷 1. Présentation du projet
Ce projet consiste à déployer une application Flutter Web sur une machine virtuelle Kali Linux, en utilisant le serveur Web Nginx.

L'objectif est de rendre l'application accessible depuis un navigateur sur le réseau du laboratoire.

# 🎯 Objectifs
💻 Compiler une application Flutter pour le Web.
🐧 Utiliser une machine virtuelle Linux.
🔐 Transférer les fichiers avec SSH et SCP.
🌐 Configurer le serveur Nginx.
🛠️ Résoudre les problèmes de déploiement.
# 🎀 2. Technologies utilisées
💕 Technologie	🌸 Utilisation
Flutter / Dart	Développement de l'application
Windows PowerShell	Compilation et transfert
Kali Linux	Machine virtuelle
SSH / SCP	Connexion et transfert
Nginx	Hébergement Web
Firefox	Tests de l'application
# 🌸 3. Structure du projet
L'application Flutter est organisée comme suit :
``
lib/
├── main.dart
├── models/
├── services/
├── screens/
└── widgets/
Après compilation, Flutter génère le dossier :

``
build/web/
├── assets/
├── canvaskit/
├── icons/
├── flutter.js
├── flutter_bootstrap.js
├── main.dart.js
├── index.html
├── manifest.json
└── version.json
💡 Ce dossier contient les fichiers nécessaires pour exécuter l'application dans un navigateur.

# 💗 4. Compilation Flutter Web
La compilation a été effectuée depuis Windows PowerShell.

💻 Commande
flutter build web
✅ Résultat : création du dossier build/web contenant l'application Web compilée.

![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300156497/Capture%20d'%C3%A9cran%202026-12-08%20123508.png?raw=true)

# 🌷 5. Transfert vers Kali Linux
🔐 Démarrage du service SSH
Sur la machine virtuelle Kali :

sudo service ssh start
📂 Transfert avec SCP
Depuis le dossier build/web dans PowerShell :

scp -r * mouna@10.7.236.183:/home/mouna/site/web/
✅ Les fichiers ont été transférés avec succès vers la machine virtuelle.

# 🎀 6. Configuration de Nginx
Lors du déploiement, un conflit a été rencontré entre Apache et Nginx sur le port 80.

🔍 Vérification du port
sudo ss -tulpn | grep :80
🛠️ Arrêt d'Apache
sudo service apache2 stop
🌐 Démarrage de Nginx
sudo service nginx start
✅ Vérification
sudo service nginx status
Résultat obtenu :

Active: active (running)
🌸 Le serveur Nginx fonctionne correctement !

![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300156497/Capture%20d'%C3%A9cran%202026-12-08%20123529.png?raw=true)

# 💕 7. Déploiement des fichiers
Les fichiers Flutter ont été copiés dans le répertoire Web de Nginx.

sudo cp -rv ~/site/web/* /var/www/html/
🔍 Vérification
ls /var/www/html
✅ Les fichiers index.html, main.dart.js, flutter_bootstrap.js et les autres ressources sont présents sur le serveur.

# 🛠️ 8. Problèmes rencontrés et solutions
⚠️ Problème 1 : conflit sur le port 80
Cause : Apache utilisait déjà le port 80.

Solution : arrêter Apache, puis démarrer Nginx.

✅ Problème résolu.

⚠️ Problème 2 : page blanche dans Firefox
Lors du premier test, l'application affichait une page blanche.

La console Firefox (F12) indiquait :

404 flutter_bootstrap.js
Cause : certains fichiers Flutter n'avaient pas été transférés correctement.

Solution : transférer de nouveau tous les fichiers du dossier build/web.

✅ Après correction, l'application fonctionne !

# 🌐 9. Validation du déploiement
L'application est maintenant accessible depuis le navigateur Web.

💗 Adresse du serveur
🔗 http://10.7.236.183

🖥️ Accès local sur Kali
🔗 http://localhost

✅ Tests réalisés
✅ Nginx fonctionne correctement.
✅ Les fichiers Flutter sont présents.
✅ L'erreur 404 a été corrigée.
✅ L'application s'affiche dans Firefox.
✅ L'application est accessible sur le réseau.

![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300156497/Capture%20d'%C3%A9cran%202026-12-08%20123544.png?raw=true)

# 💖 11. Conclusion
Ce projet m'a permis de mettre en pratique mes connaissances en Flutter Web, Linux, SSH, SCP et Nginx.

J'ai appris à compiler une application Flutter, à transférer ses fichiers vers une machine virtuelle et à configurer un serveur Web.

J'ai également réussi à résoudre plusieurs problèmes, notamment le conflit entre Apache et Nginx ainsi qu'une erreur HTTP 404 causée par un fichier manquant.

🎉 L'application Flutter Web est maintenant déployée et accessible depuis le réseau du laboratoire !

![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300156497/Capture%20d'%C3%A9cran%202026-12-08%20123605.png?raw=true)

🎀✨ Projet réalisé par Mouna Kaci ✨🎀
💗 Collège Boréal | INF1085 💗

🌸 Flutter Web • Kali Linux • Nginx 🌸
