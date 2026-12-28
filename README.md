# Planetatium

Un planétarium interactif et éducatif, en français. Voyage dans l'Univers, zoome, et apprends le nom des planètes, des lunes, des étoiles et des constellations.

![Saturne vue depuis la surface d'Encelade](captures/encelade.jpg)

## Télécharger

| Version | Fichier | État |
|---|---|---|
| **Android** | [Planetatium_Android.apk 7.0 (221 Mo)](https://github.com/janintibo-art/planetatium/releases/download/v7.0/Planetatium_Android.apk) | Version 6.2 essayée sur un téléphone, 7.0 ajoute 167 destinations |
| **PC, ultra HD** | [planetatium_pc_v7.zip (873 Mo)](https://github.com/janintibo-art/planetatium/releases/download/v7.0/planetatium_pc_v7.zip) | Essayée sur PC |
| **PC VR** | [planetatium_pc_vr_v7_1.zip (183 Mo)](https://github.com/janintibo-art/planetatium/releases/download/v7.1/planetatium_pc_vr_v7_1.zip) | Version de test 7.1, pas encore essayée dans un casque avec Link |
| **Quest 3** | [Planetatium_Quest3.apk 7.1 (212 Mo)](https://github.com/janintibo-art/planetatium/releases/download/v7.1/Planetatium_Quest3.apk) | Essayée sur un Quest 3 |

Toutes les versions ont 509 destinations. Android et PC sont en 7.0, Quest et PC VR en 7.1 : menu plus net et plus grand, noms stables. Le mode GPS existe seulement sur Android.

Si quelque chose ne va pas, signale-le dans l'onglet [Issues](https://github.com/janintibo-art/planetatium/issues).

### Android

Il faut Android 7 ou plus récent et un processeur ARM 64 bits, comme sur presque tous les téléphones récents. Ouvre le lien sur ton téléphone, puis touche le fichier téléchargé. Android demande d'autoriser l'installation depuis ton navigateur : accepte, puis touche « Installer ». Si Android répond que le package n'est pas valide, retélécharge le fichier : la copie reçue est sans doute abîmée.

### PC et PC VR

Il faut Windows 64 bits et une carte graphique compatible Vulkan. Décompresse tout le fichier zip, puis lance `Planetatium.exe` ou `Planetatium_VR.exe`. Garde le fichier `.pck` à côté du programme. Windows peut afficher un avertissement, car le programme n'a pas de signature payante. Pour la VR, il faut un casque compatible OpenXR, déjà connecté au PC.

### Quest 3

Active le mode développeur du casque, puis installe l'APK avec un outil comme SideQuest. Le jeu apparaît ensuite dans les applications de sources inconnues.

## Ce qu'on peut y faire

- Visiter 509 destinations : planètes, lunes, étoiles, constellations, nébuleuses, galaxies, sondes
- Se poser sur 12 paysages d'autres mondes et regarder leur ciel
- Voir le ciel de ce soir depuis 18 lieux de la Terre
- Revivre 13 vraies éclipses, depuis le sol ou depuis l'espace
- Comparer la taille des planètes, des lunes et des étoiles
- Sur Android, pointer le téléphone vers le ciel avec le **mode GPS** pour voir les étoiles et les constellations situées en face, et cacher la Terre pour voir celles sous l'horizon
- Suivre des visites guidées, répondre au quiz et gagner des médailles

Sur Android, le mode GPS demande l'accès à la position du téléphone, pour calculer le ciel du lieu où tu es. Le calcul se fait sur le téléphone : l'application ne se connecte pas à Internet. Si tu refuses, elle montre le ciel de Paris, et tout le reste fonctionne.

![Mode GPS avec la Terre cachée : le ciel sous nos pieds](captures/gps.jpg)

| | |
|---|---|
| ![Coucher de Soleil bleu sur Mars](captures/mars.jpg) | ![Éclipse totale de Soleil](captures/eclipse.jpg) |
| ![Jupiter vue depuis Io](captures/io.jpg) | ![Les planètes à la même échelle](captures/tailles.jpg) |

## Bon à savoir

Les positions des planètes, de la Lune et des étoiles sont calculées à partir de données scientifiques. Celles des petites lunes sont approchées. Le relief des paysages au sol, les exoplanètes, les nébuleuses et les trous noirs sont des vues d'artiste.

**Ne regarde jamais le vrai Soleil sans lunettes spéciales pour éclipse.**

## Code source

Le projet est dans le dossier [code](code). Il s'ouvre avec [Godot 4.8](https://godotengine.org). Pour fabriquer la version Quest 3, ajoute le module [Godot OpenXR Vendors 5.2.1](https://github.com/GodotVR/godot_openxr_vendors/releases) dans `code/addons`. Pour les versions Android, il faut aussi installer le modèle de compilation Android de Godot et utiliser ta propre clé de signature.

## Sources

Cartes, étoiles et constellations viennent de Solar System Scope, de l'USGS, de la NASA, de la base HYG et de d3-celestial. Le nord magnétique vient du modèle WMM2025. Les orbites des petits astres viennent du JPL et une partie des données d'exoplanètes de la NASA Exoplanet Archive. Le détail et les licences sont dans [LICENCES.md](LICENCES.md).
