# Laboratoire 4 : Gestion des comptes administrateurs Proxmox VE

## Informations générales

| Information | Description |
|---|---|
| Établissement | Collège Boréal |
| Cours | INF1085-201-26A-05 |
| Étudiant | Nabil Hafsi |
| Numéro étudiant | 300151732 |
| Laboratoire | 4.Root |
| Sujet | Gestion et sécurisation des comptes administrateurs Proxmox |
| Serveur utilisé | server198 |
| Adresse IP du serveur | 10.7.236.198 |
| Compte administrateur personnel | b300151732@pam |
| Environnement de travail | Proxmox VE et Windows PowerShell |

---

## 1. Introduction

La gestion des comptes administrateurs constitue un élément essentiel de la sécurité des infrastructures informatiques.

Dans un environnement de virtualisation Proxmox VE, l'utilisation systématique du compte `root` présente plusieurs risques, notamment le partage des identifiants, la difficulté d'attribution des actions administratives et l'augmentation des conséquences potentielles d'une compromission.

Ce laboratoire vise à mettre en application les bonnes pratiques de gestion des accès privilégiés en créant un compte administrateur individuel.

Les différentes opérations ont été réalisées sur le serveur Proxmox `server198`, à partir d'un poste Windows utilisant PowerShell pour les connexions SSH.

Le travail comprend la création d'un compte Linux, son intégration dans Proxmox, l'attribution des autorisations administratives, la configuration d'une authentification SSH par clé publique et la vérification des permissions.

---

## 2. Objectifs du laboratoire

### 2.1 Objectif général

Mettre en place un compte administrateur individuel sur un serveur Proxmox VE afin de réduire l'utilisation quotidienne du compte `root` et d'améliorer la gestion des accès.

### 2.2 Objectifs spécifiques

À la fin du laboratoire, les opérations suivantes doivent être réalisées :

1. Identifier le serveur Proxmox attribué au groupe.
2. Vérifier la connectivité réseau et la disponibilité du service SSH.
3. Établir une connexion SSH au serveur.
4. Créer un compte utilisateur Linux individuel.
5. Enregistrer cet utilisateur dans Proxmox VE.
6. Attribuer le rôle `Administrator` au compte personnel.
7. Vérifier les permissions à l'aide des listes de contrôle d'accès.
8. Tester l'authentification à l'interface Web Proxmox.
9. Établir une connexion SSH avec le compte personnel.
10. Générer une paire de clés cryptographiques ED25519.
11. Configurer l'authentification SSH par clé publique.
12. Effectuer les vérifications finales des comptes, rôles et permissions.

---

## 3. Environnement technique

Le laboratoire a été réalisé dans l'environnement suivant :

| Composant | Configuration |
|---|---|
| Plateforme de virtualisation | Proxmox VE |
| Serveur | server198 |
| Adresse IPv4 | 10.7.236.198 |
| Port de l'interface Web | 8006 |
| Port SSH | 22 |
| Poste client | Windows |
| Terminal utilisé | Windows PowerShell |
| Protocole d'administration distante | SSH |
| Algorithme de clé | ED25519 |
| Domaine d'authentification | PAM |
| Compte personnel | b300151732 |

### 3.1 Identification du serveur

La première opération a consisté à accéder à l'interface Web de Proxmox afin d'identifier le serveur utilisé pour le laboratoire.

L'interface permet de consulter les ressources disponibles, les machines virtuelles et les différentes fonctionnalités d'administration.

Le serveur identifié est `server198`, accessible à l'adresse `10.7.236.198`.

**Figure 1 : Interface de gestion du serveur Proxmox server198.**

<p align="center">
  <img src="images/01-serveur-proxmox.png" alt="Interface de gestion du serveur Proxmox" width="750">
</p>

---

## 4. Vérification de la connectivité réseau

### 4.1 Objectif

Avant d'établir une connexion SSH, il est nécessaire de vérifier que le serveur est accessible depuis le poste client.

Cette vérification permet de déterminer si le port TCP 22, utilisé par défaut par SSH, est accessible.

### 4.2 Commande exécutée

Depuis Windows PowerShell :

```powershell
Test-NetConnection 10.7.236.198 -Port 22
```

### 4.3 Résultat obtenu

```text
TcpTestSucceeded : True
```

Ce résultat indique que la connexion TCP vers le port 22 du serveur a réussi.

Il confirme l'accessibilité du service SSH au niveau réseau, sans toutefois garantir la réussite de l'authentification.

**Figure 2 : Vérification de la connectivité SSH depuis Windows PowerShell.**

<p align="center">
  <img src="images/02-test-connexion-ssh-proxmox.png" alt="Test de connectivité SSH" width="750">
</p>

---

## 5. Connexion initiale au serveur Proxmox

### 5.1 Objectif

Une connexion SSH initiale avec le compte `root` a été utilisée pour effectuer les opérations de configuration nécessitant des privilèges système élevés.

### 5.2 Commande exécutée

```powershell
ssh root@10.7.236.198
```

### 5.3 Résultat obtenu

Après authentification, l'invite de commande suivante a été obtenue :

```bash
root@server198:~#
```

Cette invite confirme l'ouverture d'une session administrateur sur le serveur Proxmox.

L'utilisation du compte `root` a été limitée aux opérations initiales de configuration et aux vérifications nécessitant des privilèges élevés.

**Figure 3 : Connexion SSH initiale au serveur Proxmox avec le compte root.**

<p align="center">
  <img src="images/03-connexion-ssh-proxmox.png" alt="Connexion SSH au serveur Proxmox" width="750">
</p>

---

## 6. Création du compte utilisateur Linux

### 6.1 Objectif

La création d'un compte personnel permet d'identifier individuellement l'administrateur et de limiter le recours au compte `root`.

Le compte créé pour ce laboratoire est :

```text
b300151732
```

### 6.2 Création de l'utilisateur

La commande suivante a été exécutée sur le serveur :

```bash
adduser b300151732
```

Lors de cette opération, un mot de passe a été défini et les informations du compte ont été renseignées.

### 6.3 Vérification de l'utilisateur

La création a été vérifiée à l'aide de la commande :

```bash
id b300151732
```

Résultat obtenu :

```text
uid=1004(b300151732) gid=1004(b300151732) groups=1004(b300151732),100(users)
```

### 6.4 Analyse

Le résultat confirme que :

- L'utilisateur `b300151732` existe.
- Son identifiant utilisateur est `1004`.
- Son groupe principal possède l'identifiant `1004`.
- Il appartient également au groupe `users`.

La création du compte Linux constitue la première étape de la mise en place d'une administration individualisée.

**Figure 4 : Création et vérification du compte utilisateur Linux.**

<p align="center">
  <img src="images/04-creation-utilisateur-linux.png" alt="Création du compte Linux personnel" width="750">
</p>

---

## 7. Intégration de l'utilisateur dans Proxmox VE

### 7.1 Objectif

Après la création du compte Linux, celui-ci doit être enregistré dans le système de gestion des utilisateurs de Proxmox.

Le domaine d'authentification PAM permet d'utiliser les identifiants du système Linux pour accéder à Proxmox.

### 7.2 Ajout de l'utilisateur

Commande exécutée :

```bash
pveum user add b300151732@pam
```

### 7.3 Vérification

```bash
pveum user list
```

La liste des utilisateurs confirme la présence du compte :

```text
b300151732@pam
```

Le compte est activé, comme l'indique la valeur `1` dans le champ `enable`.

### 7.4 Analyse

L'intégration du compte dans Proxmox permet son utilisation avec les mécanismes d'authentification et de gestion des permissions de la plateforme.

À cette étape, l'enregistrement du compte ne signifie pas encore que des privilèges administratifs lui ont été attribués.

**Figure 5 : Enregistrement et vérification du compte utilisateur dans Proxmox VE.**

<p align="center">
  <img src="images/05-ajout-utilisateur-proxmox.png" alt="Ajout du compte dans Proxmox" width="750">
</p>

---

## 8. Attribution des droits administrateur

### 8.1 Objectif

Le compte personnel doit disposer des permissions nécessaires pour effectuer les opérations d'administration demandées dans le laboratoire.

Proxmox utilise un système de contrôle d'accès basé sur des rôles et des listes de contrôle d'accès, appelées ACL.

### 8.2 Attribution du rôle

La commande suivante a été exécutée :

```bash
pveum aclmod / \
  -user b300151732@pam \
  -role Administrator
```

Cette commande attribue le rôle `Administrator` au compte personnel sur le chemin racine `/`.

### 8.3 Vérification des permissions

```bash
pveum acl list
```

Les informations suivantes ont été observées :

| Paramètre | Valeur |
|---|---|
| Chemin | / |
| Rôle | Administrator |
| Type | user |
| Utilisateur | b300151732@pam |
| Propagation | 1 |

### 8.4 Analyse

Le rôle `Administrator` donne des privilèges étendus dans Proxmox.

Le chemin `/` correspond au niveau racine de l'arborescence des permissions.

La valeur `propagate = 1` indique que les permissions sont propagées aux ressources situées sous ce chemin.

Cette configuration répond aux consignes du laboratoire. Toutefois, dans un environnement de production, le principe du moindre privilège recommande de limiter les autorisations aux ressources et aux opérations réellement nécessaires.

**Figure 6 : Attribution et vérification du rôle Administrator dans Proxmox.**

<p align="center">
  <img src="images/06-permissions-administrateur.png" alt="Attribution des permissions administrateur" width="750">
</p>

---

## 9. Vérification de l'accès à l'interface Web

### 9.1 Objectif

Cette étape vise à confirmer que le compte personnel peut être utilisé pour accéder à l'interface d'administration Proxmox.

### 9.2 Procédure

L'interface Web a été ouverte à l'adresse suivante :

```text
https://10.7.236.198:8006
```

L'authentification a été effectuée avec :

```text
Utilisateur : b300151732
Domaine : Linux PAM
```

### 9.3 Résultat

La connexion a réussi.

Le compte suivant apparaît dans l'interface :

```text
b300151732@pam
```

Cette vérification confirme que le compte personnel est opérationnel pour l'accès à l'interface Web de Proxmox.

**Figure 7 : Connexion à Proxmox VE avec le compte administrateur individuel.**

<p align="center">
  <img src="images/07-connexion-web-utilisateur.png" alt="Connexion Web avec le compte personnel" width="750">
</p>

---

## 10. Vérification de la connexion SSH personnelle

### 10.1 Objectif

L'objectif est de confirmer que l'utilisateur peut accéder au serveur Proxmox par SSH sans utiliser le compte `root`.

### 10.2 Commande exécutée

Depuis Windows PowerShell :

```powershell
ssh b300151732@10.7.236.198
```

### 10.3 Vérification de l'identité

Après la connexion, les commandes suivantes ont été exécutées :

```bash
whoami
```

```bash
hostname
```

Résultats obtenus :

```text
b300151732
server198
```

### 10.4 Analyse

La commande `whoami` confirme l'identité de l'utilisateur connecté.

La commande `hostname` confirme que la session est établie sur le serveur attendu.

La connexion SSH avec le compte personnel est donc fonctionnelle.

**Figure 8 : Vérification de la connexion SSH avec le compte Linux personnel.**

<p align="center">
  <img src="images/08-connexion-ssh-utilisateur.png" alt="Connexion SSH personnelle" width="750">
</p>

---

## 11. Vérification des clés SSH existantes

### 11.1 Objectif

Avant de générer une nouvelle paire de clés, il est recommandé de vérifier si une clé publique existe déjà sur le poste client.

Cette précaution permet d'éviter l'écrasement accidentel d'une clé existante.

### 11.2 Commande exécutée

```powershell
Get-ChildItem "$HOME\.ssh" -Filter "*.pub" -ErrorAction SilentlyContinue
```

### 11.3 Résultat

Aucun fichier de clé publique portant l'extension `.pub` n'a été trouvé dans le répertoire examiné.

Une nouvelle paire de clés a donc été générée pour ce laboratoire.

**Figure 9 : Vérification des clés publiques SSH existantes sur le poste Windows.**

<p align="center">
  <img src="images/09-verification-cles-ssh.png" alt="Vérification des clés SSH existantes" width="750">
</p>

---

## 12. Génération d'une paire de clés SSH ED25519

### 12.1 Objectif

L'authentification par clé publique permet de renforcer la sécurité des connexions SSH.

Elle repose sur une paire de clés cryptographiques :

- Une clé privée conservée sur le poste client.
- Une clé publique installée sur le serveur distant.

### 12.2 Génération des clés

Commande exécutée dans Windows PowerShell :

```powershell
ssh-keygen -t ed25519 -f "$HOME\.ssh\id_ed25519_proxmox" -C "b300151732@server198"
```

### 12.3 Fichiers générés

| Fichier | Fonction |
|---|---|
| id_ed25519_proxmox | Clé privée |
| id_ed25519_proxmox.pub | Clé publique |

La clé privée a été protégée par une phrase secrète.

### 12.4 Analyse

L'algorithme ED25519 est adapté à l'authentification SSH moderne.

La phrase secrète ajoute une protection supplémentaire à la clé privée en cas d'accès non autorisé au fichier.

La clé privée ne doit jamais être transférée vers le serveur ni publiée dans un dépôt GitHub.

**Figure 10 : Génération et vérification de la paire de clés SSH ED25519.**

<p align="center">
  <img src="images/10-creation-cle-ssh.png" alt="Génération des clés SSH ED25519" width="750">
</p>

---

## 13. Installation de la clé publique sur le serveur

### 13.1 Objectif

La clé publique doit être enregistrée sur le serveur afin d'autoriser l'authentification SSH avec la clé privée correspondante.

### 13.2 Installation

La commande suivante a été exécutée depuis Windows PowerShell :

```powershell
Get-Content "$HOME\.ssh\id_ed25519_proxmox.pub" | ssh b300151732@10.7.236.198 "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys; chmod 700 ~/.ssh; chmod 600 ~/.ssh/authorized_keys"
```

Cette commande permet :

1. De lire la clé publique sur le poste Windows.
2. De se connecter au serveur Proxmox.
3. De créer le répertoire `.ssh` si nécessaire.
4. D'ajouter la clé publique au fichier `authorized_keys`.
5. De définir les permissions appropriées.

### 13.3 Vérification de l'authentification

La connexion a ensuite été testée avec :

```powershell
ssh -i "$HOME\.ssh\id_ed25519_proxmox" b300151732@10.7.236.198
```

### 13.4 Résultat

Le système a demandé la phrase secrète associée à la clé privée.

Après sa saisie, la connexion a réussi.

L'invite suivante a été obtenue :

```bash
b300151732@server198:~$
```

Le mot de passe du compte Linux n'a pas été demandé lors de cette connexion.

### 13.5 Analyse

Ce résultat confirme le fonctionnement de l'authentification SSH par clé publique.

La phrase secrète demandée protège la clé privée locale. Elle ne doit pas être confondue avec le mot de passe du compte Linux.

**Figure 11 : Installation de la clé publique et validation de l'authentification SSH.**

<p align="center">
  <img src="images/11-installation-cle-publique.png" alt="Installation et validation de la clé SSH" width="750">
</p>

---

## 14. Vérifications administratives finales

Les vérifications finales ont été réalisées afin de confirmer la présence du compte personnel, les rôles disponibles et les permissions attribuées.

### 14.1 Vérification des utilisateurs Proxmox

Commande exécutée :

```bash
pveum user list
```

La liste confirme la présence du compte :

```text
b300151732@pam
```

Le compte est activé.

La présence de plusieurs comptes personnels démontre également l'utilisation d'une gestion individualisée des utilisateurs sur le serveur.

**Figure 12 : Liste des utilisateurs enregistrés dans Proxmox VE.**

<p align="center">
  <img src="images/12-utilisateurs-proxmox.png" alt="Liste des utilisateurs Proxmox" width="750">
</p>

### 14.2 Vérification des rôles

Commande exécutée :

```bash
pveum role list
```

La commande affiche les rôles disponibles dans Proxmox.

Parmi les rôles observés :

| Rôle | Fonction générale |
|---|---|
| Administrator | Administration complète |
| PVEAdmin | Administration des ressources Proxmox |
| PVEAuditor | Consultation et audit |
| PVEDatastoreAdmin | Administration des espaces de stockage |
| PVESysAdmin | Administration de certaines fonctions système |
| NoAccess | Absence d'accès |

Cette organisation permet d'attribuer différents niveaux de permissions selon les responsabilités des utilisateurs.

**Figure 13 : Liste des rôles disponibles dans Proxmox VE.**

<p align="center">
  <img src="images/13-roles-proxmox.png" alt="Liste des rôles Proxmox" width="750">
</p>

### 14.3 Vérification des listes de contrôle d'accès

Commande exécutée :

```bash
pveum acl list
```

La sortie confirme que le compte personnel possède les permissions suivantes :

| Paramètre | Valeur |
|---|---|
| Utilisateur | b300151732@pam |
| Rôle | Administrator |
| Chemin | / |
| Propagation | 1 |

Cette vérification confirme que l'attribution des droits administratifs a été enregistrée correctement.

**Figure 14 : Vérification finale des permissions ACL dans Proxmox.**

<p align="center">
  <img src="images/14-permissions-proxmox.png" alt="Vérification des permissions ACL" width="750">
</p>

---

## 15. Difficultés rencontrées et solutions apportées

### 15.1 Problème d'exécution de la commande pveum

Lors des vérifications effectuées avec le compte personnel, la commande suivante a été exécutée :

```bash
pveum user list
```

Le terminal a retourné :

```text
-bash: pveum: command not found
```

### 15.2 Vérification du programme

Afin de déterminer si le programme était installé, la commande suivante a été utilisée :

```bash
ls -l /usr/sbin/pveum
```

Résultat :

```text
-rwxr-xr-x 1 root root 102 May 15 2026 /usr/sbin/pveum
```

Ce résultat confirme que le programme existe sur le serveur.

### 15.3 Exécution avec le chemin complet

La commande suivante a ensuite été testée :

```bash
/usr/sbin/pveum user list
```

Le système a retourné :

```text
ipcc_send_rec[1] failed: Unknown error -1
ipcc_send_rec[2] failed: Unknown error -1
ipcc_send_rec[3] failed: Unknown error -1
Unable to load access control list: Unknown error -1
```

### 15.4 Analyse du problème

La première erreur indique que le programme `pveum` n'était pas accessible directement depuis le chemin de recherche des commandes de la session utilisateur.

La deuxième erreur montre que l'exécution du programme avec son chemin complet n'a pas permis d'accéder aux informations internes nécessaires.

Cette situation illustre la distinction entre deux mécanismes de sécurité :

1. Les privilèges du système d'exploitation Linux.
2. Les rôles et permissions attribués dans Proxmox VE.

Le rôle `Administrator` de Proxmox ne confère pas automatiquement les privilèges du compte Linux `root`.

### 15.5 Solution appliquée

Les vérifications administratives finales ont été effectuées depuis une session autorisée utilisant le compte `root`.

Les commandes suivantes ont alors fonctionné :

```bash
pveum user list
pveum role list
pveum acl list
```

Les résultats ont confirmé que le compte personnel était correctement enregistré et disposait du rôle attendu.

---

## 16. Analyse des bonnes pratiques de sécurité

### 16.1 Utilisation des comptes individuels

L'utilisation d'un compte distinct pour chaque administrateur facilite l'identification des utilisateurs responsables des opérations effectuées.

Elle permet également de gérer les autorisations individuellement et de révoquer un accès sans modifier les identifiants des autres administrateurs.

### 16.2 Limitation de l'utilisation du compte root

Le compte `root` possède des privilèges système étendus.

Son utilisation devrait être réservée aux opérations nécessitant réellement ces privilèges, notamment :

- La maintenance du système.
- Le dépannage.
- La récupération après incident.
- Certaines opérations de configuration et de réparation.

### 16.3 Authentification SSH par clé publique

L'utilisation d'une paire de clés ED25519 permet d'éviter l'authentification SSH par mot de passe du compte lors des connexions configurées pour utiliser cette clé.

La protection de la clé privée par une phrase secrète contribue à renforcer la sécurité.

### 16.4 Gestion des permissions Proxmox

Les rôles et les ACL permettent d'organiser les droits d'accès aux ressources.

Dans le cadre de ce laboratoire, le rôle `Administrator` a été attribué au compte personnel conformément aux consignes.

Dans un environnement de production, il serait préférable d'appliquer le principe du moindre privilège et de limiter les permissions aux opérations nécessaires.

### 16.5 Traçabilité des opérations

Les comptes individuels permettent d'associer les opérations aux identités des utilisateurs.

La traçabilité dépend également de la configuration et de la conservation des journaux d'activité.

Elle contribue aux activités d'audit, de dépannage et d'analyse des incidents.

---

## 17. Synthèse des résultats

| Opération | Résultat |
|---|---|
| Identification du serveur Proxmox | Réussie |
| Vérification du port SSH | Réussie |
| Connexion SSH initiale | Réussie |
| Création du compte Linux | Réussie |
| Intégration du compte dans Proxmox | Réussie |
| Attribution du rôle Administrator | Réussie |
| Connexion à l'interface Web | Réussie |
| Connexion SSH personnelle | Réussie |
| Vérification des clés existantes | Réussie |
| Génération de la paire de clés ED25519 | Réussie |
| Installation de la clé publique | Réussie |
| Authentification SSH par clé | Réussie |
| Vérification des utilisateurs Proxmox | Réussie |
| Vérification des rôles | Réussie |
| Vérification des permissions ACL | Réussie |

L'ensemble des opérations principales demandées dans le laboratoire a été réalisé et vérifié.

---

## 18. Conclusion

Ce laboratoire m'a permis de développer mes compétences en administration et en sécurisation d'un environnement de virtualisation Proxmox VE.

J'ai appris à créer un compte utilisateur Linux, à l'intégrer dans Proxmox et à lui attribuer des permissions administratives à l'aide des rôles et des listes de contrôle d'accès.

J'ai également mis en place une authentification SSH par clé publique ED25519, en protégeant la clé privée avec une phrase secrète.

Les difficultés rencontrées lors de l'exécution des commandes `pveum` m'ont permis de mieux comprendre la distinction entre les privilèges du système Linux et les autorisations propres à Proxmox.

Les vérifications finales ont confirmé que mon compte personnel `b300151732@pam` était actif, que l'accès Web fonctionnait et que les permissions administratives étaient correctement attribuées.

Ce travail démontre l'importance de la gestion individualisée des comptes, de la protection des accès distants et de l'application des bonnes pratiques de sécurité dans l'administration des infrastructures informatiques.

---

## 19. Référence

Collège Boréal. (2026). *INF1085-201-26A-05 : 4.Root, Comptes administrateurs Proxmox : bonnes pratiques*. GitHub.

https://github.com/CollegeBoreal/INF1085-201-26A-05/tree/main/4.Root