
# Stockage de la VM

Lyes Medjahed · 300153676 · Groupe 2

## Questions de réflexion

1. Un HDD utilise des plateaux mécaniques. Un SSD SATA utilise de la mémoire flash avec l’interface SATA. Un SSD NVMe utilise le protocole NVMe sur PCIe.
2. Une partition délimite une zone du disque pour un usage précis.
3. Le système de fichiers organise les fichiers et les répertoires sur un volume.
4. En LVM, un PV est un volume physique, un VG un groupe de volumes et un LV un volume logique créé dans ce groupe.
5. LVM-Thin alloue les blocs au fur et à mesure des écritures. Il faut surveiller l’espace libre du pool.
6. `pvesm status` affiche les stockages configurés et leur occupation.
7. La faible latence du NVMe réduit le temps d’attente quand plusieurs VM accèdent au disque.

## Déplacement de la VM vers le stockage NVMe

- Serveur Proxmox : `10.7.236.198`
- VM ID : `104`
- Nom : `ubuntu-300153676`
- Adresse IP : `10.7.236.174`

### Déplacement du disque

J’ai déplacé le disque de ma VM 104 de `local-lvm` vers `nvme-storage`.

![Déplacement réussi](images/deplacement-nvme.png)

### Configuration après le déplacement

Le disque principal scsi0 se trouve sur `nvme-storage`.

![Configuration après le déplacement](images/apres-deplacement.png)

### Vérification finale

```bash
qm config 104
pvesm list nvme-storage --vmid 104
pvesm list local-lvm --vmid 104
```

![Vérification finale](images/verification-stockage-final.png)

## Libération du stockage local-lvm

J’ai également supprimé le disque inutilisé de mon ancienne VM 101 sur local-lvm.

```bash
pvesm list local-lvm --vmid 101
pvesm list local-lvm --vmid 104
pvesm list nvme-storage --vmid 101
pvesm list nvme-storage --vmid 104
```

![Vérification du stockage des VM 101 et 104](images/verification-stockage-101-104.png)

## Résultat

- [x] VM 104 opérationnelle
- [x] Disque de la VM 101 sur nvme-storage
- [x] Disque de la VM 104 sur nvme-storage
- [x] Aucun disque de la VM 101 sur local-lvm
- [x] Aucun disque de la VM 104 sur local-lvm

Le stockage local-lvm a été libéré pour mes deux VM.
