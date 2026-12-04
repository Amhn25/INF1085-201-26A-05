# Création d'une VM sur Proxmox : 300156615

**Cours :** INF1085, Administration Linux
**Serveur :** server46 (10.7.236.199), Proxmox VE 9.2.2
**VM finale :** Kali Linux, VMID 300156615, adresse 10.7.236.184

## 1. Accès au serveur

Le serveur Proxmox n'est pas joignable depuis le Wi-Fi général du collège. Avec l'adresse 10.7.140.81, le ping vers 10.7.236.199 expirait et `Test-NetConnection` sur le port 22 répondait `TcpTestSucceeded : False`. Après connexion au Wi-Fi du laboratoire, mon PC a reçu une adresse en 10.7.236.x et le port 22 a répondu.

| Situation | Adresse du PC | Accès au serveur |
|---|---|---|
| Wi-Fi général | 10.7.140.81 | Non (délai dépassé) |
| Wi-Fi du laboratoire | 10.7.236.x | Oui |

## 2. Inventaire du serveur

J'ai utilisé le terminal intégré de l'interface web (`https://10.7.236.199:8006`) pour inspecter le serveur.

![Terminal Proxmox](images/01-shell-proxmox.jpeg)

![qm list et ISO disponibles](images/03-qm-list-iso.png)

![Vue Datacenter](images/04-datacenter-vms.png)

- `qm list` : le serveur héberge des VM d'autres étudiants.
- `pvesm status` : deux stockages, `local` et `local-lvm`.
- `pvesm list local --content iso` : ISO Kali Linux 2026.2 et Ubuntu Server 24.04.3.

## 3. Première tentative : template cloud-init (VM 9000)

J'ai téléchargé l'image cloud Ubuntu 22.04 et créé la VM 9000 (`ubuntu-jammy-template`).

![VM 9000](images/02-template-9000.jpeg)

![Import bloqué](images/05-import-bloque.png)

## 4. Deuxième tentative : VM Ubuntu 184 (supprimée)

J'ai ensuite créé une VM Ubuntu Server 24.04 (VMID 184) à partir de l'ISO, avec une adresse fixe 10.7.236.184 (netplan), le service SSH activé et la clé du professeur installée. Comme le professeur n'arrivait pas à s'y connecter, j'ai supprimé cette VM et j'en ai créé une nouvelle avec Kali Linux.

## 5. VM finale : Kali Linux

J'ai créé la VM 300156615 dans l'interface web (Create VM) à partir de l'ISO Kali, avec le type de processeur `kvm64` pour éviter l'erreur de compatibilité du vieux processeur. Après l'installation, j'ai retiré l'ISO et réglé le démarrage sur le disque (`scsi0`).

![Disque et partitions](images/06-kali-disque.png)

Le système est installé sur `/dev/sda1` (disque `sda` d'environ 45 Go).

### Adresse IP fixe 10.7.236.184

L'adresse reçue au départ venait du DHCP (10.7.236.41 sur `eth0`).

![Réseau DHCP et connexion NetworkManager](images/07-kali-reseau-dhcp.png)

Sur Kali, la connexion s'appelle `Wired connection 1`. Commandes utilisées :

`sudo nmcli connection modify "Wired connection 1" ipv4.method manual ipv4.addresses 10.7.236.184/23 ipv4.gateway 10.7.237.1 ipv4.dns 8.8.8.8`

`sudo nmcli connection up "Wired connection 1"`

![Erreur nmcli](images/08-nmcli-erreur.png)

![Commande nmcli correcte](images/09-nmcli-modify.png)

![Connexion activée](images/10-nmcli-ok.png)

![Tests réseau](images/11-kali-pings.png)

Résultat : `eth0` en 10.7.236.184/23. Le ping vers la passerelle 10.7.237.1 répond sans perte et celui vers 8.8.8.8 répond, donc Internet fonctionne.

### Serveur SSH et clé du professeur

J'ai installé et activé le serveur SSH (`sudo apt install openssh-server`, `sudo systemctl enable --now ssh`). Le service est actif et écoute sur le port 22.

Depuis mon PC, la connexion SSH a d'abord échoué avec l'avertissement `REMOTE HOST IDENTIFICATION HAS CHANGED`, parce que la VM Ubuntu supprimée avait la même adresse.

![Avertissement SSH](images/12-ssh-hostkey.png)

Solution : `ssh-keygen -R 10.7.236.184`, puis nouvelle connexion.

![Connexion SSH à Kali](images/13-ssh-kali.png)

J'ai ensuite déposé la clé publique du professeur dans `~/.ssh/authorized_keys` (permissions 700 sur `.ssh` et 600 sur le fichier) et vérifié son empreinte.

![Clé du professeur](images/14-cle-prof.png)

Connexion pour le professeur : `ssh walid@10.7.236.184`. Comme la VM a été remplacée, il doit d'abord exécuter `ssh-keygen -R 10.7.236.184`.

## 6. Problèmes rencontrés et solutions

| # | Problème | Cause | Solution |
|---|---|---|---|
| 1 | `ssh` et `ping` vers le serveur expiraient | PC sur le Wi-Fi général (10.7.140.x) | Connexion au Wi-Fi du laboratoire |
| 2 | Un deuxième import du disque s'est bloqué | Import lancé alors que le disque existait déjà | `kill` du processus, puis `qm unlock` |
| 3 | `pvesm free` est resté figé | Verrou LVM | Ctrl+C, disque en trop ignoré |
| 4 | Commandes collées refusées (`^[[200~`) | Mode de collage du terminal du navigateur | `bind 'set enable-bracketed-paste off'` |
| 5 | Le service SSH de la VM était inactif | SSH non démarré | `sudo systemctl enable --now ssh` |
| 6 | `Test-NetConnection` répondait `True` mais `ssh` expirait | Adresse physique non encore apprise par le PC | `ping` puis `arp -a` : l'adresse physique correspondait à ma VM |
| 7 | `nmcli` répondait « argument not understood » | Nom de connexion en minuscule, `mmanual`, mot `modify` oublié | Commande corrigée : `Wired connection 1`, `manual`, `modify` |
| 8 | `systemctl` et `grep` en erreur | Fautes de frappe (`systemcpl`, espace dans `grep : 22`) | Commandes retapées correctement |
| 9 | Avertissement `REMOTE HOST IDENTIFICATION HAS CHANGED` | Nouvelle VM à la même adresse que l'ancienne | `ssh-keygen -R 10.7.236.184` |
| 10 | Le serveur refusait SSH (`Connection refused`) | Service SSH du serveur indisponible, puis rétabli | Interface web en attendant |

## Conclusion

J'ai appris à joindre un serveur Proxmox depuis le bon réseau, à créer une VM dans l'interface web, à fixer une adresse IP avec NetworkManager (`nmcli`) et à configurer l'accès SSH par clé. Les blocages (import figé, collage dans le terminal, clé d'hôte modifiée, fautes de frappe) m'ont appris à vérifier chaque commande avant de la valider. La VM finale est un Kali Linux joignable en `10.7.236.184`.
