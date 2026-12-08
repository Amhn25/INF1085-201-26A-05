# 🖥️ INF1085 — Administration Linux

**Tarek Akli** · 🆔 300155086 · [:octocat:](https://github.githubassets.com/images/icons/emoji/octocat.png) [@ynsakliii](https://github.com/ynsakliii)  
Collège Boréal — Toronto · Automne 2026

## 💾 Laboratoire — Configuration RAID sur serveur HP ProLiant

## 📑 Table des matières

- [🅰️ Objectif du laboratoire](#️-objectif-du-laboratoire)
- [🅱️ Matériel utilisé](#️-matériel-utilisé)
- [🆎 Qu'est-ce que le RAID ?](#-quest-ce-que-le-raid-)
- [🅾️ Étapes de configuration](#️-étapes-de-configuration)
- [✅ Résultat](#-résultat)
- [💡 Ce que j'ai appris](#-ce-que-jai-appris)

---

## 🅰️ Objectif du laboratoire

L’objectif de ce laboratoire est de préparer un serveur physique **HP ProLiant** avant l’installation de Linux, en configurant ses disques durs en **RAID** à l’aide du contrôleur matériel intégré.

---

## 🅱️ Matériel utilisé

| **Élément**             | **Valeur**                                 |
|-------------------------|--------------------------------------------|
| Serveur                 | HP ProLiant DL360 G7                       |
| Format                  | Serveur rack 1U                            |
| Contrôleur RAID         | HP Smart Array P410i, slot 0               |
| Type de stockage        | Direct-Attached Storage (DAS)              |
| Utilitaire              | Option ROM Configuration for Arrays (ORCA) |
| Version de l'utilitaire | 8.30.02.00                                 |

---

## 🆎 Qu'est-ce que le RAID ?

Le **RAID** (*Redundant Array of Independent Disks*) permet de regrouper plusieurs disques physiques pour créer un seul disque logique.  
Selon le niveau choisi, il peut améliorer la **performance**, la **sécurité des données**, ou les deux.

| **Niveau** | **Disques min.** | **Principe**             | **Avantage**                     | **Inconvénient**                   |
|------------|------------------|--------------------------|----------------------------------|------------------------------------|
| RAID 0     | 2                | Répartition (*striping*) | Très rapide                      | Aucune protection                  |
| RAID 1     | 2                | Miroir (*mirroring*)     | Copie complète des données       | 50 % de l’espace perdu             |
| RAID 5     | 3                | Répartition + parité     | Bon compromis vitesse/sécurité   | Supporte la panne d’un seul disque |
| RAID 10    | 4                | Miroir + répartition     | Rapide et sécuritaire            | 50 % de l’espace perdu             |

---

## 🅾️ Étapes de configuration

1. Brancher l’écran, le clavier et l’alimentation du serveur.
2. Démarrer le serveur.
3. Attendre l’apparition de l’écran du contrôleur **Smart Array**.
4. Appuyer sur `F8` pour accéder à l’utilitaire **ORCA**.
5. Choisir **Create Logical Drive**.
6. Sélectionner les disques physiques disponibles.
7. Choisir le niveau de RAID souhaité.
8. Appuyer sur `Enter`, puis sur `F8` pour sauvegarder la configuration.

---

## ✅ Résultat

Le message **« Configuration saved »** confirme que le disque logique a bien été créé.

<p align="center">
  <img src="images/raid-configuration-saved.jpg" alt="Configuration RAID sauvegardée sur HP ProLiant" width="800">
</p>

Le serveur est maintenant prêt pour l’installation du système d’exploitation Linux.

---

## 💡 Ce que j'ai appris

Grâce à ce laboratoire, j’ai appris :

- la différence entre un **disque physique** et un **disque logique** ;
- le rôle d’un **contrôleur RAID matériel** dans un serveur ;
- comment choisir un niveau de **RAID** selon les besoins ;
- comment utiliser **ORCA** pour créer un disque logique ;
- que la configuration du stockage se fait **avant** l’installation du système d’exploitation.

---

## 📁 Structure du dossier

```text
0.PlanDeCours/
└── 300155086/
    ├── README.md
    └── images/
        └── raid-configuration-saved.jpg