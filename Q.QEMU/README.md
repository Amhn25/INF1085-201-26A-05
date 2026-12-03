# INF1085 – Créer une machine virtuelle Linux avec Proxmox VE 9 (CLI)

## Objectif

Créer une machine virtuelle Linux :

- 2 vCPU
- 4 Go RAM
- 40 Go disque
- Stockage NVMe
- Installation à partir d'une image ISO

---

## Vérifier les stockages disponibles

```bash
pvesm status
```

Exemple :

```text
local
local-lvm
nvme-storage
```

---

## Vérifier les ISO disponibles

```bash
pvesm list local | grep iso
```

Exemple :

```text
ubuntu-24.04.3-live-server-amd64.iso
```

---

## Créer la machine virtuelle

```bash
qm create 🆔 \
    --name VM🆔 \
    --memory 4096 \
    --cores 2 \
    --cpu host \
    --net0 virtio,bridge=vmbr0
```

---

## Créer le disque virtuel de 20 Go sur le NVMe

```bash
qm set 🆔 --scsi0 nvme-storage:20
```

---

## Configurer le contrôleur de disque VirtIO

```bash
qm set 🆔 --scsihw virtio-scsi-pci
```

---

## Attacher l'image ISO

```bash
qm set 🆔 --ide2 local:iso/ubuntu-24.04.3-live-server-amd64.iso,media=cdrom
```

---

## Configurer l'ordre de démarrage

```bash
qm set 🆔 --boot order=ide2\;scsi0
```

---

## Vérifier la configuration

```bash
qm config 🆔
```

---

## Démarrer la VM

```bash
qm start 🆔
```

---

## Ouvrir la console

Dans l'interface Web :

```text
VM 🆔
└── Console
```

---

## Installer Linux

Suivre l'assistant d'installation :

- Langue : Français
- Installation sur le disque complet
- Créer un utilisateur
- Définir un mot de passe

---

## Arrêter la VM après l'installation

```bash
qm shutdown 🆔
```

---

## Retirer l'ISO

```bash
qm set 🆔 --delete ide2
```

---

## Modifier l'ordre de démarrage

```bash
qm set 🆔 --boot order=scsi0
```

---

## Redémarrer la VM

```bash
qm start 🆔
```

---

## Vérifier les VM

```bash
qm list
```

Exemple :

```text
VMID NAME      STATUS
🆔  VM🆔  running
```

---

## Accéder à la console de la VM

```bash
qm terminal 🆔
```

---

## Vérifier Linux

### Mémoire

```bash
free -h
```

Résultat attendu :

```text
4.0 GiB RAM
```

### CPU

```bash
lscpu
```

Résultat attendu :

```text
CPU(s): 2
```

### Disque

```bash
lsblk
```

Résultat attendu :

```text
40G disque virtuel
```

---

## Résultat attendu

✅ VM ID 🆔 créée

✅ 2 vCPU

✅ 4 Go RAM

✅ 40 Go disque

✅ Stockage sur le NVMe

✅ Linux installé à partir d'un fichier ISO

✅ Machine virtuelle opérationnelle

---

# 💿 Proxmox VE – `ide2` vs `scsi0`

Dans Proxmox, `ide2` et `scsi0` représentent deux périphériques virtuels différents attachés à une machine virtuelle.

---

## 💿 `ide2` – Lecteur CD/DVD virtuel

Dans notre laboratoire :

```bash
qm set 🆔 --ide2 local:iso/ubuntu-24.04-live-server-amd64.iso,media=cdrom
```

`ide2` contient l'image ISO utilisée pour installer Linux.

```text
ide2
  │
  └── 💿 ubuntu-24.04.iso
```

Il joue le rôle d'un **lecteur CD/DVD virtuel**.

---

## 💾 `scsi0` – Disque dur virtuel

Dans notre laboratoire :

```bash
qm set 🆔 --scsi0 nvme-storage:20
```

`scsi0` représente le disque virtuel sur lequel Linux sera installé.

```text
scsi0
  │
  └── 💾 Disque virtuel 40 Go
           │
           └── nvme-storage
```

---

## ⚙️ Contrôleur SCSI

Le contrôleur utilisé pour le disque est :

```bash
qm set 401 --scsihw virtio-scsi-pci
```

La VM utilise donc un contrôleur **VirtIO SCSI** pour accéder au disque `scsi0`.

---

# 🚀 Pendant l'installation

La VM possède deux périphériques principaux :

```text
VM 101
│
├── 💿 ide2
│      └── ubuntu.iso
│
└── 💾 scsi0
       └── 40 Go sur nvme-storage
```

L'ISO sert à **installer** Linux.

Le disque SCSI sert à **recevoir** l'installation Linux.

---

# 🔢 Ordre de démarrage

Pendant l'installation :

```bash
qm set 🆔 --boot order=ide2\;scsi0
```

Ordre :

```text
1️⃣ ide2  → ISO d'installation
2️⃣ scsi0 → Disque Linux
```

---

# ✅ Après l'installation

Retirer l'ISO :

```bash
qm set 🆔 --delete ide2
```

Puis démarrer directement sur le disque :

```bash
qm set 🆔 --boot order=scsi0
```

La VM démarre maintenant depuis :

```text
💾 scsi0
```

---

# 🧠 À retenir

| Périphérique | Fonction | Exemple |
|---|---|---|
| 💿 `ide2` | Lecteur CD/DVD virtuel | ISO Ubuntu |
| 💾 `scsi0` | Disque virtuel | Linux installé |
| ⚙️ `virtio-scsi-pci` | Contrôleur SCSI virtuel | Contrôle `scsi0` |

## Résumé

```text
        VM Proxmox
             │
      ┌──────┴──────┐
      │             │
   💿 ide2        💾 scsi0
      │             │
 Ubuntu ISO      Disque 40 Go
      │             │
      └── Installer Linux ──►
```

> 💡 **`ide2` contient l'installateur, tandis que `scsi0` contient le système Linux installé.**
