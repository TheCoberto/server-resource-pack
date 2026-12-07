# Coberto's Server Resource Pack

Optional textures for TheCoberto's Paper plugins: Beverages, Skeleton Variants, Mystical Slots and Coberto's Utilities. Players are offered it when they join the server; saying no is fine, the items just keep their vanilla look.

- **Java** (`CobertoServerPack.zip`): drinks, the Mug, the Demolition Bow and Bow of Levitation (with draw animation), Explosive and Levitation Arrows, the Creeper Bomb, Candy Booties, the Soda Vending Machine, Beverage Fountain and Slot Machine items, and the loot crates (Crate, Spooky Crate, Holiday Crate). For Minecraft 1.21.4 and newer (made on 26.3).
- **Bedrock through Geyser** (`CobertoServerPack.mcpack` + `coberto_items.json`): drinks, the Mug, and 3D models for the Soda Vending Machine, Beverage Fountain, Slot Machine and the three loot crates (pack 1.7.0).

Download the files from [Releases](../../releases).

## How it works

Each plugin gives its items a custom model data number. The pack picks a texture for those numbers and uses the normal vanilla model for everything else, so the plugins work the same with or without it.

| Number | Item | Base item |
| --- | --- | --- |
| 4101-4118 | Drinks (Beverages' drink order) | Potion |
| 4201 | Mug | Bowl |
| 4202 | Soda Vending Machine | Iron Block |
| 4203 | Beverage Fountain | Quartz Pillar |
| 4301, 4302 | Demolition Bow, Bow of Levitation | Bow |
| 4311, 4312 | Explosive Arrow, Levitation Arrow | Arrow |
| 4321 | Creeper Bomb | Snowball |
| 4331 | Candy Booties | Leather Boots |
| 4401 | Slot Machine | Red Glazed Terracotta |
| 4501 | Holiday Crate (Coberto's Utilities) | Red Concrete |
| 4502 | Crate (Coberto's Utilities) | Barrel |
| 4503 | Spooky Crate (Coberto's Utilities) | Carved Pumpkin |

Placed machines, slot machines and loot crates keep their block, and the plugins put an item display over it showing the machine model (a resource pack can't change one placed block without changing every block of that type). Geyser can't show item displays by itself, so the server also runs the [GeyserDisplayEntity](https://github.com/GeyserExtensionists/GeyserDisplayEntity) extension (1.0.15, with its `GeyserDisplayEntityPack.mcpack` in Geyser's packs). Bedrock players then see the machine cube from the Bedrock pack (an attachable per machine). Trade-off: on Bedrock the three machine items are custom items, so Bedrock players can't place them; staff place machines. A crate's numbered item only ever sits inside its display, so the crate itself is placed as its plain block by anyone.

## Server setup

- `server.properties`: `resource-pack=<the release's zip URL>`, `resource-pack-sha1=<sha1 from the release>`, `require-resource-pack=false`.
- Geyser: put the `.mcpack` in `plugins/Geyser-Spigot/packs` and `coberto_items.json` in `plugins/Geyser-Spigot/custom_mappings`, then restart.

## Building

`build.ps1` builds everything into `dist\` from the textures in the Bedrock add-on repos (expected at `..\..\Minecraft Bedrock\`) and prints the zip's SHA-1.

## Face Moon

`FaceMoonPack.zip` (Java) and `FaceMoonPack.mcpack` (Bedrock) turn every moon phase into TheCoberto's face, blended into a cratered moon. They aren't set in `server.properties` or Geyser's packs folder: CobertoUtilities (`/facemoon`) sends them on the nights it picks. Built by `moon.ps1` from `sources/sky-face.png`.

## Music Selector sounds

The Music Selector (CobertoUtilities) can play every music track in the game, but tracks without a disc only exist in shuffled pools like `music.game`. The pack gives each one its own sound event, `coberto.music.<id>` (in `sounds.json` for Java and `sound_definitions.json` for Bedrock), pointing at the game's own file, so no music is shipped. The list is `$music` in `build.ps1` and must match `Track.java` in coberto-utilities. Bedrock still uses the old file names for the older C418 tracks (`calm3` is Sweden, `creative4` is Aria Math), mapped in `$bedrockFile`.
