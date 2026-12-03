# 🐧 Installation de Proxmox VE sur un HP ProLiant DL360 G6

**Cours** · INF1085-201 — Administration Linux  
**Matricule** · 300157330

Notre groupe a installé Proxmox VE sur un serveur **HP ProLiant DL360 G6**. Ce compte rendu présente les étapes photographiées pendant le laboratoire.

## 1. Vérification du BIOS

L’utilitaire du BIOS affiche deux processeurs Intel à **2,53 GHz** et **16 384 Mo** de mémoire configurée.

![Informations matérielles dans le BIOS](images/01-bios.jpg)

## 2. Démarrage du serveur

L’écran HP ProLiant apparaît pendant le démarrage du serveur.

![Écran de démarrage HP ProLiant](images/02-demarrage-hp.jpg)

## 3. Installation de Proxmox VE

Le groupe a utilisé le menu de l’installateur **Proxmox VE 9.2 (ISO release 1)**.

![Menu de l’installateur Proxmox VE 9.2](images/03-installateur-proxmox.jpg)

## 4. Premier démarrage de Proxmox

Après l’installation, le serveur a atteint la console Proxmox. Le message d’accueil indique que l’interface d’administration utilise HTTPS sur le port **8006**.

![Console Proxmox après le démarrage](images/04-console-proxmox.jpg)

## 5. Connexion administrateur

Le groupe a ouvert une session locale d’administration. La console affiche le noyau **`7.0.2-6-pve`** et l’architecture **`x86_64`**.

![Session administrateur ouverte dans la console](images/05-session-administrateur.jpg)

## 6. Vérification du réseau

La route par défaut passe par le pont réseau **`vmbr0`**. Les réponses au **`ping`** confirment que le serveur a pu joindre la passerelle du labo.

![Réponses au ping de la passerelle du labo](images/06-test-passerelle.jpg)

## Conclusion

Le serveur a démarré sous Proxmox, une session locale a été ouverte et la passerelle du labo a répondu au test réseau. La version du paquet installé et les paramètres du noyau restent à confirmer avec `pveversion` et `cat /proc/cmdline`.

## 💬 Questions de réflexion

### 1. À quoi sert `nomodeset` ?

`nomodeset` désactive le réglage du mode d’affichage par le noyau. Linux conserve l’affichage initial du micrologiciel, ce qui peut aider à diagnostiquer un écran noir pendant le démarrage.

### 2. Pourquoi un ancien BIOS peut-il nécessiter `acpi=off` ?

Un ancien BIOS peut fournir des tables ACPI que le noyau interprète mal. Désactiver ACPI peut permettre de démarrer pour diagnostiquer le problème. Ce réglage peut aussi limiter la gestion de l’énergie ou la détection du matériel. Il faut donc vérifier ses effets sur le serveur.

### 3. Quelle est la différence entre ACPI et APIC ?

**ACPI** est une interface entre le micrologiciel et le système d’exploitation pour décrire le matériel et gérer l’énergie. **APIC** est un mécanisme qui distribue les interruptions matérielles aux processeurs.

### 4. Pourquoi `nolapic` peut-il réduire le nombre de processeurs visibles ?

Sur les systèmes où ce paramètre s’applique, `nolapic` désactive le contrôleur d’interruptions local. Comme ce contrôleur sert aussi à coordonner le démarrage des autres processeurs, sa désactivation peut limiter le nombre de processeurs utilisables par Linux.

### 5. Comment vérifier les paramètres utilisés au démarrage ?

La commande suivante affiche la ligne de commande que le noyau a reçue au démarrage :

```bash
cat /proc/cmdline
```

[Documentation des paramètres du noyau Linux](https://docs.kernel.org/admin-guide/kernel-parameters.html)