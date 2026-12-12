# Changelog

Newest first. *Version française sous chaque version.*

## 0.5.3 - 2026-12-12

### Added

- **Font selector & LibSharedMedia-3.0 support**: pick your font live (no `/reload`) from the gear menu (or minimap right-click) or with `/atlas font <name>`. Offers `Auto`, `Inter`, your client's native WoW fonts, and any fonts registered in `LibSharedMedia-3.0` (Details, Plater, WeakAuras, ElvUI, SharedMedia…) with a live preview in the menu.

### Fixed

- **Korean and Chinese clients (`koKR`, `zhCN`, `zhTW`)**: `Auto` now uses the client's native game font (`STANDARD_TEXT_FONT`, paired with `2002B` bold on Korean clients) instead of forcing `Inter`, so localized spell, zone, pet and beast names display properly out of the box (including in beast alert toasts). Latin and Cyrillic clients keep `Inter` by default.
- **Menu hover readability**: hovering an entry in the Themes, Font or Family menus now highlights it softly instead of covering the label.

### Français

- **Sélecteur de police et support LibSharedMedia-3.0** : change de police à chaud (sans `/reload`) depuis le menu engrenage (ou clic droit sur la minicarte) ou via `/atlas font <nom>`. Propose `Auto`, `Inter`, les polices natives de ton client WoW ainsi que toutes les polices enregistrées dans `LibSharedMedia-3.0` (Details, Plater, WeakAuras, ElvUI, SharedMedia…) avec aperçu direct dans le menu.
- **Correction, clients coréen et chinois (`koKR`, `zhCN`, `zhTW`)** : le mode `Auto` utilise désormais la police native du jeu (`STANDARD_TEXT_FONT`, avec `2002B` en gras sur client coréen) au lieu de forcer `Inter`, afin que les noms localisés des sorts, zones, familiers et bêtes s'affichent correctement dès le lancement (y compris dans les alertes). Les clients latins et cyrilliques conservent `Inter` par défaut.
- **Correction, lisibilité au survol des menus** : survoler une entrée dans les menus Thèmes, Police ou Familles applique désormais un voile léger au lieu de masquer le texte.

### Deutsch

- **Schriftart-Auswahl & LibSharedMedia-3.0-Unterstützung**: wähle deine Schriftart live (ohne `/reload`) über das Zahnradmenü (oder Rechtsklick auf die Minikarte) oder mit `/atlas font <Name>`. Bietet `Auto`, `Inter`, die nativen WoW-Schriftarten deines Clients sowie alle in `LibSharedMedia-3.0` registrierten Schriftarten (Details, Plater, WeakAuras, ElvUI, SharedMedia…) mit direkter Vorschau im Menü.
- **Behoben, koreanische und chinesische Clients (`koKR`, `zhCN`, `zhTW`)**: `Auto` nutzt nun die native Spielschriftart des Clients (`STANDARD_TEXT_FONT`, mit `2002B` fett auf koreanischen Clients) statt `Inter` zu erzwingen, sodass lokalisierte Zauber-, Zonen-, Begleiter- und Wildtiernamen direkt korrekt angezeigt werden (auch in den Wildtier-Alarmen). Lateinische und kyrillische Clients behalten standardmäßig `Inter`.
- **Behoben, Lesbarkeit beim Überfahren von Menüs**: das Überfahren eines Eintrags in den Menüs Designs, Schriftart oder Familien hebt ihn nun dezent hervor, ohne die Beschriftung zu verdecken.

### Español

- **Selector de fuente y soporte para LibSharedMedia-3.0**: cambia de fuente en directo (sin `/reload`) desde el menú de engranaje (o clic derecho en el minimapa) o con `/atlas font <nombre>`. Incluye `Auto`, `Inter`, las fuentes nativas de tu cliente de WoW y cualquier fuente registrada en `LibSharedMedia-3.0` (Details, Plater, WeakAuras, ElvUI, SharedMedia…) con vista previa directa en el menú.
- **Corregido, clientes coreano y chino (`koKR`, `zhCN`, `zhTW`)**: el modo `Auto` usa ahora la fuente nativa del juego (`STANDARD_TEXT_FONT`, combinada con `2002B` negrita en clientes coreanos) en lugar de forzar `Inter`, para que los nombres localizados de habilidades, zonas, mascotas y bestias se muestren correctamente desde el primer momento (también en las alertas). Los clientes latinos y cirílicos mantienen `Inter` por defecto.
- **Corregido, legibilidad al pasar el cursor en los menús**: pasar el ratón sobre una opción de los menús Temas, Fuente o Familias la resalta suavemente en lugar de tapar el texto.

## 0.5.2 - 2026-12-08

### Added

- **Beastmaster Forever data source**: [beastmaster.io/forever](https://beastmaster.io/forever/) now enriches the dataset alongside Petopia, HunterPetJournal and Wowhead, with its own `"Beastmaster"` source pill in the window.
- **More beasts, coordinates and portraits**: 13 new teacher beasts (+14 teacher links, including *Kackle*, *Carrodin*, *Searing Lava Spider* and *Enormous Crustacean*), 18 new map spots including the last two unplaced open-world teachers (*Zopilote* in Tanaris and *Methuselah Crab* in Swamp of Sorrows), 4 missing beast faces (*Kackle*, *Carrodin*, *Gharrik*, *Zopilote*) and 7 fallback attack speeds.

### Français

- **Source de données Beastmaster Forever** : [beastmaster.io/forever](https://beastmaster.io/forever/) enrichit désormais la base aux côtés de Petopia, HunterPetJournal et Wowhead, avec sa propre pastille de source « Beastmaster » dans la fenêtre.
- **Plus de bêtes, de coordonnées et de portraits** : 13 nouvelles bêtes enseignantes (+14 liens enseignants, dont *Kackle*, *Carrodin*, *Searing Lava Spider* et *Enormous Crustacean*), 18 nouveaux points sur la carte dont les deux dernières bêtes extérieures sans position (*Zopilote* à Tanaris et *Methuselah Crab* au Marais des Chagrins), 4 portraits manquants (*Kackle*, *Carrodin*, *Gharrik*, *Zopilote*) et 7 vitesses d'attaque complétées.

### Deutsch

- **Datenquelle Beastmaster Forever**: [beastmaster.io/forever](https://beastmaster.io/forever/) ergänzt nun die Datenbank neben Petopia, HunterPetJournal und Wowhead, mit eigenem Quellen-Hinweis „Beastmaster“ im Fenster.
- **Mehr Wildtiere, Koordinaten und Porträts**: 13 neue lehrende Wildtiere (+14 Lehrer-Einträge, darunter *Kackle*, *Carrodin*, *Searing Lava Spider* und *Enormous Crustacean*), 18 neue Kartenpunkte einschließlich der letzten beiden offenen Wildtiere ohne Position (*Zopilote* in Tanaris und *Methuselah Crab* in den Sümpfen des Elends), 4 fehlende Porträts (*Kackle*, *Carrodin*, *Gharrik*, *Zopilote*) und 7 ergänzte Angriffstempi.

### Español

- **Fuente de datos Beastmaster Forever**: [beastmaster.io/forever](https://beastmaster.io/forever/) enriquece ahora la base junto a Petopia, HunterPetJournal y Wowhead, con su propia etiqueta de fuente «Beastmaster» en la ventana.
- **Más bestias, coordenadas y retratos**: 13 nuevas bestias maestras (+14 enlaces de enseñanza, entre ellas *Kackle*, *Carrodin*, *Searing Lava Spider* y *Enormous Crustacean*), 18 nuevos puntos en el mapa incluidas las dos últimas bestias de mundo abierto sin posición (*Zopilote* en Tanaris y *Methuselah Crab* en Pantano de las Penas), 4 retratos faltantes (*Kackle*, *Carrodin*, *Gharrik*, *Zopilote*) y 7 velocidades de ataque completadas.

## 0.5.1 - 2026-12-04

### Added

- **When you last met a rare**: the atlas notes when you target or point at a rare beast alive or dead, and its stats card says so: "seen alive 3 h ago · seen dead 25 min ago". The gap between the two gives you an idea of its respawn.

### Changed

- **My pet, search past your level**: typing a name in the search box now also finds the beasts above your level, even with At my level on; their level shows in red. Hidden pets such as Ta'shkal can be found this way. Without search text the list stays as before.

### Fixed

- **My pet, map button**: the duel card's Arrow + pin button did nothing useful on this client; it is now Show on map, which opens the world map on the beast with the atlas's own point.

### Français

- **Dernière rencontre avec un rare** : l'atlas note quand tu cibles ou survoles un rare vivant ou mort, et sa fiche l'indique : « vu vivant il y a 3 h · mort il y a 25 min ». L'écart entre les deux donne une idée de son temps de réapparition.
- **Mon familier, recherche au-delà de ton niveau** : taper un nom dans la recherche trouve aussi les bêtes au-dessus de ton niveau, même avec À mon niveau actif ; leur niveau s'affiche en rouge. Les familiers cachés comme Ta'shkal se trouvent ainsi. Sans texte, la liste ne change pas.
- **Correction, bouton de carte de Mon familier** : le bouton Flèche + repère du duel ne servait à rien sur ce client ; il devient Montrer sur la carte, qui ouvre la carte du monde sur la bête avec le point de l'atlas.

### Deutsch

- **Letzte Begegnung mit einem seltenen Wildtier**: der Atlas merkt sich, wann du ein seltenes Wildtier lebend oder tot anvisierst oder mit der Maus berührst, und sein Steckbrief zeigt es: „lebend gesehen vor 3 Std. · tot gesehen vor 25 Min.“. Der Abstand zwischen beiden gibt eine Idee von seiner Wiederkehrzeit.
- **Mein Begleiter, Suche über deine Stufe hinaus**: ein eingetippter Name findet jetzt auch Wildtiere über deiner Stufe, selbst mit Auf meiner Stufe; ihre Stufe steht in Rot. So findest du versteckte Begleiter wie Ta'shkal. Ohne Suchtext bleibt die Liste wie bisher.
- **Behoben, Kartenknopf bei Mein Begleiter**: der Knopf für Pfeil und Markierung im Duell bewirkte auf diesem Client nichts Brauchbares; er heißt jetzt Auf der Karte zeigen und öffnet die Weltkarte beim Wildtier mit dem Punkt des Atlas.

### Español

- **Último encuentro con un raro**: el atlas anota cuándo seleccionas o señalas una bestia rara viva o muerta, y su ficha lo indica: «visto vivo hace 3 h · visto muerto hace 25 min». La diferencia entre ambos da una idea de su tiempo de reaparición.
- **Mi mascota, búsqueda por encima de tu nivel**: escribir un nombre en la búsqueda encuentra también las bestias por encima de tu nivel, incluso con A mi nivel activo; su nivel aparece en rojo. Así se encuentran las mascotas ocultas como Ta'shkal. Sin texto, la lista no cambia.
- **Corregido, botón de mapa de Mi mascota**: el botón de flecha y marca del duelo no servía en este cliente; ahora es Mostrar en el mapa, que abre el mapa del mundo en la bestia con el punto del atlas.

## 0.5.0 - 2026-12-03

### Added

- **Beast faces**: every beast in the list and in the stats card now shows its real face, drawn by the game from the beast's model. The 14 beasts whose model is unknown show their family icon instead.
- **My pet tab**: a fourth tab pits your current pet against any beast. Search by name or zone, narrow with the Faster, Same family and At my level filters (by default: the beasts of your pet's family that swing faster and that you can tame now), then pick one to see a duel: attack speed, estimated DPS, health and armor side by side with bars and the gap in percent, plus what the beast teaches, what it eats and an Arrow + pin button. A tamed beast takes its family's stats at your level, so only the attack speed changes within a family; across families the damage, health and armor follow the family modifiers.
- **Wider window**: the window is 80 px wider, so the stats card and the other pages get more room.

### Fixed

- **The window opens again**: 0.4.0 did not load its interface file in game (`function at line 582 has more than 60 upvalues`), so the Hunter's Atlas window could not open.
- **Full stats card**: the attack speed, trait, family stats and diet lines of the card did not show; they do now, and the damage, armor and health boxes no longer overlap their labels.

### Français

- **Le visage des bêtes** : chaque bête de la liste et de la fiche montre maintenant son vrai visage, dessiné par le jeu à partir de son modèle. Les 14 bêtes dont le modèle est inconnu affichent l'icône de leur famille.
- **Onglet Mon familier** : un quatrième onglet oppose ton familier actuel à n'importe quelle bête. Cherche par nom ou par zone, affine avec les filtres Plus rapides, Même famille et À mon niveau (par défaut : les bêtes de la famille de ton familier qui frappent plus vite et que tu peux apprivoiser maintenant), puis choisis-en une pour voir le duel : vitesse d'attaque, DPS estimé, vie et armure côte à côte, avec des barres et l'écart en pourcentage, plus ce que la bête enseigne, ce qu'elle mange et un bouton Flèche + repère. Une bête apprivoisée prend les stats de sa famille à ton niveau : dans une même famille, seule la vitesse change ; d'une famille à l'autre, dégâts, vie et armure suivent les modificateurs de famille.
- **Fenêtre plus large** : la fenêtre gagne 80 px de large, la fiche et les autres pages ont plus de place.
- **Correction, la fenêtre s'ouvre à nouveau** : la 0.4.0 ne chargeait pas son fichier d'interface en jeu (`function at line 582 has more than 60 upvalues`), la fenêtre de l'Atlas de chasse ne pouvait donc pas s'ouvrir.
- **Correction, fiche complète** : la vitesse d'attaque, le trait, les stats de famille et le régime ne s'affichaient pas dans la fiche ; c'est réglé, et les cases Dégâts, Armure et Vie ne chevauchent plus leur titre.

### Deutsch

- **Gesichter der Wildtiere**: jedes Wildtier in der Liste und im Steckbrief zeigt jetzt sein echtes Gesicht, vom Spiel aus seinem Modell gezeichnet. Die 14 Wildtiere ohne bekanntes Modell zeigen das Symbol ihrer Familie.
- **Reiter Mein Begleiter**: ein vierter Reiter stellt deinen aktuellen Begleiter jedem beliebigen Wildtier gegenüber. Suche nach Name oder Zone, grenze mit den Filtern Schneller, Gleiche Familie und Auf meiner Stufe ein (standardmäßig: die Wildtiere der Familie deines Begleiters, die schneller zuschlagen und die du jetzt zähmen kannst), und wähle eines für das Duell: Angriffstempo, geschätzter DPS, Gesundheit und Rüstung nebeneinander, mit Balken und dem Abstand in Prozent, dazu was das Wildtier lehrt, was es frisst und eine Schaltfläche für Pfeil und Markierung. Ein gezähmtes Wildtier übernimmt die Werte seiner Familie auf deiner Stufe: innerhalb einer Familie ändert sich nur das Tempo, zwischen Familien folgen Schaden, Gesundheit und Rüstung den Familienmodifikatoren.
- **Breiteres Fenster**: das Fenster ist 80 px breiter, Steckbrief und die anderen Seiten haben mehr Platz.
- **Behoben, das Fenster öffnet sich wieder**: 0.4.0 lud seine Oberflächendatei im Spiel nicht (`function at line 582 has more than 60 upvalues`), das Fenster des Jägeratlas ließ sich also nicht öffnen.
- **Behoben, vollständiger Steckbrief**: Angriffstempo, Merkmal, Familienwerte und Futter wurden im Steckbrief nicht angezeigt; jetzt schon, und die Felder Schaden, Rüstung und Gesundheit überdecken ihre Beschriftung nicht mehr.

### Español

- **La cara de las bestias**: cada bestia de la lista y de la ficha muestra ahora su cara real, dibujada por el juego a partir de su modelo. Las 14 bestias cuyo modelo se desconoce muestran el icono de su familia.
- **Pestaña Mi mascota**: una cuarta pestaña enfrenta tu mascota actual a cualquier bestia. Busca por nombre o zona, afina con los filtros Más rápidas, Misma familia y A mi nivel (por defecto: las bestias de la familia de tu mascota que atacan más rápido y que puedes domesticar ya) y elige una para ver el duelo: velocidad de ataque, DPS estimado, salud y armadura lado a lado, con barras y la diferencia en porcentaje, además de lo que enseña la bestia, lo que come y un botón de flecha y marca. Una bestia domesticada toma las estadísticas de su familia a tu nivel: dentro de una familia solo cambia la velocidad; entre familias, daño, salud y armadura siguen los modificadores de familia.
- **Ventana más ancha**: la ventana gana 80 px de ancho; la ficha y las demás páginas tienen más espacio.
- **Corregido, la ventana vuelve a abrirse**: la 0.4.0 no cargaba su archivo de interfaz en el juego (`function at line 582 has more than 60 upvalues`), así que la ventana del Atlas del cazador no se podía abrir.
- **Corregido, ficha completa**: la velocidad de ataque, el rasgo, las estadísticas de familia y la dieta no aparecían en la ficha; ahora sí, y las casillas de daño, armadura y salud ya no tapan su título.

## 0.4.0 - 2026-12-01

### Added

- **Beast stats card**: the panel beside the beast list now shows what the selected beast is worth as a pet: its attack speed (`1.0 s · +100 %`) over a bar, the attack-speed trait it carries, its family's damage, armor and health modifiers, its role (Offensive, Defensive, General) and what it eats. The map stays one click away with Show on map.
- **Fast beasts stand out**: in the beast list, a small pill after the name gives the attack speed of every beast faster than the standard 2.0 s.

### Data

- Database update from Petopia Forever and Wowhead Forever: 481 teaching beasts (9 new, among them Zopilote, Chasm Crawler, Methuselah Crab, Mirrorscale, Gargantuan Plaguebat and Elder Daggermaw), and several ranks corrected (Barnabus now teaches Bite 5, Ressan the Needler Sonic Blast 1, the Winterspring and Ironbeak owls Mine!).
- Attack speeds come from Petopia, measured in game, and from Wowhead when Petopia has none; the two sources agree on 585 of the 590 beasts they share.

### Français

- **Fiche de la bête** : le panneau à côté de la liste montre ce que vaut la bête sélectionnée comme familier : sa vitesse d'attaque (`1,0 s · +100 %`) sur une barre, le trait de vitesse qu'elle porte, les modificateurs de dégâts, d'armure et de vie de sa famille, son rôle (Offensif, Défensif, Général) et ce qu'elle mange. La carte reste à un clic avec Montrer sur la carte.
- **Les bêtes rapides se repèrent** : dans la liste, une petite pastille après le nom donne la vitesse d'attaque de chaque bête plus rapide que les 2,0 s habituelles.
- **Données** : mise à jour depuis Petopia Forever et Wowhead Forever, 481 bêtes qui enseignent (9 nouvelles, dont Zopilote, Chasm Crawler, Methuselah Crab, Mirrorscale, Gargantuan Plaguebat et Elder Daggermaw), et plusieurs rangs corrigés (Barnabus enseigne désormais Morsure 5 ; Ressan le Harceleur et les chouettes du Berceau-de-l'Hiver et Bec-de-fer sont corrigés aussi).
- **Données** : les vitesses d'attaque viennent de Petopia, mesurées en jeu, et de Wowhead quand Petopia n'en a pas ; les deux sources concordent sur 585 des 590 bêtes qu'elles partagent.

### Deutsch

- **Wildtier-Steckbrief**: das Feld neben der Liste zeigt, was das gewählte Wildtier als Begleiter taugt: sein Angriffstempo (`1,0 s · +100 %`) über einem Balken, das Tempo-Merkmal, das es trägt, die Schadens-, Rüstungs- und Gesundheitsmodifikatoren seiner Familie, seine Rolle (Offensiv, Defensiv, Ausgeglichen) und was es frisst. Die Karte bleibt einen Klick entfernt.
- **Schnelle Wildtiere fallen auf**: in der Liste nennt eine kleine Pille nach dem Namen das Angriffstempo jedes Wildtiers, das schneller als die üblichen 2,0 s zuschlägt.
- **Daten**: Aktualisierung aus Petopia Forever und Wowhead Forever, 481 lehrende Wildtiere (9 neue) und mehrere korrigierte Ränge (Barnabus lehrt jetzt Biss 5).
- **Daten**: die Angriffstempos stammen von Petopia, im Spiel gemessen, sonst von Wowhead; beide Quellen stimmen bei 585 von 590 gemeinsamen Wildtieren überein.

### Español

- **Ficha de la bestia**: el panel junto a la lista muestra lo que vale la bestia elegida como mascota: su velocidad de ataque (`1,0 s · +100 %`) sobre una barra, el rasgo de velocidad que lleva, los modificadores de daño, armadura y salud de su familia, su papel (Ofensivo, Defensivo, Equilibrado) y lo que come. El mapa sigue a un clic.
- **Las bestias rápidas destacan**: en la lista, una pequeña etiqueta tras el nombre da la velocidad de ataque de cada bestia más rápida que los 2,0 s habituales.
- **Datos**: actualización desde Petopia Forever y Wowhead Forever, 481 bestias que enseñan (9 nuevas) y varios rangos corregidos (Barnabus enseña ahora Mordedura 5).
- **Datos**: las velocidades de ataque vienen de Petopia, medidas en el juego, y de Wowhead cuando Petopia no las tiene; las dos fuentes coinciden en 585 de las 590 bestias que comparten.

## 0.3.0 - 2026-11-24

### Added

- **German and Spanish**: the window, the tooltips, the beast alert, the Here tab, the hidden-pet page and the slash commands now speak German on a deDE client and Spanish on esES and esMX clients. Every other client still gets English, and a French one French. On a German client the addon is named Jägeratlas, on a Spanish one Atlas del cazador.
- **Names in German and Spanish**: of the 472 teaching beasts, 399 carry a German name, 383 a Spanish one and 374 a Mexican-Spanish one, the rest keeping their English name; the families, the zone labels and the items of the hidden pets follow the same rule.
- **A name per language**: a beast the addon notes while you play keeps the name of the client it was seen on, so a name learned in French never shows on a German client, and the other way round.

### Changed

- **Coordinates** print with a comma on a French, German or Spanish client (`67,4`), and still with a dot in English.
- **Dates** follow the client's order: dd.mm.yyyy in German, dd/mm/yyyy in French and Spanish, the data file's own yyyy-mm-dd in English.
- **Damage ranges** in the rank tooltip are translated: "7-9 dégâts", "7–9 Schaden", "7-9 de daño".
- **Wider subtitle**: the line under the title now spans the whole header, so a rank description stays on one line instead of running into the tabs.
- **Chat colon**: a space before the colon stays a French habit; German and Spanish print the prefix without it.

### Data

- Database update: the German and Spanish names of the beasts, checked against the terms the game itself uses.
- Ta'shkal (Mount Hyjal): the hidden-pet page is in German and Spanish too, title, steps, item and both map labels included.

### Français

- **Allemand et espagnol** : la fenêtre, les infobulles, l'alerte de bête, l'onglet Ici, la page des bêtes cachées et les commandes parlent désormais allemand sur un client deDE et espagnol sur esES et esMX. Tous les autres clients gardent l'anglais, et un client français le français. Sur un client allemand l'addon s'appelle Jägeratlas, sur un client espagnol Atlas del cazador.
- **Noms en allemand et en espagnol** : sur les 472 bêtes qui enseignent, 399 ont un nom allemand, 383 un nom espagnol et 374 un nom mexicain-espagnol, les autres gardent leur nom anglais ; les familles, les libellés de zone et les objets des bêtes cachées suivent la même règle.
- **Un nom par langue** : une bête notée en jeu garde le nom du client où elle a été vue, un nom appris en français ne s'affiche donc jamais sur un client allemand, et inversement.
- **Coordonnées** : avec une virgule sur un client français, allemand ou espagnol (`67,4`), toujours avec un point en anglais.
- **Dates** : dans l'ordre du client, jj.mm.aaaa en allemand, jj/mm/aaaa en français et en espagnol, aaaa-mm-jj en anglais comme dans le fichier de données.
- **Dégâts des rangs** : dans l'infobulle, « 7-9 dégâts », « 7–9 Schaden », « 7-9 de daño ».
- **Sous-titre plus large** : la ligne sous le titre occupe toute la largeur de l'en-tête, une description de rang tient donc sur une ligne au lieu de déborder sur les onglets.
- **Deux-points du chat** : l'espace avant les deux-points reste une habitude française ; l'allemand et l'espagnol écrivent le préfixe sans.
- **Données** : mise à jour de la base, les noms allemands et espagnols des bêtes, vérifiés sur les termes employés par le jeu.
- **Données** : Ta'shkal (Mont Hyjal), la page des bêtes cachées est aussi en allemand et en espagnol, titre, étapes, objet et les deux libellés de carte compris.
- **Traductions nouvelles** : l'allemand et l'espagnol sont nouveaux, un terme peut donc sonner faux en jeu. Dites-moi lequel et où vous l'avez vu, je le corrige à la version suivante.

### Deutsch

- **Deutsch und Spanisch**: das Fenster, die Tooltips, die Wildtier-Warnung, der Tab Hier, die Seite der versteckten Begleiter und die Befehle sprechen jetzt auf einem deDE-Client Deutsch und auf esES- und esMX-Clients Spanisch. Alle anderen Clients behalten Englisch, ein französischer das Französische. Auf einem deutschen Client heißt der Addon Jägeratlas, auf einem spanischen Atlas del cazador.
- **Namen auf Deutsch und Spanisch**: von den 472 lehrenden Wildtieren haben 399 einen deutschen Namen, 383 einen spanischen und 374 einen mexikanisch-spanischen, die übrigen behalten ihren englischen; Familien, Zonenbezeichnungen und Gegenstände der versteckten Begleiter folgen derselben Regel.
- **Ein Name pro Sprache**: ein im Spiel notiertes Wildtier behält den Namen des Clients, auf dem es gesehen wurde; ein auf Französisch gelernter Name erscheint also nie auf einem deutschen Client, und umgekehrt.
- **Koordinaten** stehen mit Komma auf einem französischen, deutschen oder spanischen Client (`67,4`), auf Englisch weiter mit Punkt.
- **Datumsangaben** folgen der Reihenfolge des Clients: TT.MM.JJJJ auf Deutsch, TT/MM/JJJJ auf Französisch und Spanisch, JJJJ-MM-TT auf Englisch wie in der Datendatei.
- **Schadensbereiche** im Rang-Tooltip sind übersetzt: „7-9 dégâts", „7–9 Schaden", „7-9 de daño".
- **Breitere Unterzeile**: die Zeile unter dem Titel nimmt die ganze Breite des Kopfes ein, eine Rangbeschreibung bleibt also in einer Zeile und läuft nicht in die Tabs.
- **Doppelpunkt im Chat**: das Leerzeichen vor dem Doppelpunkt bleibt französische Sitte; Deutsch und Spanisch schreiben das Präfix ohne.
- **Daten**: Datenbank-Aktualisierung, die deutschen und spanischen Wildtiernamen, geprüft an den Begriffen, die das Spiel selbst verwendet.
- **Daten**: Ta'shkal (Hyjal), die Seite der versteckten Begleiter gibt es auch auf Deutsch und Spanisch, samt Titel, Schritten, Gegenstand und beiden Kartenbezeichnungen.
- **Neue Übersetzungen**: Deutsch und Spanisch sind neu, ein Begriff kann also im Spiel daneben klingen. Sag mir welcher und wo du ihn gesehen hast, ich korrigiere ihn in der nächsten Version.

### Español

- **Alemán y español**: la ventana, las descripciones emergentes, la alerta de bestia, la pestaña Aquí, la página de las mascotas ocultas y los comandos hablan ahora alemán en un cliente deDE y español en clientes esES y esMX. Los demás clientes conservan el inglés, y uno francés el francés. En un cliente alemán el addon se llama Jägeratlas, en uno español Atlas del cazador.
- **Nombres en alemán y en español**: de las 472 bestias que enseñan, 399 tienen un nombre alemán, 383 uno español y 374 uno español de México, las demás conservan su nombre inglés; las familias, las zonas y los objetos de las mascotas ocultas siguen la misma regla.
- **Un nombre por idioma**: una bestia anotada en el juego conserva el nombre del cliente donde se vio, así que un nombre aprendido en francés nunca aparece en un cliente alemán, ni al revés.
- **Coordenadas** con coma en un cliente francés, alemán o español («67,4»), y todavía con punto en inglés.
- **Fechas** en el orden del cliente: dd.mm.aaaa en alemán, dd/mm/aaaa en francés y español, aaaa-mm-dd en inglés como en el archivo de datos.
- **Daño de los rangos** traducido en la descripción emergente: «7-9 dégâts», «7–9 Schaden», «7-9 de daño».
- **Subtítulo más ancho**: la línea bajo el título ocupa todo el ancho de la cabecera, así una descripción de rango cabe en una línea en lugar de meterse en las pestañas.
- **Dos puntos del chat**: el espacio antes de los dos puntos sigue siendo costumbre francesa; el alemán y el español escriben el prefijo sin él.
- **Datos**: actualización de la base, los nombres alemanes y españoles de las bestias, comprobados con los términos que usa el juego.
- **Datos**: Ta'shkal (Monte Hyjal), la página de las mascotas ocultas también está en alemán y en español, con título, pasos, objeto y las dos etiquetas del mapa.
- **Traducciones nuevas**: el alemán y el español son nuevos, así que algún término puede sonar raro en el juego. Dime cuál y dónde lo viste, y lo corrijo en la versión siguiente.

## 0.2.2 - 2026-11-24

### Added

- **Rank strip**: under the window title, every rank of the chosen ability (`Ranks 1 2 3 4 [5] 6 7 8`), with the rank on show filled. Click a rank to look at it: the list shows the beasts that teach that rank. The colours say where your pet stands: known, next, or too low a pet level. Hover a pill for the pet level, the training points and the effect.
- **Hidden pets, two places**: on the Ta'shkal page, two chips over the map switch between where the figurine lies and where the cat appears; the map and both map buttons follow the chip. The page opens on the figurine while the bags hold fewer than needed.

### Changed

- **Every beast at first**: the filters start off, so the first list is every teacher of the rank. You narrow it down, and never wonder why it is short.
- **Taller window**: 34 pixels more, for the rank strip.

### Data

- Ta'shkal (Mount Hyjal, hidden cat): the Corrupted Cat Figurine lies at 45.5 78.5 in the fel pools, the page says to come at level 58, and the steps are rewritten around it.

### Fixed

- After the pet learns a rank, the window stays on the same ability (it used to jump to the first ability of the list).
- A card of the Here tab that points at a rank the pet already knows now opens that exact rank.

### Français

- **Bande de rangs** : sous le titre, tous les rangs de la compétence choisie (`Rangs 1 2 3 4 [5] 6 7 8`), le rang affiché rempli. Un clic sur un rang l'affiche : la liste montre les bêtes qui enseignent ce rang. Les couleurs disent où en est le familier : connu, prochain, ou niveau de familier trop bas. Le survol d'une pastille donne le niveau du familier, les points de dressage et l'effet.
- **Bêtes cachées, deux lieux** : sur la page de Ta'shkal, deux pastilles au-dessus de la carte basculent entre l'endroit de la figurine et celui où le félin apparaît ; la carte et les deux boutons de carte suivent la pastille. La page s'ouvre sur la figurine tant que les sacs en portent moins qu'il n'en faut.
- **Toutes les bêtes au départ** : les filtres sont coupés au lancement, la première liste montre donc tous les maîtres du rang. On la resserre, et on ne se demande plus pourquoi elle est courte.
- **Fenêtre plus haute** : 34 pixels de plus, pour la bande de rangs.
- **Données** : Ta'shkal (Mont Hyjal, félin caché), la Figurine de chat corrompue se trouve à 45,5 78,5 dans les bassins gangrenés, la page conseille de venir au niveau 58, et les étapes sont réécrites autour d'elle.
- **Corrigé** : après l'apprentissage d'un rang par le familier, la fenêtre reste sur la même compétence (elle sautait avant à la première compétence de la liste).
- **Corrigé** : une carte de l'onglet Ici qui pointe un rang que le familier connaît déjà ouvre maintenant ce rang exact.

## 0.2.1 - 2026-11-23

### Data

- Database update: 472 teaching beasts (+33) and 569 teacher links (+47).
- Two new zones, Mount Hyjal and Shen'dralas, with the beasts that live there.
- 19 beasts are now placed in every zone they live in, not only the first one.
- Ranks that had no teacher now have one, from Web 4 and Sonic Blast 4 to Swipe 3, Tendon Rip 5, Mine! 4, Savage Rend 5 and Pinch 3-4.
- Two families corrected: Vulgara the Insatiable is a Fox, Shriekling Fledgling a Bird of Prey.
- 10 beasts still have no location: Forever-only NPCs that no source places.

### Français

- **Données** : mise à jour de la base, 472 bêtes qui enseignent (+33) et 569 liens (+47).
- Deux nouvelles zones, le Mont Hyjal et Shen'dralas, avec les bêtes qui y vivent.
- 19 bêtes sont désormais placées dans toutes leurs zones, pas seulement la première.
- Des rangs qui n'avaient aucun maître en ont un (Web 4, Sonic Blast 4, Swipe 3, Tendon Rip 5, Mine! 4, Savage Rend 5, Pinch 3 et 4).
- Deux familles corrigées : Vulgara l'Insatiable est un Renard, Jeune criailleuse un Oiseau de proie.
- 10 bêtes n'ont toujours pas d'emplacement : des PNJ propres à Forever qu'aucune source ne place.

## 0.2.0 - 2026-11-21

### Added

- **Here tab**: everything the zone you stand in can teach your pet, sorted by interest. Tame now, when you have the level, already learned. A card opens its rank and beast.
- **Beast tooltip**: hovering a teaching beast tells you, rank by rank, whether to tame it, the pet level it needs, whether it is too high for you, or whether you already know it.
- **Beast alert**: a small banner when you target or hover a beast that teaches a rank your pet can take now. Once per beast and per session, never in combat, 5 seconds. Click it to open the atlas on that rank. `/atlas alerts` turns it off.
- **Sources shown**: each beast says where its information comes from (Verified, Seen in game, Petopia, HunterPetJournal, Wowhead). The Here tab shows the date of the data and the addon version.
- **Taming notes**: when you tame a beast, the addon notes the ranks the new pet arrives with. When you target a beast, it also notes its family, level and whether it is rare or elite, even from afar.

### Data

- 439 teaching beasts (+20), most of them in the new Riverglades, plus Ta'shkal in Mount Hyjal.
- 522 teacher links (+25) and 377 French names (+15).
- Drywallow Snapper now teaches Bite 5, following Petopia.
- The data now also takes in-game observations by the maintainer. A position is added only where no source places the beast, and ranks are confirmed by taming.

### Fixed

- On an English client, a beast seen in game no longer shows its French name.

### Français

- **Onglet Ici** : tout ce que la zone peut apprendre à votre familier, trié par intérêt.
- **Infobulle des bêtes** : un verdict par rang (à apprivoiser, familier niv. X requis, trop haute pour toi, déjà appris).
- **Alerte** : un petit bandeau quand une bête utile est ciblée, une fois par bête et par session, jamais en combat. `/atlas alerts` la coupe.
- **Sources affichées** : Vérifié, Vu en jeu, ou le site d'origine, avec la date des données.
- **Apprivoisement** : l'addon note les rangs du nouveau familier. Au ciblage, il note aussi la famille, le niveau et la rareté de la bête.
- **Données** : 439 bêtes (+20, surtout dans les Riverglades), 522 liens (+25), 377 noms français (+15).
- **Corrigé** : sur un client anglais, une bête vue en jeu ne s'affiche plus en français.

## 0.1.0 - 2026-11-18

First release: the pet's ranks (now, later, pet trainer), the beasts that teach each rank with filters, the map point, the arrow and pin, learned ranks, learning as you play, four themes and the hidden pets tab.
