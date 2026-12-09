
# Création et configuration d'une machine virtuelle Ubuntu

## Informations générales

- Étudiante : Hana Rekhila
- Matricule : 300155466
- Cours : INF1085-201-26A-05
- Environnement : Proxmox VE 9.2.2

## 1. Objectif du laboratoire

L'objectif de ce laboratoire est de configurer une machine virtuelle Ubuntu sur Proxmox, de lui attribuer une adresse IP statique et de vérifier son accessibilité à distance avec SSH.

## 2. Configuration de la machine virtuelle

| Élément | Configuration |
|---|---|
| Serveur Proxmox | server46 |
| ID de la VM | 108 |
| Nom de la VM | hana |
| Système | Ubuntu 24.04 LTS |
| Utilisateur | ubuntu |
| Interface réseau | ens18 |
| Adresse IP statique | 10.7.236.178 |
| Masque réseau | /23 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |

![Machine virtuelle Proxmox](images/vm-108.png)

## 3. Démarrage de la machine virtuelle

J'ai démarré ma machine virtuelle dans Proxmox et je me suis connectée avec l'utilisateur ubuntu.

![Connexion Ubuntu](images/connexion-console.png)

## 4. Vérification de la configuration réseau initiale

J'ai vérifié les interfaces réseau avec la commande suivante :

```bash
ip a
```

![Adresse IP initiale](images/ip-dhcp.png)

J'ai ensuite vérifié la table de routage.

```bash
ip route
```

![Table de routage initiale](images/route-dhcp.png)

L'adresse IP initiale 10.7.237.175 était attribuée automatiquement par DHCP. Elle devait être remplacée par l'adresse statique attribuée par le professeur.

## 5. Mise à jour du système

J'ai effectué la mise à jour des paquets Ubuntu.

```bash
sudo apt update
sudo apt upgrade -y
```

## 6. Connexion SSH depuis PowerShell

Pour faciliter l'exécution des commandes, je me suis connectée temporairement avec l'adresse IP initiale.

```powershell
ssh ubuntu@10.7.237.175
```

![Connexion SSH](images/connexion-ssh.png)

## 7. Configuration de l'adresse IP statique

J'ai identifié le fichier de configuration réseau.

```bash
ls /etc/netplan/
sudo cat /etc/netplan/*.yaml
```

![Configuration DHCP](images/netplan-dhcp.png)

J'ai modifié le fichier Netplan.

```bash
sudo nano /etc/netplan/50-cloud-init.yaml
```

Voici la nouvelle configuration :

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

![Configuration IP statique](images/configuration-statique.png)

## 8. Désactivation de la configuration réseau Cloud-Init

Pour éviter que Cloud-Init modifie ma configuration réseau, j'ai exécuté la commande suivante :

```bash
echo 'network: {config: disabled}' | sudo tee /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
```

J'ai ensuite validé la configuration.

```bash
sudo netplan generate
```

![Validation de Netplan](images/validation-netplan.png)

## 9. Application de la configuration réseau

```bash
sudo netplan apply
```

La connexion SSH a été interrompue à cause du changement d'adresse IP.

![Application de Netplan](images/application-netplan.png)

## 10. Connexion SSH avec la nouvelle adresse IP

Depuis PowerShell, je me suis reconnectée avec la nouvelle adresse IP.

```powershell
ssh ubuntu@10.7.236.178
```

La connexion SSH a réussi.

![Connexion avec la nouvelle adresse IP](images/connexion-nouvelle-ip.png)

## 11. Vérification finale de l'adresse IP

```bash
ip a
```

Résultat :

- Interface : ens18
- Adresse IP : 10.7.236.178/23
- État : UP
- Adresse IP statique

![Vérification de l'adresse IP](images/configuration-ip-statique.png)

## 12. Vérification de la passerelle

```bash
ip route
```

Résultat :

```text
default via 10.7.237.1 dev ens18 proto static
10.7.236.0/23 dev ens18 proto kernel scope link src 10.7.236.178
```

![Vérification de la passerelle](images/verification-route.png)

## 13. Test de connectivité

J'ai utilisé la commande suivante pour tester la connexion Internet.

```bash
ping -c 4 8.8.8.8
```

## 14. Résultats obtenus

- Machine virtuelle Ubuntu opérationnelle.
- Système mis à jour.
- DHCP désactivé.
- Adresse IP statique correctement configurée.
- Passerelle configurée.
- DNS configuré.
- Connexion SSH fonctionnelle depuis PowerShell.

## Conclusion

Ce laboratoire m'a permis de comprendre la configuration réseau d'une machine virtuelle Ubuntu sur Proxmox. J'ai appris à utiliser Netplan pour configurer une adresse IP statique et à me connecter à distance avec SSH depuis PowerShell.

Ma machine virtuelle est accessible avec l'adresse IP 10.7.236.178 attribuée par le professeur.
