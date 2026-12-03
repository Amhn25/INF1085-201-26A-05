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

## Vérification du déplacement

Le [contrôle du 3 décembre](../.scripts/Check.md) situe la VM 101 sur `nvme-storage` sur l’hôte `10.7.236.198`. Le [tableau du groupe 2](../.scripts/Participation-group2.md) signale que l’espace sur `local-lvm` reste à libérer.

Pour identifier le volume encore présent, comparer les disques rattachés à la VM avec les volumes des deux stockages sur l’hôte Proxmox.

```bash
qm config 101
pvesm list nvme-storage --vmid 101
pvesm list local-lvm --vmid 101
```
