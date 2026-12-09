# 300151732 - Création d'une machine virtuelle Ubuntu sur Proxmox

## ⚠️ Avis important - Correction de l'adresse IP

Lors de la réalisation du laboratoire, l'adresse IP
**10.7.236.172** a été configurée par erreur sur ma machine virtuelle.

Après vérification des consignes de professeur, l'adresse IP officiellement
attribuée à ma machine virtuelle est :

**10.7.236.171**

La configuration réseau a été corrigée avec succès.

La nouvelle adresse IP a été appliquée et vérifiée avec la commande :

```bash
hostname -I
```

Résultat :

```text
10.7.236.171
```

La configuration SSH et la clé publique du professeur ont été conservées.

### 📸 Preuve de correction

<p align="center">
  <img src="images/15-ip-corrigee.png" width="760" alt="Validation de la nouvelle adresse IP">
</p>

---

## 🎯 Objectif

L'objectif de ce laboratoire est de créer une machine virtuelle
Ubuntu Server sur le serveur Proxmox du groupe.

Les principales tâches sont :

- Créer une machine virtuelle Ubuntu Server.
- Configurer les ressources matérielles.
- Installer Ubuntu Server 24.04 LTS.
- Configurer le réseau.
- Installer et activer SSH.
- Ajouter la clé publique du professeur.
- Vérifier l'accès distant à la machine virtuelle.

---

## 1. Connexion à l'interface Proxmox

Connexion à l'interface web de gestion Proxmox.

<p align="center">
  <img src="images/01-interface-proxmox.png" width="760" alt="Interface Proxmox">
</p>

---

## 2. Création de la machine virtuelle

Création d'une nouvelle machine virtuelle Ubuntu Server
à partir de l'interface Proxmox.

<p align="center">
  <img src="images/02-creation-vm.png" width="760" alt="Création de la VM">
</p>

---

## 3. Validation de la configuration

Vérification des paramètres de la machine virtuelle
avant sa création.

Configuration :

- Système : Ubuntu Server 24.04 LTS
- Processeur : 2 vCPU
- Mémoire vive : 4096 Mo
- Disque dur : 32 Go

<p align="center">
  <img src="images/03-resume-creation-vm.png" width="760" alt="Résumé de la configuration">
</p>

---

## 4. Machine virtuelle créée

La machine virtuelle a été créée avec succès.

Nom :

```text
ubuntu-300151732
```

Identifiant Proxmox :

```text
102
```

<p align="center">
  <img src="images/04-vm-creee.png" width="760" alt="Machine virtuelle créée">
</p>

---

## 5. Installation d'Ubuntu Server

Démarrage de l'installation du système d'exploitation
Ubuntu Server 24.04 LTS.

<p align="center">
  <img src="images/05-installation-ubuntu.png" width="760" alt="Installation Ubuntu Server">
</p>

---

## 6. Configuration du compte utilisateur

Création du compte utilisateur Ubuntu.

Nom d'utilisateur :

```text
ubuntu
```

Nom de la machine :

```text
ubuntu-300151732
```

<p align="center">
  <img src="images/06-creation-utilisateur.png" width="760" alt="Configuration utilisateur">
</p>

---

## 7. Configuration SSH

Installation du serveur OpenSSH afin de permettre
l'administration de la machine virtuelle à distance.

<p align="center">
  <img src="images/07-configuration-ssh.png" width="760" alt="Configuration SSH">
</p>

---

## 8. Fin de l'installation

L'installation d'Ubuntu Server est terminée avec succès.

<p align="center">
  <img src="images/08-installation-terminee.png" width="760" alt="Installation terminée">
</p>

---

## 9. Première connexion

Première ouverture de session sur Ubuntu Server
avec l'utilisateur :

```bash
ubuntu
```

<p align="center">
  <img src="images/09-premiere-connexion .png" width="760" alt="Première connexion Ubuntu">
</p>

---

## 10. Vérification initiale de l'adresse IP

Vérification de la configuration réseau de la machine virtuelle.

Commandes utilisées :

```bash
hostname -I
```

```bash
ip a
```

Cette étape présente la configuration réseau initiale,
avant la correction de l'adresse IP.

<p align="center">
  <img src="images/10-adresse-ip.png" width="760" alt="Adresse IP initiale">
</p>

---

## 11. Connexion SSH depuis Windows PowerShell

Connexion à la machine virtuelle Ubuntu depuis
Windows PowerShell.

Cette capture documente la connexion réalisée
pendant la configuration initiale.

<p align="center">
  <img src="images/11-connexion-vm.png" width="760" alt="Connexion SSH PowerShell">
</p>

Après la correction de l'adresse IP, la commande
de connexion devient :

```powershell
ssh ubuntu@10.7.236.171
```

La connexion SSH avec cette nouvelle adresse
doit être vérifiée.

---

## 12. Installation et vérification de Nano

Installation de l'éditeur de texte Nano.

Commande :

```bash
sudo apt install nano
```

Nano permet de modifier les fichiers de configuration
directement depuis le terminal Ubuntu.

<p align="center">
  <img src="images/12-installation-nano.png" width="760" alt="Installation Nano">
</p>

---

## 13. Ajout de la clé SSH du professeur

Ajout de la clé publique SSH du professeur
afin de permettre une authentification sécurisée.

Création du dossier SSH :

```bash
mkdir -p ~/.ssh
```

Configuration des permissions :

```bash
chmod 700 ~/.ssh
```

Modification du fichier contenant les clés autorisées :

```bash
nano ~/.ssh/authorized_keys
```

Protection du fichier :

```bash
chmod 600 ~/.ssh/authorized_keys
```

Vérification :

```bash
cat ~/.ssh/authorized_keys
```

<p align="center">
  <img src="images/14-cle-prof.png" width="760" alt="Clé SSH du professeur">
</p>

La clé publique du professeur est maintenant enregistrée.

L'authentification nécessite que le professeur possède
la clé privée correspondante.

---

## 14. Correction de l'adresse IP

### 14.1 Problème rencontré

Lors de la configuration réseau de ma machine virtuelle,
j'ai utilisé par erreur l'adresse IP suivante :

```text
10.7.236.172
```

Cependant, cette adresse était attribuée à un autre étudiant.

L'adresse IP officiellement attribuée à ma machine virtuelle était :

```text
10.7.236.171
```

### 14.2 Modification de la configuration réseau

La correction a été effectuée dans le fichier
de configuration Netplan.

La configuration finale est :

```yaml
network:
  version: 2
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - 10.7.236.171/23
      routes:
        - to: default
          via: 10.7.237.1
      nameservers:
        addresses:
          - 8.8.8.8
          - 1.1.1.1
```

### 📸 Configuration corrigée

<p align="center">
  <img src="images/15-ip-corrigee.png" width="760" alt="Configuration Netplan corrigée">
</p>

### 14.3 Application de la configuration

Après modification, les commandes suivantes
ont été exécutées :

```bash
sudo netplan generate
```

```bash
sudo netplan apply
```

### 14.4 Vérification de la nouvelle adresse IP

Commande :

```bash
hostname -I
```

Résultat :

```text
10.7.236.171
```

La nouvelle adresse IP est maintenant active
sur la machine virtuelle.

### 📸 Validation de la correction

<p align="center">
  <img src="images/15-ip-corrigee.png" width="760" alt="Validation finale de l'adresse IP">
</p>

---

## 15. Informations de la machine virtuelle

| Élément | Valeur |
|---|---|
| Numéro étudiant | 300151732 |
| Nom de la VM | ubuntu-300151732 |
| Identifiant Proxmox | 102 |
| Système d'exploitation | Ubuntu Server 24.04 LTS |
| Processeur | 2 vCPU |
| Mémoire vive | 4096 Mo |
| Disque dur | 32 Go |
| Interface réseau | ens18 |
| Adresse IP finale | 10.7.236.171 |
| Masque réseau | /23 |
| Passerelle | 10.7.237.1 |
| SSH | Installé et configuré |
| Clé publique du professeur | Ajoutée |

---

## 16. Résultat

La machine virtuelle Ubuntu Server a été créée
avec succès sur le serveur Proxmox du groupe.

Les opérations suivantes ont été réalisées :

- Création de la machine virtuelle.
- Installation d'Ubuntu Server.
- Configuration du compte utilisateur.
- Installation du serveur OpenSSH.
- Installation de Nano.
- Configuration de la clé publique du professeur.
- Correction de l'adresse IP.
- Application de la configuration Netplan.
- Vérification de la nouvelle adresse IP.

L'adresse IP finale de la machine virtuelle est :

```text
10.7.236.171
```

---

## 17. Note de correction

Une erreur a été détectée lors de la configuration
réseau de la machine virtuelle.

L'adresse suivante avait été utilisée par erreur :

```text
10.7.236.172
```

Après vérification avec le professeur, l'adresse
attribuée était :

```text
10.7.236.171
```

La configuration a été corrigée et appliquée avec succès.

Cette correction n'a pas nécessité :

- La suppression de la machine virtuelle.
- La réinstallation d'Ubuntu Server.
- La recréation du compte utilisateur.
- La réinstallation du serveur SSH.
- La suppression de la clé publique du professeur.

La nouvelle adresse IP a été vérifiée avec :

```bash
hostname -I
```

Résultat :

```text
10.7.236.171
```

La connexion SSH depuis PowerShell et l'accès du professeur
restent à confirmer sur cette nouvelle adresse.

---

## Conclusion

Cette activité m'a permis de mettre en pratique
la création et l'administration d'une machine
virtuelle Ubuntu Server dans un environnement Proxmox.

J'ai appris à :

- Créer une machine virtuelle.
- Installer et configurer Ubuntu Server.
- Administrer un système Linux.
- Configurer un réseau avec Netplan.
- Utiliser SSH pour l'administration distante.
- Ajouter une clé publique SSH.
- Identifier et corriger une erreur de configuration réseau.

La correction de l'adresse IP m'a également permis
de mieux comprendre l'importance de respecter
les paramètres réseau attribués par le professeur.

La machine virtuelle utilise désormais l'adresse IP
**10.7.236.171**, conformément aux consignes du laboratoire.