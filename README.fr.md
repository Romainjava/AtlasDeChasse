# Atlas de chasse

*English version: [README.md](README.md). En anglais, l'addon s'appelle Hunter's Atlas.*

Atlas de dressage des familiers de chasseur pour **World of Warcraft : Forever 1.60.1** (`## Interface: 16001`).

Atlas de chasse reconnaît ton familier actif, indique les rangs qu'il peut apprendre maintenant ou plus tard, liste les bêtes qui les enseignent avec un repère sur la carte, et permet de comparer ton familier à n'importe quelle bête du jeu.

Disponible en **français**, **anglais** (*Hunter's Atlas*), **allemand** (*Jägeratlas*) et **espagnol** (*Atlas del cazador*), avec prise en charge automatique de la police du jeu sur les clients **coréen** et **chinois**.

![La fenêtre en thème Crépuscule : les rangs du familier à gauche, les bêtes qui enseignent le rang choisi, et l'emplacement de la bête sur la carte de la zone](docs/window-twilight.jpg)

| Montrer sur la carte | Thème Parchemin |
| --- | --- |
| ![Le point de la bête sur la carte du monde](docs/world-map-pin.jpg) | ![La fenêtre en thème Parchemin, menu des thèmes ouvert](docs/window-parchment.jpg) |

## Fonctionnalités

### Quatre onglets

- **Techniques** : lit la famille, le niveau et les sorts connus par identifiant (fonctionne quelle que soit la langue du client). Classe les rangs en **Peut apprendre maintenant**, **Plus tard** et **Dresseur de familiers**, avec bande de rangs cliquable, filtres (*Apprivoisable à ton niveau*, *Ma faction*, *Ma zone*, *Donjons*), portraits 3D des bêtes, vitesse d'attaque, stats de famille et régime alimentaire. Sans familier sorti, tu peux parcourir n'importe quelle famille.
- **Ici** : tout ce que ta zone actuelle peut apprendre à ton familier (à apprivoiser maintenant, plus tard, déjà appris), avec accès direct en un clic.
- **Familiers cachés** : bêtes exclusives à Forever demandant une étape cachée, avec emplacements et objets requis.
- **Mon familier** : duel entre ton familier et n'importe quelle bête (recherche par nom ou zone, même au-delà de ton niveau ; filtres *Plus rapides*, *Même famille*, *À mon niveau*). Compare vitesse d'attaque, DPS estimé, vie et armure côte à côte.

### Carte, infobulles et alertes

- **Carte et repères** : ouvre la carte du monde sur la bête avec un point retirable au clic droit, ou pose un repère via **Flèche + repère** (TomTom si installé, sinon repère natif du jeu).
- **Infobulles et alertes** : ajoute le verdict de chaque rang dans l'infobulle des bêtes. Cibler ou survoler une bête qui enseigne un rang apprenable maintenant affiche un bandeau discret cliquable hors combat (`/atlas alerts` pour l'activer ou le couper).
- **Apprentissage en jeu** : retient les rangs déjà appris par personnage (renvoie vers *Dressage des bêtes*), mémorise les noms localisés et positions des bêtes croisées, note les rangs d'un nouvel apprivoisement, et enregistre la dernière fois qu'un rare a été vu vivant ou mort.

### Thèmes et polices

- **4 thèmes** : Crépuscule (par défaut), Nuit, Graphite, Parchemin.
- **Sélecteur de police et LibSharedMedia-3.0** : change de police à chaud (sans `/reload`) depuis le menu engrenage ou `/atlas font`. Utilise [Inter](https://github.com/rsms/inter) (SIL OFL 1.1) sur les clients latins/cyrilliques, bascule automatiquement sur la police native du jeu en coréen (`koKR`) et chinois (`zhCN`/`zhTW`), et détecte les polices `LibSharedMedia-3.0` installées.
- Bouton de minicarte déplaçable et entrée dans le compartiment d'addons. Inactif sur les personnages qui ne sont pas chasseurs.

## Installation

- **CurseForge** : cherche **Hunter's Atlas** dans l'application CurseForge.
- **Manuelle (GitHub)** : télécharge le ZIP (**Code → Download ZIP**), renomme `AtlasDeChasse-main` en `AtlasDeChasse`, copie-le dans `World of Warcraft\_forever_\Interface\AddOns\`, puis relance complètement le jeu.

## Commandes

| Commande | Effet |
| --- | --- |
| `/atlas` (ou `/adc`) | Ouvre ou ferme la fenêtre |
| `/atlas theme <nom>` | Change de thème (`crepuscule`, `nuit`, `graphite`, `parchemin`) |
| `/atlas font <nom>` (ou `police`) | Change de police (`auto`, `inter`, `game`, polices natives ou SharedMedia) |
| `/atlas minimap` | Affiche ou masque le bouton de minicarte |
| `/atlas alerts` | Active ou coupe les alertes de bêtes |
| `/atlas help` | Affiche la liste des commandes |

Bouton de minicarte : **clic gauche** pour ouvrir la fenêtre, **clic droit** pour le menu thèmes et police.

## Données et crédits

Addon autonome — aucune dépendance requise (s'intègre automatiquement à **TomTom** et **LibSharedMedia-3.0** s'ils sont installés).

`Data/Data.lua` est généré automatiquement (ne pas modifier à la main) et couvre **33 compétences**, **156 rangs** (avec ID de sort), **494 bêtes enseignantes**, **625 points sur la carte**, **19 familles** et **49 zones**, compilés depuis :

- **[Petopia Forever](https://www.wow-petopia.com/forever/abilities.php)** — rangs enseignés, niveaux du familier, points de dressage et vitesses d'attaque
- **HunterPetJournal 1.5.0** — IDs de sorts, familles, icônes et coordonnées
- **[Wowhead Forever](https://www.wowhead.com/forever)** — points d'apparition complémentaires, rangs et [catalogue hunter-pets](https://www.wowhead.com/forever/hunter-pets)
- **[Beastmaster Forever](https://beastmaster.io/forever/)** — bêtes Forever, coordonnées, portraits et vitesses d'attaque
- **[warcraft.wiki.gg](https://warcraft.wiki.gg/wiki/Zones_by_level_(original))** — factions des zones
- **Polestar** — noms localisés des bêtes (`frFR`, `deDE`, `esES`, `esMX`)
- **Observations en jeu** — compléments issus de l'exploration et des apprivoisements (chaque bête affiche sa source)

Les noms et textes du jeu appartiennent à Blizzard Entertainment. Police embarquée : [Inter](https://github.com/rsms/inter) (`Media/Fonts/Inter-OFL.txt`).

## Limites connues

- Quelques bêtes extérieures propres à Forever n'ont pas encore de coordonnées publiées ; les cibler en jeu les complète automatiquement (position relevée sur le joueur, à moins de ~28 m).
- La loyauté et les points de dressage du familier ne sont pas exposés par ce client et ne sont donc pas affichés.
