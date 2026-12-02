# INF1085 — Administration Linux

## Installation et configuration de Proxmox VE

| Information | Détail |
|---|---|
| Étudiant | Arezki Aidene |
| Numéro étudiant | 300151505 |
| Établissement | Collège Boréal |
| Serveur physique | HP ProLiant DL360 G7 — à confirmer |
| Logiciel | Proxmox VE 9.2 |
| Nœud Proxmox de référence | server1 |
| Interface Web de référence | https://10.7.236.240:8006/ |

---

> Les illustrations et les paramètres techniques sont issus du rapport de référence de Mohammed Mati. Les informations propres à mon serveur restent à confirmer.

## 1. Présentation du laboratoire

L'objectif de ce laboratoire est de préparer un serveur physique et d'installer Proxmox Virtual Environment afin de disposer d'une plateforme de virtualisation.

Ce travail comprend la préparation d'une clé USB d'installation, le démarrage du serveur, la sélection du disque, la configuration du compte administrateur et la configuration du réseau.

## 2. Matériel utilisé

Les caractéristiques matérielles indiquées dans le relevé du laboratoire sont les suivantes :

| Élément | Caractéristiques |
|---|---|
| Modèle | HP ProLiant DL360 G7 |
| BIOS | ProLiant System BIOS P68 — 05/05/2011 |
| Processeurs | 2 × Intel Xeon E5540 à 2,53 GHz |
| Cœurs physiques | 8 |
| Hyperthreading | Activé |
| Mémoire RAM | 64 Go |
| Protection mémoire | Advanced ECC Support |
| Gestion à distance | iLO 3 |

Ces caractéristiques restent à confirmer directement sur le serveur.

<p align="center">
  <img src="https://github.com/user-attachments/assets/4815ab83-73bd-4b81-9edf-fcfb78822b49" width="800">
</p>

*Figure 1 — Serveur physique et clé USB d'installation.*

<p align="center">
  <img src="https://github.com/user-attachments/assets/4460cfc8-a233-4641-ba7b-acaf47e96766" width="800">
</p>

*Figure 2 — Démarrage du serveur HP ProLiant.*

<p align="center">
  <img src="https://github.com/user-attachments/assets/87ae1915-e328-4354-9521-2aa92ea31d99" width="800">
</p>

*Figure 3 — Informations concernant les processeurs et la mémoire.*

## 3. Démarrage sur la clé USB

La clé USB contenant l'image ISO de Proxmox VE est branchée sur un port USB situé à l'avant du serveur.

Dans les options du BIOS, il faut sélectionner :

**One Time Boot to USB DriveKey**

Cette option permet de démarrer temporairement sur la clé USB sans modifier définitivement l'ordre de démarrage du serveur.

<p align="center">
  <img src="https://github.com/user-attachments/assets/d2b5cc8c-a65d-4562-b9bf-d64c23c03230" width="800">
</p>

*Figure 4 — Sélection du démarrage sur la clé USB.*

## 4. Lancement de l'installateur graphique

Après le démarrage sur la clé USB, le menu d'installation de Proxmox VE apparaît.

L'option sélectionnée est :

**Install Proxmox VE (Graphical)**

<p align="center">
  <img src="https://github.com/user-attachments/assets/bf8c226c-ea1f-4852-bd28-4f53afc74e72" width="800">
</p>

*Figure 5 — Menu d'installation de Proxmox VE.*

### Modification des paramètres de démarrage

Pour résoudre les problèmes d'affichage rencontrés sur le serveur, il faut appuyer sur la touche **e** afin de modifier les paramètres de démarrage.

Le paramètre suivant est ajouté à la ligne du noyau :

```bash
nomodeset
```

Ce paramètre permet de contourner certains problèmes liés à l'affichage graphique pendant le démarrage.

Il faut ensuite utiliser **Ctrl + X** pour poursuivre l'installation.

<p align="center">
  <img src="https://github.com/user-attachments/assets/0d45f4e6-7d6d-4464-93f5-7ef214d3b09f" width="800">
</p>

*Figure 6 — Ajout du paramètre nomodeset.*

<p align="center">
  <img src="https://github.com/user-attachments/assets/3ad1168a-a5cc-436b-9c4a-6ee46422dcc0" width="800">
</p>

*Figure 7 — Chargement de l'installateur Proxmox VE.*

## 5. Détection du support d'installation et du réseau

Pendant le chargement, l'installateur effectue plusieurs opérations :

- Recherche du support d'installation.
- Vérification du lecteur `/dev/sr0`.
- Détection du support USB `/dev/sdb`.
- Détection des interfaces réseau.
- Réception des offres DHCP.

La réception des offres DHCP indique que le serveur peut communiquer avec un serveur DHCP sur le réseau du laboratoire.

## 6. Acceptation de la licence

L'installateur affiche le contrat de licence de Proxmox VE.

Pour continuer, il faut accepter les conditions d'utilisation en cliquant sur **I agree**.

<p align="center">
  <img src="https://github.com/user-attachments/assets/440ecb65-0870-4dd5-9782-7d84d26d58b2" width="800">
</p>

*Figure 8 — Acceptation du contrat de licence.*

## 7. Sélection du disque d'installation

L'installateur présente les différents périphériques de stockage disponibles sur le serveur.

| Périphérique | Capacité | Choix |
|---|---|---|
| `/dev/nvme0n1` | 953,87 GiB | Non sélectionné |
| `/dev/sda` | 273,40 GiB | Sélectionné |

Le disque `/dev/sda` est sélectionné dans la liste **Target Harddisk**.

Il faut vérifier attentivement le disque choisi, car l'installation efface les données et les partitions présentes sur celui-ci.

<p align="center">
  <img src="https://github.com/user-attachments/assets/7858d57f-d3b0-48b9-a69c-532da9ccfed1" width="800">
</p>

*Figure 9 — Présentation des périphériques de stockage.*

<p align="center">
  <img src="https://github.com/user-attachments/assets/19f61c65-725e-483d-a4b9-5d0bfacb537b" width="800">
</p>

*Figure 10 — Sélection du disque /dev/sda.*

## 8. Configuration du compte administrateur

Cette étape consiste à configurer le mot de passe du compte administrateur `root` et à renseigner une adresse courriel.

Le compte `root` possède les privilèges nécessaires pour administrer le serveur Proxmox.

L'adresse courriel permet de recevoir les notifications du serveur selon la configuration du système.

Pour des raisons de sécurité, le mot de passe administrateur n'est pas affiché dans ce document.

<p align="center">
  <img src="https://github.com/user-attachments/assets/84065305-7dfc-4386-95aa-5a086f88d39a" width="800">
</p>

*Figure 11 — Configuration du mot de passe et du courriel.*

## 9. Configuration du réseau

La configuration réseau permet d'accéder à l'interface d'administration de Proxmox depuis un autre ordinateur.

Voici les paramètres indiqués dans le relevé de référence :

| Paramètre | Valeur |
|---|---|
| Interface réseau | nic0 |
| Adresse MAC | 3c:d9:2b:ec:fb:a4 |
| Pilote réseau | bnx2 |
| Nom d'hôte | server240.labinfo.local |
| Adresse IPv4 | 10.7.236.240/23 |
| Masque de sous-réseau | 255.255.254.0 |
| Passerelle | 10.7.236.1 |
| Serveur DNS | 8.8.8.8 |

L'option **Pin network interface names** permet de stabiliser les noms des interfaces réseau.

Les paramètres de mon serveur doivent être vérifiés avant leur utilisation.

<p align="center">
  <img src="https://github.com/user-attachments/assets/f93c8709-1e0e-494a-9263-38774060186e" width="800">
</p>

*Figure 12 — Configuration des paramètres réseau.*

## 10. Vérification du résumé de l'installation

Avant de lancer l'installation, il faut vérifier l'ensemble des paramètres affichés dans le résumé.

| Paramètre | Valeur du relevé |
|---|---|
| Système de fichiers | ext4 |
| Disque cible | /dev/sda |
| Pays | Canada |
| Fuseau horaire | America/Toronto |
| Clavier | en-us |
| Interface réseau | nic0 |
| Nom du serveur | server237 |
| Adresse IP | 10.7.236.240/23 |
| Passerelle | 10.7.240.1 |
| DNS | 8.8.8.8 |

> Les noms de serveur et les passerelles diffèrent entre les relevés. Ces valeurs restent à confirmer.

L'option **Automatically reboot after successful installation** permet au serveur de redémarrer automatiquement après l'installation.

Après vérification, il faut cliquer sur **Install**.

<p align="center">
  <img src="https://github.com/user-attachments/assets/921086c8-e0d2-4228-84c5-e53aa7f0aedd" width="800">
</p>

*Figure 13 — Résumé des paramètres avant l'installation.*

## 11. Installation de Proxmox VE

Pendant l'installation, le système effectue automatiquement les opérations suivantes :

1. Création des partitions du disque.
2. Création des volumes logiques LVM.
3. Extraction des paquets du système.
4. Installation des composants de Proxmox VE.
5. Application des paramètres réseau.
6. Installation du chargeur de démarrage.
7. Redémarrage du serveur.

<p align="center">
  <img src="https://github.com/user-attachments/assets/62646a16-5738-4e6f-88a2-fda97f8a845c" width="800">
</p>

*Figure 14 — Préparation du stockage pendant l'installation.*

### Gestion d'un ancien groupe de volumes LVM

Pendant l'installation, un ancien groupe de volumes nommé `pve` a été détecté sur le périphérique :

```bash
/dev/nvme0n1p3
```

L'installateur propose de renommer cet ancien groupe de volumes :

```bash
pve-OLD-810787F6
```

Cette opération permet d'éviter un conflit entre l'ancien groupe de volumes et celui de la nouvelle installation.

Le renommage ne garantit pas l'intégrité des anciennes données.

<p align="center">
  <img src="https://github.com/user-attachments/assets/fd6586bb-2220-42e3-a139-6179607cbfc1" width="800">
</p>

*Figure 15 — Extraction et installation des paquets du système.*

## 12. Premier démarrage du serveur

Une fois l'installation terminée, le serveur redémarre et affiche l'adresse de son interface d'administration Web.

<p align="center">
  <img src="https://github.com/user-attachments/assets/903e5f89-7000-4c6b-aa5f-580d7b9ffb66" width="800">
</p>

*Figure 16 — Écran de fin d'installation de Proxmox VE.*

L'interface Web du serveur de référence est accessible à l'adresse suivante :

```text
https://10.7.236.240:8006/
```

Les informations de connexion sont :

| Paramètre | Valeur |
|---|---|
| Utilisateur | root |
| Mot de passe | Défini pendant l'installation |
| Authentification | Linux PAM |
| Port HTTPS | 8006 |

### Configuration de la machine virtuelle Debian de référence

| Paramètre | Valeur |
|---|---|
| Nœud Proxmox | server1 |
| Version Proxmox | 9.2.2 |
| Système d'exploitation | Debian 13 |
| Interface graphique | GNOME |
| Processeur virtuel | 1 vCPU |
| Mémoire RAM | 2 Gio |
| Disque virtuel | 32 Gio |
| Interface réseau | ens18 |

Ces ressources correspondent à la VM du rapport de référence. Les paramètres de ma propre VM restent à confirmer.

### Connexion SSH

Pour se connecter à une machine virtuelle Debian depuis PowerShell, la syntaxe est :

```powershell
ssh utilisateur@adresse_ip
```

Il faut remplacer `utilisateur` et `adresse_ip` par les informations de la machine virtuelle utilisée.

## 13. Messages rencontrés pendant le démarrage

Pendant le démarrage de l'installateur, certains messages concernant les modules du noyau ont été observés.

| Module | Message |
|---|---|
| shpchp | Module introuvable |
| radeonfb | No such device |

Ces messages n'ont pas empêché la poursuite de l'installation dans le relevé fourni.

Leur cause exacte reste à confirmer.

## 14. Bilan du laboratoire

| Étape | Résultat du relevé |
|---|---|
| Préparation de la clé USB | Réalisée |
| Démarrage sur la clé USB | Réussi |
| Ajout du paramètre nomodeset | Réalisé |
| Lancement de l'installateur | Réussi |
| Acceptation de la licence | Réalisée |
| Sélection du disque | Réalisée |
| Configuration du compte root | Réalisée |
| Configuration réseau | À confirmer |
| Gestion des volumes LVM | Réalisée |
| Installation de Proxmox VE | Terminée |
| Redémarrage du serveur | Réalisé |
| Accès à l'interface Web | Observé sur le serveur de référence |

## 15. Compétences développées

Ce laboratoire permet de développer plusieurs compétences en administration Linux et en virtualisation :

- Préparer une clé USB d'installation.
- Configurer le démarrage d'un serveur physique.
- Utiliser les options du BIOS.
- Modifier les paramètres de démarrage du noyau Linux.
- Installer Proxmox VE.
- Configurer un compte administrateur.
- Configurer les paramètres réseau.
- Comprendre la gestion des volumes LVM.
- Accéder à une interface d'administration Web.
- Documenter les différentes étapes d'une installation.

## 16. Conclusion

Ce laboratoire présente les différentes étapes nécessaires à l'installation et à la configuration d'un serveur Proxmox VE.

Il permet de comprendre le fonctionnement d'une plateforme de virtualisation, la préparation d'un serveur physique, la gestion du stockage et la configuration du réseau.

Proxmox VE constitue une plateforme permettant de créer, de configurer et d'administrer des machines virtuelles et des conteneurs.

La prochaine étape consiste à vérifier la configuration de mon environnement, à créer des machines virtuelles et à configurer les accès à distance avec SSH.

---

## Source des illustrations

Les 16 illustrations proviennent du rapport de référence fourni par Mohammed Mati. Elles sont utilisées pour documenter les étapes d'installation. Leur disponibilité et leur correspondance avec mon environnement restent à vérifier.

---

**Réalisé par :** Arezki Aidene

**Numéro étudiant :** 300151505

**Cours :** INF1085 — Administration Linux

**Établissement :** Collège Boréal
