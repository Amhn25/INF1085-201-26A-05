# 300151732 - Création d'une machine virtuelle Ubuntu sur Proxmox

## Objectif

L'objectif de ce laboratoire est de créer une machine virtuelle Ubuntu Server sur le serveur Proxmox du groupe, de configurer l'accès SSH et d'ajouter la clé publique du professeur afin de permettre un accès distant sécurisé.

---

## 1. Connexion à l'interface Proxmox

Connexion à l'interface de gestion Proxmox.

![01-interface-proxmox](images/01-interface-proxmox.png)

---

## 2. Création de la machine virtuelle

Création d'une nouvelle machine virtuelle Ubuntu.

![02-creation-vm](images/02-creation-vm.png)

---

## 3. Validation de la configuration

Vérification des paramètres avant la création de la machine virtuelle.

- Ubuntu Server 24.04 LTS
- 2 vCPU
- 4096 Mo de RAM
- 32 Go d'espace disque

![03-resume-creation-vm](images/03-resume-creation-vm.png)

---

## 4. Machine virtuelle créée

La machine virtuelle apparaît dans l'inventaire Proxmox.

![04-vm-creee](images/04-vm-creee.png)

---

## 5. Installation d'Ubuntu Server

Démarrage de l'installation du système d'exploitation.

![05-installation-ubuntu](images/05-installation-ubuntu.png)

---

## 6. Configuration du compte utilisateur

Création du compte administrateur Ubuntu.

![06-creation-utilisateur](images/06-creation-utilisateur.png)

---

## 7. Configuration SSH

Installation et activation du serveur OpenSSH.

![07-configuration-ssh](images/07-configuration-ssh.png)

---

## 8. Fin de l'installation

Installation d'Ubuntu terminée avec succès.

![08-installation-terminee](images/08-installation-terminee.png)

---

## 9. Première connexion

Première ouverture de session sur Ubuntu Server.

![09-premiere-connexion](images/09-premiere-connexion.png)

---

## 10. Vérification de l'adresse IP

Validation de la connexion réseau de la machine virtuelle.

![10-adresse-ip](images/10-adresse-ip.png)

---

## 11. Connexion SSH à distance

Connexion à la machine virtuelle depuis Windows à l'aide du client SSH.

![11-connexion-vm](images/11-connexion-vm.png)

---

## 12. Vérification de Nano

Validation de l'installation de l'éditeur de texte Nano.

![12-installation-nano](images/12-installation-nano.png)

---

## 13. Configuration finale de l'adresse IP

Vérification de l'adresse IP finale attribuée à la machine virtuelle.

**Adresse IP : 10.7.236.172**

![13-ip-changed](images/13-ip-changed.png)

---

## 14. Ajout de la clé SSH du professeur

Ajout de la clé publique du professeur dans le fichier :

```bash
~/.ssh/authorized_keys
```

Cette configuration permet au professeur d'accéder à la machine virtuelle à l'aide de sa clé SSH sans utiliser de mot de passe.

![14-cle-prof](images/14-cle-prof.png)

---

# Informations de la machine virtuelle

| Élément | Valeur |
|----------|----------|
| Numéro étudiant | 300151732 |
| Nom de la VM | ubuntu-300151732 |
| Système d'exploitation | Ubuntu Server 24.04 LTS |
| Adresse IP finale | 10.7.236.172 |
| Accès SSH | Activé |
| Clé SSH du professeur | Configurée |

---

# Résultat

La machine virtuelle Ubuntu Server a été créée avec succès sur le serveur Proxmox du groupe. Le système a été installé, le réseau a été configuré, l'accès SSH a été activé et la clé publique du professeur a été ajoutée pour permettre un accès sécurisé à distance.

---

# Conclusion

Cette activité a permis de mettre en pratique :

- La création d'une machine virtuelle dans Proxmox
- L'installation d'Ubuntu Server
- La configuration d'un 