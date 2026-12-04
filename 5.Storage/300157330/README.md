# 💾 Déplacement du disque de ma VM vers le NVMe

- **Cours** · INF1085-201 — Administration Linux
- **Matricule** · 300157330
- **Groupe** · 4
- **Serveur** · `server56`
- **VM** · `102 (VM-300157330)`

## 1. Stockage avant le déplacement

Dans l’onglet **Hardware** de Proxmox, j’ai vérifié que le disque virtuel `scsi0` de **32 Gio** était sur `local-lvm`.

![Disque scsi0 sur local-lvm avant le déplacement](images/01-stockage-avant.png)

## 2. Déplacement vers le NVMe

J’ai sélectionné `scsi0`, puis **Disk Action → Move Storage**. J’ai choisi `nvme-storage` comme destination et laissé **Delete source** décoché pour conserver le disque d’origine. Le journal indique que les **32 Gio** ont été transférés et affiche **TASK OK**.

![Journal du déplacement terminé avec TASK OK](images/02-deplacement-termine.png)

## 3. Vérification après le déplacement

Dans **Hardware**, le disque actif `scsi0` apparaît maintenant sur `nvme-storage`. Le disque source est conservé sur `local-lvm` sous **Unused Disk 0**.

![Disque actif sur nvme-storage et disque source conservé](images/03-stockage-apres.png)

Après le déplacement, j’ai ouvert une session SSH depuis PowerShell avec mon compte `ubuntu`. La connexion a réussi, ce qui confirme que la VM est restée accessible.