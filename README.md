# Hunter's Atlas

*Version française : [README.fr.md](README.fr.md)*

A hunter pet-training atlas for **World of Warcraft: Forever 1.60.1** (`## Interface: 16001`).

Hunter's Atlas reads your active pet, shows which ability ranks it can learn now or later, lists every beast that teaches them with map pins, and lets you compare your pet against any beast in the game.

Available in **English, French** (*Atlas de chasse*), **German** (*Jägeratlas*) and **Spanish** (*Atlas del cazador*), with automatic native font support for **Korean** and **Chinese** clients.

![The window in the Twilight theme: the pet's ranks on the left, the beasts that teach the chosen rank, and the beast's spot on the zone map](docs/window-twilight.jpg)

| Show on map | Parchment theme |
| --- | --- |
| ![The beast's point on the world map](docs/world-map-pin.jpg) | ![The window in the Parchment theme with the theme menu open](docs/window-parchment.jpg) |

*Screenshots from a French client.*

## Features

### Four tabs

- **Abilities**: reads your pet's family, level and known spells by ID (works on any client language). Ranks are grouped into **Can learn now**, **Later** and **Pet trainer**, with a clickable rank strip, filters (*Tameable at your level*, *My faction*, *My zone*, *Dungeons*), 3D beast portraits, attack speed, family stats and diet. No pet out? Pick any family to browse.
- **Here**: everything your current zone can teach your pet — tame now, later, or already learned — with one-click jump to the rank and beast.
- **Hidden pets**: Forever-exclusive beasts unlocked through hidden steps, with locations and required items.
- **My pet**: duel your current pet against any beast (search by name or zone, even above your level; filter by *Faster*, *Same family*, *At my level*). Compares attack speed, estimated DPS, health and armor side by side.

### Map, tooltips & alerts

- **Show on map & waypoints**: opens the world map on the beast with a removable pin (right-click to clear), or sets a TomTom / native waypoint via **Arrow + pin**.
- **Beast tooltips & alerts**: hovering a teaching beast adds its verdict to the tooltip. Targeting or hovering a beast with a rank you can learn now shows a brief clickable banner out of combat (`/atlas alerts` to toggle).
- **Learns as you play**: remembers learned ranks per character (pointing you to Beast Training instead of taming again), records localized names and coordinates of beasts you meet, tracks newly tamed ranks, and logs when you last saw a rare alive or dead.

### Themes & fonts

- **4 themes**: Twilight (default), Night, Graphite, Parchment.
- **Font selector & LibSharedMedia-3.0**: switch fonts live (no `/reload`) from the gear menu or `/atlas font`. Uses [Inter](https://github.com/rsms/inter) (SIL OFL 1.1) on Latin/Cyrillic clients, automatically switches to the native game font on Korean (`koKR`) and Chinese (`zhCN`/`zhTW`) clients, and detects any fonts registered in `LibSharedMedia-3.0`.
- Draggable minimap button and addon compartment entry. Does nothing on non-hunter characters.

## Installation

- **CurseForge**: search for **Hunter's Atlas** in the CurseForge app.
- **Manual (GitHub)**: download the ZIP (**Code → Download ZIP**), rename `AtlasDeChasse-main` to `AtlasDeChasse`, copy it into `World of Warcraft\_forever_\Interface\AddOns\`, then restart the game completely.

## Commands

| Command | Effect |
| --- | --- |
| `/atlas` (or `/adc`) | Open or close the window |
| `/atlas theme <name>` | Switch theme (`twilight`, `night`, `graphite`, `parchment`) |
| `/atlas font <name>` | Switch font (`auto`, `inter`, `game`, native or SharedMedia fonts) |
| `/atlas minimap` | Show or hide the minimap button |
| `/atlas alerts` | Toggle beast alerts on or off |
| `/atlas help` | List available commands |

Minimap button: **left-click** opens the window, **right-click** opens the themes & font menu.

## Data & credits

Standalone addon — no required dependencies (integrates automatically with **TomTom** and **LibSharedMedia-3.0** when installed).

`Data/Data.lua` is generated automatically (do not edit by hand) and currently covers **33 abilities**, **156 ranks** (with spell IDs), **494 teaching beasts**, **625 map spots**, **19 families** and **49 zones**, compiled from:

- **[Petopia Forever](https://www.wow-petopia.com/forever/abilities.php)** — taught ranks, pet levels, training points and attack speeds
- **HunterPetJournal 1.5.0** — spell IDs, families, icons and coordinates
- **[Wowhead Forever](https://www.wowhead.com/forever)** — additional spawn points, ranks and the [hunter-pets catalogue](https://www.wowhead.com/forever/hunter-pets)
- **[Beastmaster Forever](https://beastmaster.io/forever/)** — Forever beasts, spawn spots, portraits and attack speeds
- **[warcraft.wiki.gg](https://warcraft.wiki.gg/wiki/Zones_by_level_(original))** — zone factions
- **Polestar** — localized beast names (`frFR`, `deDE`, `esES`, `esMX`)
- **In-game sightings** — gaps filled by taming and exploration (each beast shows its source badge)

Game names and texts belong to Blizzard Entertainment. Bundled font: [Inter](https://github.com/rsms/inter) (`Media/Fonts/Inter-OFL.txt`).

## Known limits

- A handful of Forever-only open-world beasts still lack published coordinates; targeting them in game fills them in automatically (recorded from your position, within ~28 yards).
- Pet loyalty and training points are not exposed by this client, so the addon does not display them.
