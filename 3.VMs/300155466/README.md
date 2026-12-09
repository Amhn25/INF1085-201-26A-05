# Laboratoire 3 – Création et configuration d'une machine virtuelle Ubuntu

## Informations générales

- Étudiante : Hana Rekhila
- Matricule : 300155466
- Cours : INF1085-201-26A-05
- Session : Automne 2026
- Environnement : Proxmox VE 9.2.2

## 1. Objectif du laboratoire

L'objectif de ce laboratoire est de créer une machine virtuelle Ubuntu sur Proxmox, de configurer son réseau avec une adresse IP statique et de vérifier son accessibilité à distance avec SSH.

## 2. Informations de la machine virtuelle

| Paramètre | Valeur |
|---|---|
| Serveur | server46 |
| ID de la VM | 108 |
| Nom de la VM | hana |
| Système d'exploitation | Ubuntu 24.04 LTS |
| Utilisateur | ubuntu |
| Interface réseau | ens18 |
| Adresse IP statique | 10.7.236.178/23 |
| Masque réseau | 255.255.254.0 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |

## 3. Création de la machine virtuelle

Dans l'interface Proxmox, j'ai créé une nouvelle machine virtuelle avec le numéro 108 et le nom hana.

![Création de la VM](01-creation-vm.png)

### Configuration du stockage

Configuration du disque virtuel destiné à recevoir le système Ubuntu.

![Configuration du stockage](02-stockage.png)

### Configuration de la mémoire

Attribution de la mémoire vive à la machine virtuelle.

![Configuration de la mémoire](04-memoire.png)

### Configuration du réseau

Configuration de la carte réseau virtuelle pour permettre la communication avec le réseau du collège.

![Configuration du réseau](05-network.png)

### Confirmation de la création

Vérification des paramètres avant de terminer la création de la machine virtuelle.

![Confirmation de la création](06-confirmation-vm.png)

## 4. Installation d'Ubuntu

### Démarrage de l'installation

Après la création de la machine virtuelle, j'ai démarré l'installation du système Ubuntu.

![Démarrage Ubuntu](09-demarrage-ubuntu.png)

### Partitionnement du disque

Configuration du stockage avec LVM pendant l'installation.

![Partitionnement LVM](10-partitionnement-lvm.png)

### Configuration du profil

Création du compte utilisateur ubuntu et configuration du nom de la machine hana.

![Configuration du profil](11-configuration-profil.png)

### Configuration du serveur SSH

Configuration du service SSH afin de pouvoir accéder à la machine virtuelle à distance.

![Configuration SSH](12-configuration-ssh.png)

### Fin de l'installation

Une fois l'installation terminée, la machine virtuelle est prête à être utilisée.

![Installation terminée](13-installation-terminee.png)

## 5. Première connexion

Après l'installation, je me suis connectée à Ubuntu avec mon compte utilisateur.

![Première connexion](14-premiere-connexion.png)

Pour vérifier la configuration réseau initiale, j'ai utilisé les commandes suivantes :

```bash
ip a
ip route
```

La machine virtuelle avait initialement reçu l'adresse IP 10.7.237.175 automatiquement par DHCP.

Cette adresse était temporaire et devait être remplacée par l'adresse attribuée par le professeur.

## 6. Mise à jour du système

J'ai mis à jour les paquets Ubuntu avec les commandes suivantes :

```bash
sudo apt update
sudo apt upgrade -y
```

Les mises à jour permettent de maintenir le système à jour et d'améliorer sa sécurité.

## 7. Configuration de l'adresse IP statique

L'adresse IP attribuée par le professeur est :

**10.7.236.178/23**

Pour identifier le fichier de configuration réseau :

```bash
ls /etc/netplan/
```

Pour consulter la configuration initiale :

```bash
sudo cat /etc/netplan/50-cloud-init.yaml
```

Pour modifier la configuration :

```bash
sudo nano /etc/netplan/50-cloud-init.yaml
```

J'ai désactivé le DHCP et configuré les paramètres suivants :

```yaml
network:
  version: 2
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - 10.7.236.178/23
      routes:
        - to: default
          via: 10.7.237.1
      nameservers:
        addresses:
          - 8.8.8.8
```

![Configuration réseau](15-configuration-reseau.png)

Pour empêcher Cloud-Init de remplacer la configuration réseau :

```bash
echo 'network: {config: disabled}' | sudo tee /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
```

Pour vérifier et appliquer la configuration :

```bash
sudo netplan generate
sudo netplan apply
```

La connexion SSH initiale a été interrompue à la suite du changement d'adresse IP.

## 8. Connexion SSH depuis PowerShell

Depuis Windows PowerShell, je me suis reconnectée à la machine virtuelle avec sa nouvelle adresse IP :

```powershell
ssh ubuntu@10.7.236.178
```

La connexion SSH a réussi avec le compte ubuntu.

Cette connexion permet d'administrer la machine virtuelle sans utiliser directement la console Proxmox.

## 9. Vérification de la configuration réseau

### Vérification de l'adresse IP

```bash
ip a
```

Résultat obtenu :

```text
inet 10.7.236.178/23
```

L'interface ens18 possède maintenant l'adresse IP statique attribuée par le professeur.

### Vérification de la passerelle

```bash
ip route
```

Résultat obtenu :

```text
default via 10.7.237.1 dev ens18 proto static
10.7.236.0/23 dev ens18 proto kernel scope link src 10.7.236.178
```

![Vérification de la route](16-ip-route.png)

### Vérification de la connexion Internet

```bash
ping -c 4 8.8.8.8
```

Cette commande permet de vérifier la communication avec Internet.

Le test réalisé avant le changement d'adresse IP a confirmé une connexion Internet fonctionnelle. Ce test doit être répété avec la nouvelle adresse statique.

## 10. Résultats

| Vérification | Résultat |
|---|---|
| Création de la VM 108 | Réussie |
| Installation Ubuntu | Réussie |
| Mise à jour du système | Réussie |
| Configuration IP statique | Réussie |
| Désactivation du DHCP | Réussie |
| Configuration de la passerelle | Réussie |
| Connexion SSH depuis PowerShell | Réussie |
| Test Internet avec la nouvelle IP | À vérifier |

## 11. Conclusion

Ce laboratoire m'a permis de créer et de configurer une machine virtuelle Ubuntu dans Proxmox.

J'ai appris à installer un système Linux, à configurer une adresse IP statique avec Netplan et à utiliser SSH depuis PowerShell.

Ma machine virtuelle possède maintenant l'adresse IP 10.7.236.178 attribuée par le professeur et elle est accessible à distance.
