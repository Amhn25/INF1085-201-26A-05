
# Diagnostic du HP ProLiant DL360 G6

Lyes Medjahed · 300153676 · Groupe 2

Le serveur du groupe porte l’étiquette S39. Le modèle étudié utilise deux processeurs Xeon E5540. Chaque processeur possède quatre cœurs physiques. Les disques SAS sont reliés au contrôleur RAID. En RAID 5, les données et la parité sont réparties entre les disques.

## Interprétation du démarrage

Le POST vérifie le matériel avant le chargement de Linux. Si un processeur manque, relever le message du BIOS et les voyants CPU et mémoire. Le test décrit dans le cours consiste à essayer CPU2 seul dans le socket 1 avec une barrette compatible. Un POST réussi oriente le diagnostic vers le second socket ou son circuit mémoire.

## Observations du matériel au laboratoire

### Démontage du serveur

Observation de la carte mère, des processeurs, des emplacements mémoire et des ventilateurs.

![Démontage du serveur](images/demontage-serveur.jpeg)

### Mémoire RAM et dissipateurs thermiques

Identification des barrettes de mémoire RAM et des dissipateurs thermiques des processeurs.

![RAM et dissipateurs](images/ram-dissipateurs.jpeg)

### Composants internes

Observation des composants internes et de leur disposition dans le serveur.

![Composants internes](images/composants-internes.jpeg)

### Diagnostic du BIOS

L’écran de démarrage HP ProLiant indique :

- Deux processeurs Intel Xeon E5540
- Fréquence de 2,53 GHz
- Huit cœurs physiques au total
- Hyperthreading activé dans le BIOS
- Protection mémoire ECC
- Avertissement concernant l’alimentation de la baie 2

![Diagnostic du BIOS](images/diagnostic-bios.jpeg)

## Conclusion

Les observations réalisées au laboratoire permettent de mieux comprendre les composants internes du serveur et le diagnostic matériel effectué pendant le démarrage.
