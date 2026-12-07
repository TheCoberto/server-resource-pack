<#
.SYNOPSIS
  Builds the server resource packs from the Bedrock add-ons' textures.

.DESCRIPTION
  Makes, in dist\:
    - CobertoServerPack.zip      Java resource pack (server.properties resource-pack)
    - CobertoServerPack.mcpack   Bedrock pack for Geyser (plugins\Geyser-Spigot\packs)
    - coberto_items.json         Geyser item mappings (plugins\Geyser-Spigot\custom_mappings)
  and prints the zip's SHA-1 for server.properties (resource-pack-sha1).

  The Paper plugins give each custom item a custom model data number. The Java pack
  shows that number's texture and falls back to the vanilla model for everything else,
  so the plugins work the same without the pack.

  Textures are copied from the Bedrock add-on repos next to this one's parent folder
  (..\..\Minecraft Bedrock\...), so the Java and Bedrock looks stay the same.
#>
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$bedrock = Join-Path $root '..\..\Minecraft Bedrock' | Resolve-Path
$bev = Join-Path $bedrock "beverages-minecraft-bedrock\TheCoberto's Beverages\Beverages RP\textures"
$skel = Join-Path $bedrock "skeleton-variants\TheCoberto's Skeleton Variants\RP Skeleton Variants\textures"
$slots = Join-Path $bedrock "mystical-slots\TheCoberto's Mystical Slots\Mystical Slots RP\textures"
$util = Join-Path $bedrock "coberto-utilities\Coberto Utilities\Coberto's Utilities RP\textures"

# ---------- What's in the pack ----------
# Item textures: name -> source png. Model numbers must match the Paper plugins.
$drinks = 'haste_potion', 'soda', 'apple_cider', 'iced_tea', 'coffee', 'sweet_berry_smoothie', 'hot_cocoa', 'glow_berry_juice'
# Beverages' Drink enum order: the 8 drinks, then Strong and Extended of the upgradable ones (same texture).
$drinkOrder = $drinks + @('haste_potion', 'haste_potion', 'soda', 'soda', 'apple_cider', 'apple_cider', 'iced_tea', 'iced_tea', 'coffee', 'coffee')
$drinkIds = $drinks + @('haste_potion_strong', 'haste_potion_long', 'soda_strong', 'soda_long', 'apple_cider_strong', 'apple_cider_long',
    'iced_tea_strong', 'iced_tea_long', 'coffee_strong', 'coffee_long')
$drinkNames = @{ haste_potion = 'Haste Potion'; soda = 'Soda'; apple_cider = 'Apple Cider'; iced_tea = 'Iced Tea'; coffee = 'Coffee'
    sweet_berry_smoothie = 'Sweet Berry Smoothie'; hot_cocoa = 'Hot Cocoa'; glow_berry_juice = 'Glow Berry Juice' }

$textures = [ordered]@{}
foreach ($d in $drinks) { $textures["item/$d"] = "$bev\items\$d.png" }
$textures['item/mug'] = "$bev\items\mug.png"
foreach ($b in 'explosive_bow', 'levitation_bow') {
    $textures["item/$b"] = "$skel\items\$b.png"
    foreach ($i in 0..2) { $textures["item/${b}_pulling_$i"] = "$skel\items\${b}_pulling_$i.png" }
}
$textures['item/explosive_arrow'] = "$skel\items\arrow\explosive_arrow.png"
$textures['item/levitation_arrow'] = "$skel\items\arrow\levitation_arrow.png"
$textures['item/creeper_bomb'] = "$skel\items\throwable\creeper_bomb.png"
$textures['item/candy_booties'] = "$skel\items\candy_booties.png"
foreach ($f in 'front', 'side', 'top') {
    $textures["block/vending_machine_$f"] = "$bev\blocks\vending_machine_$f.png"
    $textures["block/beverage_fountain_$f"] = "$bev\blocks\beverage_fountain_$f.png"
}
foreach ($f in 'front', 'side', 'top', 'bottom') { $textures["block/slot_machine_$f"] = "$slots\blocks\slot_machine_$f.png" }
# Loot crates (CobertoUtilities): model number and the block each one is placed as.
$crates = [ordered]@{
    holiday_crate = @{ cmd = 4501; base = 'red_concrete'; label = 'Holiday Crate' }
    crate         = @{ cmd = 4502; base = 'barrel'; label = 'Crate' }
    spooky_crate  = @{ cmd = 4503; base = 'carved_pumpkin'; label = 'Spooky Crate' }
}
foreach ($c in $crates.Keys) { foreach ($f in 'side', 'top') { $textures["block/${c}_$f"] = "$util\blocks\${c}_$f.png" } }

# Music Selector tracks with no disc (CobertoUtilities Track.java, the same list): each gets its own sound
# event, coberto.music.<last part of the path>, pointing at the game's own file. No music is shipped.
$music = @(
    'music/game/a_familiar_room',
    'music/game/an_ordinary_day',
    'music/game/ancestry',
    'music/game/below_and_above',
    'music/game/broken_clocks',
    'music/game/bromeliad',
    'music/game/clark',
    'music/game/comforting_memories',
    'music/game/creative/aria_math',
    'music/game/creative/biome_fest',
    'music/game/creative/blind_spots',
    'music/game/creative/dreiton',
    'music/game/creative/haunt_muskie',
    'music/game/creative/taswell',
    'music/game/crescent_dunes',
    'music/game/danny',
    'music/game/deeper',
    'music/game/dry_hands',
    'music/game/ebb',
    'music/game/echo_in_the_wind',
    'music/game/eld_unknown',
    'music/game/end/alpha',
    'music/game/end/boss',
    'music/game/end/the_end',
    'music/game/endless',
    'music/game/featherfall',
    'music/game/fireflies',
    'music/game/floating_dream',
    'music/game/haggstrom',
    'music/game/home',
    'music/game/infinite_amethyst',
    'music/game/key',
    'music/game/komorebi',
    'music/game/left_to_bloom',
    'music/game/lilypad',
    'music/game/living_mice',
    'music/game/memories',
    'music/game/mice_on_venus',
    'music/game/minecraft',
    'music/game/nether/ballad_of_the_cats',
    'music/game/nether/concrete_halls',
    'music/game/nether/crimson_forest/chrysopoeia',
    'music/game/nether/dead_voxel',
    'music/game/nether/nether_wastes/rubedo',
    'music/game/nether/soulsand_valley/so_below',
    'music/game/nether/warmth',
    'music/game/nightly',
    'music/game/one_more_day',
    'music/game/os_piano',
    'music/game/oxygene',
    'music/game/pokopoko',
    'music/game/puzzlebox',
    'music/game/shores',
    'music/game/stand_tall',
    'music/game/subwoofer_lullaby',
    'music/game/swamp/aerie',
    'music/game/swamp/firebugs',
    'music/game/swamp/labyrinthine',
    'music/game/sweden',
    'music/game/watcher',
    'music/game/water/axolotl',
    'music/game/water/dragon_fish',
    'music/game/water/shuniji',
    'music/game/wending',
    'music/game/wet_hands',
    'music/game/yakusoku',
    'music/menu/beginning_2',
    'music/menu/floating_trees',
    'music/menu/moog_city_2',
    'music/menu/mutation'
)

# ---------- Helpers ----------
function Write-Json($path, $value) {
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    [IO.File]::WriteAllText($path, ($value | ConvertTo-Json -Depth 30), [Text.UTF8Encoding]::new($false))
}
function Model($name) { @{ type = 'minecraft:model'; model = "coberto:$name" } }
# Picks a model by the item's custom model data; anything else gets the vanilla model.
function Dispatch($fallback, $entries) {
    $list = @($entries | ForEach-Object { @{ threshold = $_[0]; model = $_[1] } })
    # Range dispatch uses the highest threshold at or below the value, so numbers past ours (other
    # plugins' items) would get our last texture. This entry sends them back to vanilla.
    $list += @{ threshold = ($list | ForEach-Object threshold | Measure-Object -Maximum).Maximum + 1; model = $fallback }
    @{ model = @{
            type     = 'minecraft:range_dispatch'
            property = 'minecraft:custom_model_data'
            index    = 0
            fallback = $fallback
            entries  = $list
        }
    }
}
function Bow($name) {
    @{
        type     = 'minecraft:condition'
        property = 'minecraft:using_item'
        on_false = Model "item/$name"
        on_true  = @{
            type     = 'minecraft:range_dispatch'
            property = 'minecraft:use_duration'
            scale    = 0.05
            fallback = Model "item/${name}_pulling_0"
            entries  = @(@{ threshold = 0.65; model = Model "item/${name}_pulling_1" }, @{ threshold = 0.9; model = Model "item/${name}_pulling_2" })
        }
    }
}

# ---------- Java pack ----------
$out = Join-Path $root 'build\java'
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
$assets = Join-Path $out 'assets'

Write-Json "$out\pack.mcmeta" @{ pack = @{
        description       = "Coberto's server: drinks, bows, slot machines and crates"
        min_format        = 46
        max_format        = 97
        pack_format       = 46
        supported_formats = @(46, 97)
    }
}
foreach ($t in $textures.GetEnumerator()) {
    if (-not (Test-Path -LiteralPath $t.Value)) { throw "Missing texture: $($t.Value)" }
    $dest = "$assets\coberto\textures\$($t.Key).png"
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    Copy-Item -LiteralPath $t.Value $dest
}

# Item models
foreach ($name in @($drinks) + 'mug', 'explosive_arrow', 'levitation_arrow', 'creeper_bomb', 'candy_booties') {
    Write-Json "$assets\coberto\models\item\$name.json" @{ parent = 'minecraft:item/generated'; textures = @{ layer0 = "coberto:item/$name" } }
}
foreach ($b in 'explosive_bow', 'levitation_bow') {
    foreach ($suffix in '', '_pulling_0', '_pulling_1', '_pulling_2') {
        Write-Json "$assets\coberto\models\item\$b$suffix.json" @{ parent = 'minecraft:item/bow'; textures = @{ layer0 = "coberto:item/$b$suffix" } }
    }
}
foreach ($m in 'vending_machine', 'beverage_fountain') {
    Write-Json "$assets\coberto\models\item\$m.json" @{ parent = 'minecraft:block/orientable'
        textures = @{ front = "coberto:block/${m}_front"; side = "coberto:block/${m}_side"; top = "coberto:block/${m}_top" } }
}
Write-Json "$assets\coberto\models\item\slot_machine.json" @{ parent = 'minecraft:block/orientable_with_bottom'
    textures = @{ front = 'coberto:block/slot_machine_front'; side = 'coberto:block/slot_machine_side'
        top = 'coberto:block/slot_machine_top'; bottom = 'coberto:block/slot_machine_bottom' } }
# The loot crates: the same on all four sides.
foreach ($c in $crates.Keys) {
    Write-Json "$assets\coberto\models\item\$c.json" @{ parent = 'minecraft:block/cube_column'
        textures = @{ end = "coberto:block/${c}_top"; side = "coberto:block/${c}_side" } }
}

# Item definitions: the vanilla definition (copied from the 26.3 client) as the fallback.
$items = "$assets\minecraft\items"
$potionVanilla = @{ type = 'minecraft:model'; model = 'minecraft:item/potion'; tints = @(@{ type = 'minecraft:potion'; default = -13083194 }) }
$entries = for ($i = 0; $i -lt $drinkOrder.Count; $i++) { , @((4101 + $i), (Model "item/$($drinkOrder[$i])")) }
Write-Json "$items\potion.json" (Dispatch $potionVanilla $entries)
Write-Json "$items\bowl.json" (Dispatch (@{ type = 'minecraft:model'; model = 'minecraft:item/bowl' }) @(, @(4201, (Model 'item/mug'))))
Write-Json "$items\iron_block.json" (Dispatch (@{ type = 'minecraft:model'; model = 'minecraft:block/iron_block' }) @(, @(4202, (Model 'item/vending_machine'))))
Write-Json "$items\quartz_pillar.json" (Dispatch (@{ type = 'minecraft:model'; model = 'minecraft:block/quartz_pillar' }) @(, @(4203, (Model 'item/beverage_fountain'))))
Write-Json "$items\red_glazed_terracotta.json" (Dispatch (@{ type = 'minecraft:model'; model = 'minecraft:block/red_glazed_terracotta' }) @(, @(4401, (Model 'item/slot_machine'))))
foreach ($c in $crates.Keys) {
    $info = $crates[$c]
    Write-Json "$items\$($info.base).json" (Dispatch (@{ type = 'minecraft:model'; model = "minecraft:block/$($info.base)" }) @(, @($info.cmd, (Model "item/$c"))))
}
Write-Json "$items\arrow.json" (Dispatch (@{ type = 'minecraft:model'; model = 'minecraft:item/arrow' }) @(@(4311, (Model 'item/explosive_arrow')), @(4312, (Model 'item/levitation_arrow'))))
Write-Json "$items\snowball.json" (Dispatch (@{ type = 'minecraft:model'; model = 'minecraft:item/snowball' }) @(, @(4321, (Model 'item/creeper_bomb'))))

$bowVanilla = @{
    type     = 'minecraft:condition'
    property = 'minecraft:using_item'
    on_false = @{ type = 'minecraft:model'; model = 'minecraft:item/bow' }
    on_true  = @{
        type     = 'minecraft:range_dispatch'
        property = 'minecraft:use_duration'
        scale    = 0.05
        fallback = @{ type = 'minecraft:model'; model = 'minecraft:item/bow_pulling_0' }
        entries  = @(@{ threshold = 0.65; model = @{ type = 'minecraft:model'; model = 'minecraft:item/bow_pulling_1' } },
            @{ threshold = 0.9; model = @{ type = 'minecraft:model'; model = 'minecraft:item/bow_pulling_2' } })
    }
}
Write-Json "$items\bow.json" (Dispatch $bowVanilla @(@(4301, (Bow 'explosive_bow')), @(4302, (Bow 'levitation_bow'))))

# Leather boots: keep vanilla's trims and dye for ordinary boots.
$tint = @(@{ type = 'minecraft:dye'; default = -6265536 })
$trims = 'quartz', 'iron', 'netherite', 'redstone', 'copper', 'gold', 'emerald', 'diamond', 'lapis', 'amethyst', 'resin'
$bootsVanilla = @{
    type     = 'minecraft:select'
    property = 'minecraft:trim_material'
    cases    = @($trims | ForEach-Object { @{ when = "minecraft:$_"; model = @{ type = 'minecraft:model'; model = "minecraft:item/leather_boots_${_}_trim"; tints = $tint } } })
    fallback = @{ type = 'minecraft:model'; model = 'minecraft:item/leather_boots'; tints = $tint }
}
Write-Json "$items\leather_boots.json" (Dispatch $bootsVanilla @(, @(4331, (Model 'item/candy_booties'))))

# Music Selector sounds (minecraft namespace, so Geyser passes the same name to Bedrock).
$sounds = [ordered]@{}
foreach ($p in $music) { $sounds["coberto.music.$(($p -split '/')[-1])"] = @{ sounds = @(@{ name = "minecraft:$p"; stream = $true }) } }
Write-Json "$assets\minecraft\sounds.json" $sounds

# ---------- Face Moon pack (FaceMoonPack.zip) ----------
# Its own pack: CobertoUtilities sends it to Java players on face nights and removes it at sunrise.
# See moon.ps1. The moon is drawn additively, so black is see-through.
. "$root\moon.ps1"
$fout = Join-Path $root 'build\facemoon'
if (Test-Path $fout) { Remove-Item $fout -Recurse -Force }
Write-Json "$fout\pack.mcmeta" @{ pack = @{ description = 'The moon is watching'; min_format = 46; max_format = 97; pack_format = 46; supported_formats = @(46, 97) } }
Save-Moon "$fout\assets\minecraft\textures\environment\celestial\moon" Files   # 1.21.11+
Save-Moon "$fout\assets\minecraft\textures\environment" Grid                    # 1.21.4-1.21.10


# ---------- Bedrock pack for Geyser ----------
# Drinks and the Mug, plus the three machines and the loot crates (CobertoUtilities; a crate item with
# the model number is only ever inside the display, so players still place the plain block). Bows, arrows, the bomb and booties stay vanilla-looking
# for Bedrock players, because Bedrock custom items can't shoot, be used as ammo or be worn the way the
# Java items do. The machines (Soda Vending Machine, Beverage Fountain, Slot Machine) are mapped so the
# GeyserDisplayEntity extension can show their placed look (an item display) as a 3D block; the
# trade-off is that Bedrock players can't place those items themselves (staff place machines).
$bout = Join-Path $root 'build\bedrock'
if (Test-Path $bout) { Remove-Item $bout -Recurse -Force }
Write-Json "$bout\manifest.json" @{
    format_version = 2
    header         = @{ name = "Coberto's Server Pack"; description = 'Drinks for Geyser players'; uuid = '8f4c2a6e-3b1d-4e7a-9c55-2d6b1f0a7e31'
        version = @(1, 7, 0); min_engine_version = @(1, 21, 0) }
    modules        = @(@{ type = 'resources'; uuid = 'c7a19e52-6f0b-4d38-8e21-5b9d3c4f6a08'; version = @(1, 7, 0) })
}
$tex = [ordered]@{}
# Music Selector sounds for Bedrock: Geyser sends coberto.music.<id>; Bedrock plays its own copy of the file.
$bsounds = [ordered]@{}
# Bedrock still uses the old file names for the older C418 tracks (Java renamed them). Others are assumed to match Java.
$bedrockFile = @{
    'music/game/minecraft' = 'music/game/calm1'; 'music/game/clark' = 'music/game/calm2'; 'music/game/sweden' = 'music/game/calm3'
    'music/game/subwoofer_lullaby' = 'music/game/hal1'; 'music/game/living_mice' = 'music/game/hal2'; 'music/game/haggstrom' = 'music/game/hal3'; 'music/game/danny' = 'music/game/hal4'
    'music/game/key' = 'music/game/nuance1'; 'music/game/oxygene' = 'music/game/nuance2'
    'music/game/dry_hands' = 'music/game/piano1'; 'music/game/wet_hands' = 'music/game/piano2'; 'music/game/mice_on_venus' = 'music/game/piano3'
    'music/game/creative/biome_fest' = 'music/game/creative/creative1'; 'music/game/creative/blind_spots' = 'music/game/creative/creative2'; 'music/game/creative/haunt_muskie' = 'music/game/creative/creative3'
    'music/game/creative/aria_math' = 'music/game/creative/creative4'; 'music/game/creative/dreiton' = 'music/game/creative/creative5'; 'music/game/creative/taswell' = 'music/game/creative/creative6'
    'music/menu/mutation' = 'music/menu/menu1'; 'music/menu/moog_city_2' = 'music/menu/menu2'; 'music/menu/beginning_2' = 'music/menu/menu3'; 'music/menu/floating_trees' = 'music/menu/menu4'
    'music/game/nether/concrete_halls' = 'music/game/nether/nether1'; 'music/game/nether/dead_voxel' = 'music/game/nether/nether2'; 'music/game/nether/warmth' = 'music/game/nether/nether3'; 'music/game/nether/ballad_of_the_cats' = 'music/game/nether/nether4'
    'music/game/end/the_end' = 'music/game/end/end'; 'music/game/end/alpha' = 'music/game/end/credits'
}
foreach ($p in $music) {
    $file = if ($bedrockFile[$p]) { $bedrockFile[$p] } else { $p }
    $bsounds["coberto.music.$(($p -split '/')[-1])"] = @{ category = 'record'; sounds = @(@{ name = "sounds/$file"; stream = $true }) }
}
Write-Json "$bout\sounds\sound_definitions.json" @{ format_version = '1.14.0'; sound_definitions = $bsounds }
foreach ($n in @($drinks) + 'mug') {
    Copy-Item -LiteralPath $textures["item/$n"] (New-Item -ItemType Directory -Force "$bout\textures\items").FullName
    $tex["coberto.$n"] = @{ textures = "textures/items/$n" }
}
# Machines: one 64x16 texture per machine (front, side, top, bottom), a 16-pixel cube with those
# faces (inflated half a pixel so it never z-fights with the block under it; Bedrock ignores the
# display's Java scale), and an attachable so the item draws as that cube wherever it's held, which is how
# GeyserDisplayEntity shows the item display that gives a placed machine its look.
Add-Type -AssemblyName System.Drawing
$machines = [ordered]@{
    vending_machine   = @{ cmd = 4202; base = 'minecraft:iron_block'; label = 'Soda Vending Machine'; bottom = 'top' }
    beverage_fountain = @{ cmd = 4203; base = 'minecraft:quartz_pillar'; label = 'Beverage Fountain'; bottom = 'top' }
    slot_machine      = @{ cmd = 4401; base = 'minecraft:red_glazed_terracotta'; label = 'Slot Machine'; bottom = 'bottom' }
}
foreach ($c in $crates.Keys) {
    $machines[$c] = @{ cmd = $crates[$c].cmd; base = "minecraft:$($crates[$c].base)"; label = $crates[$c].label; front = 'side'; bottom = 'top' }
}
$machineDefs = @{}
foreach ($m in $machines.Keys) {
    $info = $machines[$m]
    $front = if ($info.front) { $info.front } else { 'front' }
    $sheet = New-Object System.Drawing.Bitmap 64, 16
    $g = [System.Drawing.Graphics]::FromImage($sheet)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
    $i = 0
    foreach ($face in $front, 'side', 'top', $info.bottom) {
        $img = [System.Drawing.Image]::FromFile($textures["block/${m}_$face"])
        $g.DrawImage($img, (New-Object System.Drawing.Rectangle ($i * 16), 0, 16, 16))
        $img.Dispose(); $i++
    }
    $g.Dispose()
    New-Item -ItemType Directory -Force "$bout\textures\entity\coberto" | Out-Null
    $sheet.Save("$bout\textures\entity\coberto\$m.png", [System.Drawing.Imaging.ImageFormat]::Png); $sheet.Dispose()
    Copy-Item -LiteralPath $textures["block/${m}_$front"] "$bout\textures\items\$m.png"
    $tex["coberto.$m"] = @{ textures = "textures/items/$m" }
    $uv = { param($n) @{ uv = @(($n * 16), 0); uv_size = @(16, 16) } }
    Write-Json "$bout\models\entity\coberto_$m.geo.json" @{ format_version = '1.16.0'; 'minecraft:geometry' = @(@{
                description = @{ identifier = "geometry.coberto.$m"; texture_width = 64; texture_height = 16
                    visible_bounds_width = 3; visible_bounds_height = 3; visible_bounds_offset = @(0, 0.5, 0) }
                bones = @(@{ name = 'machine'; pivot = @(0, 8, 0); binding = 'q.item_slot_to_bone_name(c.item_slot)'
                        cubes = @(@{ origin = @(-8, 0, -8); size = @(16, 16, 16); inflate = 0.5
                                uv = @{ north = (& $uv 0); east = (& $uv 1); south = (& $uv 1); west = (& $uv 1); up = (& $uv 2); down = (& $uv 3) } }) })
            }) }
    Write-Json "$bout\attachables\$m.json" @{ format_version = '1.10.0'; 'minecraft:attachable' = @{ description = @{
                identifier = "coberto:$m"; materials = @{ default = 'entity_alphatest'; enchanted = 'entity_alphatest_glint' }
                textures = @{ default = "textures/entity/coberto/$m"; enchanted = 'textures/misc/enchanted_item_glint' }
                geometry = @{ default = "geometry.coberto.$m" }; render_controllers = @('controller.render.item_default') } } }
    $machineDefs[$info.base] = @(@{ type = 'legacy'; custom_model_data = $info.cmd; bedrock_identifier = "coberto:$m"; display_name = $info.label
            bedrock_options = @{ icon = "coberto.$m"; creative_category = 'none' } })
}
Write-Json "$bout\textures\item_texture.json" @{ resource_pack_name = 'coberto'; texture_name = 'atlas.items'; texture_data = $tex }

$potionDefs = for ($i = 0; $i -lt $drinkIds.Count; $i++) {
    $id = $drinkIds[$i]; $tx = $drinkOrder[$i]
    $label = $drinkNames[$tx]
    if ($id -like '*_strong') { $label = "Strong $label" } elseif ($id -like '*_long') { $label = "Extended $label" }
    @{ type = 'legacy'; custom_model_data = 4101 + $i; bedrock_identifier = "coberto:$id"; display_name = $label
        bedrock_options = @{ icon = "coberto.$tx"; creative_category = 'none' } }
}
$mappings = @{ format_version = 2; items = @{
        'minecraft:potion' = @($potionDefs)
        'minecraft:bowl'   = @(@{ type = 'legacy'; custom_model_data = 4201; bedrock_identifier = 'coberto:mug'; display_name = 'Mug'
                bedrock_options = @{ icon = 'coberto.mug'; creative_category = 'none' } })
    }
}
foreach ($k in $machineDefs.Keys) { $mappings.items[$k] = $machineDefs[$k] }



# Face Moon for Bedrock (FaceMoonPack.mcpack): CobertoUtilities has Geyser add it for
# Bedrock players who join during a face night.
$fbout = Join-Path $root 'build\facemoon-bedrock'
if (Test-Path $fbout) { Remove-Item $fbout -Recurse -Force }
Write-Json "$fbout\manifest.json" @{
    format_version = 2
    header         = @{ name = 'Face Moon'; description = 'The moon is watching'; uuid = '3e9b7c21-5a4d-4f86-b0e2-7c1d9a6f4b53'
        version = @(1, 0, 0); min_engine_version = @(1, 21, 0) }
    modules        = @(@{ type = 'resources'; uuid = 'a4f0d6e8-91c3-4b27-8d5e-2f6a0b9c1e74'; version = @(1, 0, 0) })
}
Save-Moon "$fbout\textures\environment" Grid
# ---------- Package ----------
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
# Not ZipFile.CreateFromDirectory: in Windows PowerShell it writes paths with '\', and
# Minecraft and Geyser only find files whose zip paths use '/'.
function New-PackZip([string]$folder, [string]$zipPath) {
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    $base = (Resolve-Path $folder).Path.TrimEnd('\') + '\'
    $zip = [IO.Compression.ZipFile]::Open($zipPath, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in Get-ChildItem $folder -Recurse -File | Sort-Object FullName) {
            $name = $file.FullName.Substring($base.Length).Replace('\', '/')
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $name)
        }
    } finally {
        $zip.Dispose()
    }
}
New-PackZip $out "$dist\CobertoServerPack.zip"
New-PackZip $bout "$dist\CobertoServerPack.mcpack"
New-PackZip $fout "$dist\FaceMoonPack.zip"
New-PackZip $fbout "$dist\FaceMoonPack.mcpack"
Write-Json "$dist\coberto_items.json" $mappings
$sha = (Get-FileHash "$dist\CobertoServerPack.zip" -Algorithm SHA1).Hash.ToLower()
$faceSha = (Get-FileHash "$dist\FaceMoonPack.zip" -Algorithm SHA1).Hash.ToLower()
Write-Host "Built dist\CobertoServerPack.zip (sha1 $sha), dist\CobertoServerPack.mcpack and dist\coberto_items.json"
Write-Host "Built dist\FaceMoonPack.zip (sha1 $faceSha): /facemoon pack <its url> $faceSha"
$sha
