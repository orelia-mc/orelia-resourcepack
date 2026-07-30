# orelia-resourcepack

Client-side resource pack for the Orelia RPG suite ([orelia-core](https://github.com/orelia-mc/orelia-core) / [orelia-world](https://github.com/orelia-mc/orelia-world) / [orelia-extra](https://github.com/orelia-mc/orelia-extra) / [orelia-debug](https://github.com/orelia-mc/orelia-debug) / [orelia-serverutil](https://github.com/orelia-mc/orelia-serverutil)). The plugins only handle server-side logic, so every asset that customizes weapon/GUI/mob-boss appearance lives here instead.

Target version: **Minecraft Java Edition 1.21.11** (`pack_format: 75`)

## Directory layout

```
orelia-resourcepack/
├── pack.mcmeta              # pack_format + description
├── pack.png                 # pack icon (currently a placeholder, needs real art)
├── build.bat                # zips assets/ into dist/OreliaResourcePack.zip
├── assets/
│   ├── minecraft/
│   │   └── items/           # per-vanilla-item-id model override (the 1.21.4+ format)
│   │       └── golden_hoe.json
│   └── orelia/               # this pack's own namespace - all authored assets live here
│       ├── models/item/      # custom item models (referenced from items/*.json)
│       ├── textures/
│       │   ├── item/         # custom item textures
│       │   ├── entity/       # textures for reskinning a mob/boss wholesale
│       │   ├── gui/          # regular GUI textures (icons, etc.)
│       │   └── font/gui/     # bitmap-font GUI panel images
│       ├── font/
│       │   └── gui.json      # maps the panel image above to a private-use-area character
│       └── sounds/           # custom sounds (*.ogg); add assets/orelia/sounds.json when used
```

## 1. Custom item/weapon textures (CustomModelData)

As of Minecraft 1.21.4, item appearance overrides moved from the old `overrides` array to a new per-item file at `assets/<namespace>/items/<vanilla item id>.json`. The recommended approach is a `select` model keyed off the **string** list in the `minecraft:custom_model_data` component (the old numeric CustomModelData index is deprecated).

`assets/minecraft/items/golden_hoe.json` is the example: modeled after orelia-core's mage-job wand (`items.yml`'s `magic_wand`, which reuses hoe materials), it swaps to the `orelia:item/magic_wand` model only when `custom_model_data`'s string is `"orelia:magic_wand"`, and falls back to the vanilla golden hoe otherwise.

```json
{
  "model": {
    "type": "minecraft:select",
    "property": "minecraft:custom_model_data",
    "index": 0,
    "cases": [
      { "when": "orelia:magic_wand", "model": { "type": "minecraft:model", "model": "orelia:item/magic_wand" } }
    ],
    "fallback": { "type": "minecraft:model", "model": "minecraft:item/golden_hoe" }
  }
}
```

**Convention**: when the plugin sets `custom_model_data`'s string on an `ItemStack`, use `"orelia:<items.yml id>"`. Every new weapon/armor piece needs one `case` added to the matching vanilla base item's `assets/minecraft/items/*.json`, plus its actual model/texture under `assets/orelia/`.

## 2. Custom GUI/UI textures

Inventory titles can embed a private-use-area character mapped, via a bitmap font provider like `assets/orelia/font/gui.json`, to an arbitrarily sized image. The common technique: the plugin's GUI title string carries that control character (plus negative-space characters for alignment) so a fully custom background image renders over the 9x6 inventory grid.

`assets/orelia/textures/font/gui/example_panel.png` (a 176x166 placeholder) and `assets/orelia/font/gui.json` are the minimal example. In real use, tune `ascent`/`height` to the panel size and the inventory type you're opening (chest vs. furnace, etc.) - alignment is inherently trial and error.

## 3. Custom mob/boss appearance

Within this repo alone (a plain resource pack), the only option is replacing a vanilla mob's texture outright (e.g. overriding `assets/minecraft/textures/entity/zombie/zombie.png`). That affects every entity of that type, so it doesn't work for giving one specific boss a unique look.

For per-instance appearances (what orelia-core's `monster`/`boss` modules need), the recommended approach is for the plugin to attach a Paper Item Display / Block Display entity carrying a custom-model-data item to the mob. The model/texture for that still lives under `assets/orelia/models/item/` and `assets/orelia/textures/item/`, same as section 1. `assets/orelia/textures/entity/` is left empty for the simpler whole-texture-replacement case.

## 4. Sounds and other general resources

Drop `*.ogg` files under `assets/orelia/sounds/` and map them in `assets/orelia/sounds.json` (not created yet - add it when the first custom sound is needed).

## Build

```
build.bat
```

Zips `assets/`, `pack.mcmeta`, and `pack.png` into `dist/OreliaResourcePack.zip` (`dist/` is gitignored). Upload that zip wherever your server hosts resource packs, or point Paper's `server.properties` `resource-pack` setting at it.

## Known gaps

- `pack.png`, `magic_wand.png`, and the GUI panel image are all solid-color placeholders - real artwork is still needed.
- `assets/orelia/textures/gui/` and `assets/orelia/textures/entity/` are still empty folders.
