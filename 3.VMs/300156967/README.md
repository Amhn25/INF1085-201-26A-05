# 3.VMs — Installation et vérification d’une VM Ubuntu

## Objectif

Installer Ubuntu Server sur la machine virtuelle 108 « Malika » dans Proxmox, puis vérifier que le système démarre sur son disque et reconnaît les ressources qui lui sont attribuées.

## Configuration matérielle dans Proxmox

| Élément | Configuration vérifiée |
| --- | --- |
| Machine virtuelle | VM 108 « Malika » |
| Processeurs | 2 vCPU, répartis sur 1 socket virtuel et 2 cœurs |
| Mémoire | 2 Gio |
| Disque virtuel | 32 Gio, connecté comme `scsi0` |
| Stockage Proxmox | `nvme-storage` |
| Lecteur virtuel | `ide2`, utilisé pour l’ISO pendant l’installation |

![Configuration matérielle de la VM 108 dans Proxmox](images/vm108-materiel-proxmox.png)

Cette capture montre les ressources attribuées dans l’onglet **Hardware**. La ligne **Hard Disk (scsi0)** indique où Proxmox stocke le disque virtuel. La ligne **CD/DVD Drive (ide2)** affiche `none,media=cdrom`, ce qui confirme que l’ISO a été retirée après l’installation.

## Installation et premier démarrage

1. J’ai monté l’ISO d’Ubuntu Server 24.04.5 LTS dans le lecteur virtuel et démarré l’installateur depuis la console Proxmox.
2. J’ai conservé le réseau en DHCP et installé Ubuntu sur le disque virtuel de 32 Gio. L’installateur a créé des partitions et un volume logique LVM pour le système.
3. J’ai configuré le nom d’hôte `malika108` et le compte local `ubuntu`. J’ai activé OpenSSH pendant l’installation.
4. Après la fin de l’installation, j’ai retiré l’ISO et redémarré la VM. L’invite de connexion Ubuntu est apparue et j’ai ouvert une session locale. Ce test confirme que le système installé démarre depuis le disque virtuel.

## Vérifications dans Ubuntu

| Commande | Ce que j’ai vérifié |
| --- | --- |
| `hostname` et `hostnamectl` | Le nom d’hôte est `malika108` et le système installé est Ubuntu Server 24.04.5 LTS. |
| `nproc` | Ubuntu reconnaît les deux processeurs virtuels configurés dans Proxmox. |
| `free -h` | Ubuntu affiche environ 1,9 Gio de mémoire utilisable pour les 2 Gio attribués à la VM. |
| `lsblk` | Le disque virtuel apparaît sous le nom `sda` avec une capacité de 32 Gio. La capture montre aussi la partition `/boot` et le volume logique monté sur `/`. |
| `ip -br address` | L’interface réseau est active et a reçu une adresse IPv4 par DHCP. |

![Résultats des commandes hostname, nproc, free et lsblk dans Ubuntu](images/ubuntu-console.png)

La capture côté Ubuntu complète celle de Proxmox. Proxmox montre les ressources configurées, tandis que la console confirme ce que le système invité détecte et utilise. `scsi0` désigne le disque dans Proxmox et `sda` désigne le même disque dans Ubuntu.

## Résultat

La VM 108 démarre sous Ubuntu Server depuis le disque NVMe. La connexion locale, les deux vCPU, la mémoire, les partitions et le réseau DHCP ont été vérifiés.
