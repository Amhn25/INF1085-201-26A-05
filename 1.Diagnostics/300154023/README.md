# 🔌 Diagnostic matériel d'un serveur HP ProLiant DL360 G6

**300154023 · INF1085-201 Administration Linux · TSIQ**

---

## 📋 Résumé du diagnostic

| Élément | Résultat observé | Section |
|---|---|:---:|
| Serveur | **HP ProLiant DL360 G6** (1U), Product ID 519566-005 | 4 |
| BIOS | HP BIOS **P64** (10/01/2009) + ROM de secours | 4 |
| Processeurs | **2 ×** Intel 2,53 GHz, 8 Mo de cache L3 | 4 |
| Mémoire | Test BIOS : **4 × 16 Go = 64 Go** sur le CPU 1 → configuration finale : **16 Go** | 2, 4 |
| Contrôleur RAID | **HP Smart Array P410i** (cache 512 Mo, firmware v2.74) | 3 |
| Disques | SAS **DG146ABAB4** (146 Go) | 3 |
| Carte réseau | Broadcom NetXtreme II (Boot Agent v5.0.5) | 3 |
| Gestion à distance | **iLO 2** Standard v1.81 | 3 |
| Alimentations | 2 × **460 W** hot-plug | 1 |
| Système installé | **Proxmox VE 9.2**, hôte `server46` | 5 |
| Réseau | `10.7.237.24/23`, passerelle `10.7.237.1` ✅ | 6 |

| Anomalie | Cause | Correction |
|---|---|---|
| ⚠️ **1785** – Drive Array Not Configured | Aucun volume logique (disques déplacés) | Création d'un volume logique avec ORCA (F8) |
| ⚠️ **1770** – Firmware Update Recommended | Firmware des disques DG146ABAB4 trop ancien | Mise à jour avec le *ROM Flash Component* HP |
| ⚠️ IP `192.168.100.2` | Adresse hors du réseau du labo | Adresse `10.7.237.24/23` |

---

## 1️⃣ Repérer les composants et brancher le serveur

<img src="images/01-arriere-serveur.jpeg" alt="Arrière du DL360 G6 ouvert : 2 alimentations 460 W, VGA, iLO 2" width="560">

Vue arrière, capot retiré :

| Repère | Composant |
|---|---|
| 2 blocs **460 W** | Alimentations redondantes *hot-plug*. Le voyant **vert** du bloc branché indique qu'il fournit du courant. Un seul bloc suffit pour démarrer. |
| Port **VGA** (bleu) | Sortie vidéo vers le moniteur |
| Port série (`IOIOI`), ports PS/2 (clavier/souris) | Connectique héritée |
| Port **iLO 2** | Gestion à distance (console, alimentation, journaux), indépendante du système |
| Bouton/voyant **UID** | Identifie le serveur dans la baie |
| Carte mère (haut de la photo) | Carte riser PCIe, emplacements DIMM et sockets processeur |

<img src="images/02-branchement-vga.jpeg" alt="Câble VGA branché à l'arrière du moniteur" width="400">

Le serveur n'a qu'une sortie **VGA**. Le câble est branché sur l'entrée VGA du moniteur, qu'il faut ensuite sélectionner comme source.

### Composants à vérifier sur un DL360 G6

| Composant | Point de vigilance |
|---|---|
| 2 sockets **LGA1366** | Les **broches sont sur la carte mère** et se plient facilement |
| **18 slots DIMM** (9 par processeur) | Les slots d'un processeur ne fonctionnent **que si ce processeur est installé** |
| Contrôleur **Smart Array P410i** | Aucun disque n'est visible tant qu'aucun volume logique n'est créé |

---

## 2️⃣ Vérifier la mémoire (test BIOS)

<img src="images/03-test-memoire-bios.jpeg" alt="BIOS Memory Diagnostic : 4 barrettes de 16384 MB sur PROC 1" width="560">

Après l'ajout des barrettes, le BIOS détecte un changement et lance automatiquement son test :

```text
BIOS Memory Diagnostic          Testing Memory using 4 Processor(s)...
MEMORY CONFIGURATION CHANGE - MEMORY TEST INVOKED
Socket            Module Information
PROC 1 DIMM 1     Not Installed
PROC 1 DIMM 2     16384 MB
PROC 1 DIMM 3     16384 MB
PROC 1 DIMM 6     16384 MB
PROC 1 DIMM 9     16384 MB
PROC 2 DIMM 1-9   Not Installed
...  MB OK / 65536MB Available / 65536MB Configured
```

### Analyse

- **4 barrettes de 16 Go** sont détectées sur le **processeur 1**, soit **65536 Mo = 64 Go**.
- `Available` = `Configured` = 65536 Mo : **aucune barrette n'est rejetée**.
- Le compteur `... MB OK` augmente pendant que le BIOS vérifie chaque bloc. Une barrette défectueuse arrêterait le test avec une erreur.
- Tous les slots du **processeur 2** sont vides : la mémoire branchée sur un processeur absent ou défectueux ne serait pas utilisable.

> 💡 Le Xeon 5500 a **3 canaux mémoire** par processeur, soit 3 slots par canal. Pour de meilleures performances, on répartit les barrettes sur les 3 canaux, en suivant l'ordre de remplissage imprimé sur le capot du serveur.

---

## 3️⃣ Vérifier les contrôleurs au POST et configurer le RAID

<img src="images/04-post-controleurs.jpeg" alt="POST : Broadcom, iLO 2, Smart Array P410i, erreurs 1785 et 1770" width="560">

Pendant le POST, chaque contrôleur s'annonce :

| Ligne affichée | Signification |
|---|---|
| `Broadcom NetXtreme II Ethernet Boot Agent v5.0.5` | Carte réseau intégrée détectée (démarrage PXE possible, **Ctrl-S** pour la configurer) |
| `Integrated Lights-Out 2 Standard – iLO 2 v1.81 Jan 15 2010` | Processeur de gestion **iLO 2** actif, avec sa propre adresse IP |
| `Slot 0 HP Smart Array P410i Controller (512MB, v2.74) 0 Logical Drives` | Contrôleur RAID détecté : cache de **512 Mo**, firmware **2.74**, **aucun volume logique** |

### ⚠️ Erreur 1785 – Slot 0 Drive Array Not Configured

```text
1785-Slot 0 Drive Array Not Configured
     Drive positions appear to have been changed.
     Run Array Diagnostics Utility (ADU) if previous positions are unknown.
     Then turn system power OFF and move drives to their original positions.
```

**Diagnostic :** les disques ont été retirés et remis pendant le démontage. Le contrôleur ne retrouve plus l'ancienne configuration RAID et ne présente **aucun disque** au système. Sans volume logique, l'installateur de Proxmox ne trouverait aucun disque.

**Solutions :**
- si les données comptent : remettre les disques dans leurs baies d'origine (l'ADU aide à les retrouver) ;
- pour un serveur de labo vierge, comme ici : **créer un nouveau volume logique**.

### ⚠️ Erreur 1770 – Disk Drive Firmware Update Recommended

```text
1770-Slot 0 Drive Array - Disk Drive Firmware Update Recommended -
     Model DG146ABAB4   (minimum version = HPDA)
```

Les disques SAS **DG146ABAB4** (146 Go) ont un firmware plus ancien que la version **HPDA** recommandée. Ce n'est **pas bloquant**, mais il faut le mettre à jour avec le *ROM Flash Component* téléchargé sur le site de support HP.

### Configuration du RAID avec ORCA

<img src="images/05-orca-p410i.jpeg" alt="ORCA v8.30.02.00 : Create Logical Drive" width="400">

On appuie sur **F8** pendant le POST pour ouvrir l'**Option ROM Configuration for Arrays (ORCA) v8.30.02.00** du P410i (slot 0) :

1. **Create Logical Drive** ;
2. sélectionner les disques physiques ;
3. choisir le niveau RAID (RAID 0, 1+0 ou 5 selon le nombre de disques) ;
4. valider avec **Enter** puis **F8** pour enregistrer.

Au démarrage suivant, le contrôleur présente un volume logique : l'erreur 1785 disparaît, et le volume apparaîtra sous Linux comme `/dev/sda`.

---

## 4️⃣ Vérifier la détection des deux processeurs (RBSU)

<img src="images/06-rbsu-2-processeurs.jpeg" alt="RBSU : DL360 G6, BIOS P64, 16384MB, Proc 1 et Proc 2" width="480">

**F9** au POST ouvre le **ROM-Based Setup Utility (RBSU) v3.00**, qui résume le matériel :

```text
HP ProLiant DL360 G6
Product ID: 519566-005
HP BIOS P64 10/01/2009
Backup Version 10/01/2009
Bootblock 06/20/2009
Power Management Controller - 2.9

 16384MB Memory Configured

Proc 1:Intel 2.53GHz,8MB L3 Cache
Proc 2:Intel 2.53GHz,8MB L3 Cache
```

| Ligne | Ce qu'elle prouve |
|---|---|
| `Proc 1` **et** `Proc 2` | Les **deux sockets LGA1366 fonctionnent**. Une broche pliée dans le socket 2 empêcherait la détection du CPU2 ou bloquerait le POST (voir [section 7](#7️⃣-et-si-le-serveur-ne-démarrait-pas-)). |
| `2.53GHz, 8MB L3 Cache` × 2 | Les processeurs sont **identiques**, ce qui est obligatoire en bi-processeur. Ces valeurs correspondent au **Xeon E5540** (4 cœurs, 8 threads). |
| `16384MB Memory Configured` | La configuration mémoire finale (**16 Go**) est entièrement reconnue. |
| `Backup Version` | **ROM redondante** : si une mise à jour du BIOS échoue, le serveur redémarre sur la copie de secours. |

---

## 5️⃣ Installer Proxmox VE

<img src="images/07-proxmox-installateur.jpeg" alt="Installateur Proxmox VE 9.2" width="480">

Démarrage sur la clé USB (**F11** → *One Time Boot*), puis **Install Proxmox VE (Graphical)** dans le menu **Proxmox VE 9.2 (iso release 1)**. Étapes : licence, disque cible (le volume logique du P410i), pays et fuseau horaire, mot de passe `root` et courriel, réseau de gestion.

<img src="images/08-proxmox-console.jpeg" alt="Console Proxmox : https://192.168.100.2:8006/, server46 login" width="400">

```text
Welcome to the Proxmox Virtual Environment. Please use your web browser to
configure this server - connect to:
  https://192.168.100.2:8006/
server46 login: _
```

✅ Installation réussie : le serveur démarre sur le disque, et l'interface web écoute sur le port **8006**.

⚠️ **Problème :** `192.168.100.2` ne fait **pas partie du réseau du labo** (`10.7.236.0/23`). Le serveur est injoignable depuis les postes de la classe, et il ne peut pas joindre la passerelle.

---

## 6️⃣ Corriger et vérifier le réseau

Sous Proxmox, l'adresse du pont `vmbr0` se configure dans `/etc/network/interfaces` :

```text
auto vmbr0
iface vmbr0 inet static
        address 10.7.237.24/23
        gateway 10.7.237.1
        bridge-ports nic0
        bridge-stp off
        bridge-fd 0
```

On applique avec `ifreload -a`, et on met aussi `/etc/hosts` à jour pour le nom `server46`.

<img src="images/09-ping-passerelle.jpeg" alt="ip route et ping 10.7.237.1 réussi" width="480">

```text
default via 10.7.237.1 dev vmbr0
10.7.236.0/23 dev vmbr0 proto kernel scope link src 10.7.237.24
root@server46:~# ping 10.7.237.1
64 bytes from 10.7.237.1: icmp_seq=1 ttl=255 time=1.33 ms
...
64 bytes from 10.7.237.1: icmp_seq=20 ttl=255 time=0.180 ms
```

| Vérification | Résultat |
|---|---|
| Route par défaut | ✅ via `10.7.237.1` sur `vmbr0` |
| Réseau local | ✅ `10.7.236.0/23`, source `10.7.237.24` |
| `ping 10.7.237.1` | ✅ 20/20 réponses, **~0,17 ms**, aucune perte |

> 📐 **Masque /23** (`255.255.254.0`) : le réseau va de `10.7.236.0` à `10.7.237.255` (510 hôtes). Une adresse en `.236.x` et une autre en `.237.x` sont donc **dans le même réseau**.

---

## 7️⃣ Et si le serveur ne démarrait pas ?

Mon serveur a reconnu ses deux processeurs. Voici la démarche à suivre s'il restait **sans POST** après l'installation du CPU2.

### Étape 1 : Lire les symptômes

| Symptôme | Cause probable |
|---|---|
| Écran noir, ventilateurs à 100 % | Socket 2 ou CPU2 |
| Voyant rouge CPU (panneau *Systems Insight*) | CPU2 défectueux |
| Bips mémoire | DIMM dans le mauvais emplacement |
| Démarre puis s'éteint | Alimentation ou court-circuit du socket |

### Étape 2 : Test d'isolation (élimine ≈ 50 % des causes)

1. Retirer le CPU2.
2. Placer le **CPU2 seul dans le socket 1**.
3. Installer **une barrette DIMM dans le premier slot du CPU1**.
4. Démarrer.

```text
          CPU2 seul dans le socket 1
                     │
         ┌───────────┴───────────┐
    Le serveur POST         Pas de POST
         │                       │
   ✅ CPU2 est bon        ✅ CPU2 défectueux
         │                       │
 ➡️ Socket 2 ou son       ➡️ Remplacer le CPU2
    circuit mémoire
         │
 ➡️ Inspecter le socket 2 à la loupe
```

### Étape 3 : Selon l'état du socket 2

| Cas | Situation | Solution | Coût |
|---|---|---|---|
| 🥏 **1** | 1 ou 2 broches légèrement pliées | Les redresser avec une loupe, un bon éclairage et une aiguille fine ou une pince de précision | **0 $**, réaliste en labo |
| 🉑 **2** | Broches cassées, arrachées, écrasées ou plastique abîmé | Remplacer le socket LGA1366 (station BGA à air chaud ou infrarouge, équipement de *rework*, beaucoup d'expérience) | Dépasse souvent la valeur du serveur |
| 🥏 **3** | Socket irréparable | **Remplacer la carte système** : une carte DL360 G6 usagée coûte moins cher que la réparation du socket | Meilleure option pour un G6 |

---

## ✅ Conclusion

| Test | Résultat |
|---|---|
| Alimentation | ✅ Bloc 460 W actif (voyant vert) |
| Mémoire | ✅ Test BIOS : 64 Go sans erreur. Configuration finale : 16 Go reconnus |
| Contrôleurs | ✅ Broadcom, iLO 2 et Smart Array P410i détectés |
| RAID | ⚠️ Erreur 1785 (aucun volume) → ✅ volume logique créé avec ORCA |
| Firmware des disques | ⚠️ Erreur 1770 : mise à jour recommandée, non bloquante |
| Processeurs | ✅ CPU1 et CPU2 détectés et identiques : les sockets LGA1366 sont intacts |
| Proxmox VE 9.2 | ✅ Installé (`server46`) |
| Réseau | ⚠️ `192.168.100.2` hors réseau → ✅ `10.7.237.24/23`, passerelle joignable |

Le HP ProLiant DL360 G6 est **fonctionnel** et prêt à héberger des machines virtuelles. Pour la suite, il reste à **mettre à jour le firmware des disques** (erreur 1770) et à **brancher la seconde alimentation** pour avoir la redondance électrique.

---

## 📚 Références

- [LGA 1366 — Wikipédia](https://fr.wikipedia.org/wiki/LGA_1366)
- HPE — *HP ProLiant DL360 G6 Server Maintenance and Service Guide* (codes POST 1770, 1785)
- HPE — *HP ROM-Based Setup Utility User Guide*
- HPE — *Configuring Arrays on HP Smart Array Controllers* (ORCA)
- [Proxmox VE — Network Configuration](https://pve.proxmox.com/wiki/Network_Configuration)
