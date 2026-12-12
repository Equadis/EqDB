# EqDB

The item, loot and instance database for OctoWoW 1.12: Atlas-CFM, the AtlasLoot
tables, the embedded pfQuest loot snapshot, the octowow.st item names, vendor
sell values, and the item browser (`/eq database`, Ctrl+Alt on a mob).
Needs EqUI.

World-drop mounts the server no longer drops (Onyxian Drake 30017, riding
scorpids 30019-30026) are removed from the data and filtered out of every
answer, whichever provider supplied them.

## API

Everything another addon may ask goes through the `EqDB` global; nothing should
reach into `EqUI.modules.itemdatabase`. Every call is safe before the database
is up (reads answer nil or an empty list, actions answer false).

| Call | Answer |
|---|---|
| `EqDB.apiVersion` | `1` |
| `EqDB.IsReady()` | true once the module is bound |
| `EqDB.ItemInfo(item)` | `name, link, quality, texture, id` (item = id, link or exact name) |
| `EqDB.SearchItems(text [, filter])` | rows `{id, name, quality, providers}` |
| `EqDB.SearchSources(text)` | what an enemy or boss drops, found by name |
| `EqDB.LootForUnit(unitId [, name])` | `source, state`; `source.items` = rows `{id, chance, ...}` |
| `EqDB.LootForName(name)` | the same, by name |
| `EqDB.SourcesForItem(itemId)` | who drops an item |
| `EqDB.IsRetiredDrop(itemId)` | true for a mount the server no longer drops |
| `EqDB.OpenBrowser([source, name])` | opens the browser |
| `EqDB.SearchFor(text)` | opens the browser on a search |

## Saved variables

`AtlasCFMOptions`, `AtlasCFMCharDB` and `AtlasLootCharDB` keep their names;
`..\EqUI\migrate_settings.py` copies them to `EqDB.lua`.
