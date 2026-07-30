# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`orelia-resourcepack` is a plain Minecraft Java Edition **resource pack** (not a plugin, no build tooling beyond
zipping) that supplies the client-side assets the Orelia RPG suite's plugins reference by ID: custom item/weapon
models, GUI panel textures, and mob/boss appearance assets. Target version is 1.21.11 (`pack_format: 75` in
`pack.mcmeta`).

The plugin repos (`orelia-core`, `orelia-world`, `orelia-extra`, `orelia-debug`, `orelia-serverutil`) never embed
resource-pack assets themselves — they only reference IDs (a weapon's `custom_model_data` string, a GUI's title
control character) that this repo's `assets/orelia/` namespace must define, or the client renders nothing/vanilla
fallback instead of the intended custom look.

## Layout and conventions

- `assets/minecraft/items/*.json` — one file per **vanilla base item id** (e.g. `golden_hoe.json`), using the
  1.21.4+ item model definition format (`minecraft:select` on the `minecraft:custom_model_data` component's string
  list, with a vanilla `fallback`). Every `case`'s `when` string must exactly match the string the plugin sets on
  that `ItemStack`'s `custom_model_data` component.
- `assets/orelia/` — this pack's own namespace; **all authored content** (models, textures, GUI font providers,
  sounds) lives here, never under `assets/minecraft/` except the per-item override files above. Keeps custom assets
  from colliding with any future vanilla addition under the `minecraft` namespace.
- **Naming convention**: a `custom_model_data` string (and the model/texture it points to) is always
  `orelia:<items.yml id>` — matching the plugin-side item's config ID one-to-one makes it possible to find the
  resource-pack side of a given weapon/armor piece without cross-referencing anything else.
- GUI backgrounds use the bitmap-font-in-inventory-title technique (`assets/orelia/font/gui.json` +
  `assets/orelia/textures/font/gui/*.png`) — see README.md section 2 for the mechanism. There is no in-repo way to
  preview alignment; it has to be checked in-game against the actual inventory type being opened.
- Per-instance mob/boss appearances (as opposed to a wholesale vanilla-mob texture swap under
  `assets/minecraft/textures/entity/`) are expected to be driven by the plugin attaching an Item/Block Display
  entity carrying a custom-model-data item — the asset side of that is identical to a normal custom item (section 1
  of the README), not anything special under `textures/entity/`.

## Build

`build.bat` zips `assets/`, `pack.mcmeta`, and `pack.png` into `dist/OreliaResourcePack.zip` (gitignored). There is
no test suite and no CI — verification is always "load the zip client-side and look at it in-game."

## Committing changes

When committing, also update README.md and README_EN.md accordingly.
