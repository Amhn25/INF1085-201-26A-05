# Création d’une VM Ubuntu Server sur Proxmox VE

**Nom :** Yahia Benkara  
**Matricule :** 300157275  
**Programme :** Techniques des systèmes informatiques  
**Groupe :** 4

## Objectif

Créer et configurer une machine virtuelle Ubuntu Server sur le serveur Proxmox du groupe, puis permettre son administration à distance par SSH.

## 1. Création et configuration de la VM

Accès à l’interface Proxmox VE 9.2.2 : `https://10.7.236.200:8006`, sur le nœud `server56`. Création de la VM 101, nommée `yahiabenkara`, avec l’image ISO Ubuntu 24.04.5 Server déjà disponible dans le stockage local.

| Composant | Configuration finale |
|---|---|
| VM ID | 101 |
| RAM | 4 GiB |
| CPU | 2 cœurs, x86-64-v2 |
| BIOS | SeaBIOS |
| Disque | 32 GiB, local-lvm |
| Réseau | VirtIO, vmbr0 |

![Configuration de la VM et lecteur ISO](images/01-configuration-vm.png)

### Problème de compatibilité CPU

Le premier démarrage a échoué en raison de la fonctionnalité AES demandée par le modèle CPU initial. Dans le shell Proxmox, le modèle a été modifié :

```bash
qm set 101 --cpu x86-64-v2
qm start 101
```

La VM a ensuite démarré correctement.

## 2. Installation Ubuntu Server

Installation d’Ubuntu Server 24.04.5 LTS sur le disque virtuel de 32 GiB avec stockage guidé LVM. Création du compte `ubuntu` et du nom d’hôte `yahiabenkara`. OpenSSH Server a été installé. Après installation, le média ISO a été retiré et la VM redémarrée.

Le premier démarrage confirme le noyau `6.8.0-151-generic` et l’adresse DHCP `10.7.237.185` sur `ens18`.

![Premier démarrage Ubuntu](images/02-premier-demarrage.png)

## 3. Connexion SSH et configuration réseau

Depuis Windows PowerShell :

```powershell
ssh ubuntu@10.7.237.185
```

Vérification et sauvegarde de la configuration :

```bash
sudo cat /etc/netplan/50-cloud-init.yaml
ip route
sudo cp /etc/netplan/50-cloud-init.yaml /etc/netplan/50-cloud-init.yaml.bak
```

Configuration statique du fichier `/etc/netplan/50-cloud-init.yaml` :

```yaml
network:
  version: 2
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - 10.7.236.188/23
      routes:
        - to: default
          via: 10.7.237.1
      nameservers:
        addresses:
          - 10.7.237.3
          - 8.8.8.8
```

Validation de la syntaxe puis application depuis la console Proxmox :

```bash
sudo netplan generate
sudo netplan try
```

La configuration a été acceptée. La connexion SSH a ensuite été établie sur la nouvelle adresse.

## 4. Tests réseau et persistance

```bash
ip -br a
ip route
ping -c 4 10.7.237.1
ping -c 4 8.8.8.8
curl -I --max-time 10 https://ubuntu.com
```

La route par défaut est `10.7.237.1`. Les deux pings ont donné 100 % de perte ; en revanche, la requête HTTPS a reçu des en-têtes de réponse. L’accès HTTPS et la résolution du nom Ubuntu fonctionnent ; la cause de l’absence de réponse ICMP n’a pas été confirmée.

Après `sudo reboot`, reconnexion depuis Windows :

```powershell
ssh ubuntu@10.7.236.188
```

La commande `ip -br a` confirme que l’interface `ens18` est active et conserve `10.7.236.188/23`.

![Reconnexion SSH et adresse statique après redémarrage](images/05-verification-ip-statique.png)

## 5. Clé publique du professeur et service SSH

Création du dossier SSH et ajout de la clé publique fournie dans le README du professeur au fichier `~/.ssh/authorized_keys`.

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
ls -ld ~/.ssh ~/.ssh/authorized_keys
sudo systemctl status ssh --no-pager
```

Les permissions observées sont `drwx------` pour le dossier et `-rw-------` pour le fichier. Le service SSH est actif (`active (running)`), déclenché par `ssh.socket`, et écoute sur le port 22. La connexion par mot de passe a été vérifiée ; la connexion avec la clé privée du professeur n’a pas été testée.

![Permissions et service SSH](images/06-verification-service-ssh.png)

## Conclusion

La VM 101 est opérationnelle sur le serveur du groupe 4. Ubuntu Server, la configuration IP statique persistante, l’accès HTTPS et l’administration SSH ont été vérifiés. La clé publique du professeur est installée. Les tests ICMP restent sans réponse.

## Références

- [Consignes du professeur](../README.md)
- [README d’Ouassim Ahmed Benamira — référence de structure](../300150564/README.md)
