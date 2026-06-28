# VMangos -> TrinityCore SQL Migration

This directory contains SQL equivalents of the Python-based database migration
script (`db_import.py`). These files perform the same end result: migrating data
from a VMangos database (`tbcmangos`) to TrinityCore databases
(`world` and `hotfixes`).

## Quick Start

```bash
mysql -u root -p < 00_run_all.sql
```

Or step by step:
```bash
mysql -u root -p world < 01_misc.sql
mysql -u root -p world < 02_events.sql
# ... etc
```

## Files

| File | Equivalent Python Module | What it does |
|------|-------------------------|--------------|
| `00_run_all.sql` | `db_import.py` | Master script that runs all steps |
| `00_npc_flag_mapping.sql` | `constants.py` | Documentation of NPC flag bit mapping |
| `01_misc.sql` | `importer/misc.py` | page_text, game_weather, points_of_interest |
| `02_events.sql` | `importer/event.py` | game_event, game_event_seasonal_questrelation |
| `03_area.sql` | `importer/area.py` | areatrigger_tavern, areatrigger_teleport, world_safe_locs |
| `04_battleground.sql` | `importer/battleground.py` | Cleans battleground data |
| `05_broadcast.sql` | `importer/broadcast.py` | broadcast_text (into hotfixes DB) |
| `06_gossip.sql` | `importer/gossip.py` | gossip_menu, gossip_menu_option |
| `07_graveyard.sql` | `importer/graveyard.py` | graveyard_zone |
| `08_item.sql` | `importer/item.py` | item_enchantment_template |
| `09_loot.sql` | `importer/loot.py` | All 9 loot template tables |
| `10_npc.sql` | `importer/npc.py` | npc_text, npc_vendor |
| `11_player.sql` | `importer/player.py` | player_xp_for_level, exploration_basexp, playercreateinfo, player_classlevelstats |
| `12_quest.sql` | `importer/quest.py` | quest_template, quest_template_addon, quest_objectives, quest_offer_reward, quest_request_items |
| `13_spell.sql` | `importer/spell.py` | spell_target_position, spell_group, spell_threat, spell_ranks |
| `14_trainer.sql` | `importer/trainer.py` | trainer, creature_trainer, trainer_spell |
| `15_transport.sql` | `importer/transport.py` | transports, gameobject_template (transport data) |
| `16_creature_template.sql` | `importer/creature.py` | creature_template, creature_template_addon, creature_template_model, creature_template_resistance, creature_template_spell, creature_model_info |
| `17_creature_entry.sql` | `importer/creature.py` | creature (spawn entries), creature_equip_template, game_event_creature |
| `18_gameobject.sql` | `importer/gameobject.py` | gameobject_template, gameobject_template_addon, gameobject (spawns), game_event_gameobject |
| `19_pool.sql` | `importer/pool.py` | pool_template, pool_members |
| `20_cleanup.sql` | `importer/cleanup.py` | Cleans modern/obsolete data |

## Important Differences from Python Version

### 1. GUID Preservation
The Python importer generates new GUIDs for creature/gameobject entries. The SQL
version preserves original VMangos GUIDs, which is appropriate for fresh Trinity
DB imports. If you need to merge into an existing Trinity DB, use the Python version.

### 2. Pool Member Matching
The Python uses a `tri_closest()` function that matches VMangos GUIDs to Trinity
GUIDs by position (within 0.001 units). The SQL version assumes GUIDs are preserved
and does direct mapping. If your Trinity DB has different GUIDs, you'll need to
add position-matching JOINs.

### 3. Graveyard Safe Locs
The Python reads from `WorldSafeLocs.json`. The SQL version assumes this data is
already in `world_safe_locs` or uses `areatrigger_teleport` as a fallback.

### 4. Broadcast Text CSV
The Python imports `BroadcastTexts1.csv` (from hermes proxy). This CSV import is
not included in the SQL version. If you need it, load the CSV separately.

### 5. NPC Text Broadcast IDs
The Python generates new broadcast_text IDs sequentially. The SQL version uses
MySQL session variables to generate sequential IDs, which works but requires
careful execution order.

### 6. Creature Entry Equipment
The Python resolves equipment_id from creature_addon or creature_template. The
SQL version does this with UPDATE JOINs after the initial insert.

## Database Names

| Python Variable | Database Name |
|----------------|---------------|
| `tri_world` | `world` |
| `tri_hotfix` | `hotfixes` |
| `vm_world` | `tbcmangos` |

## Performance Notes

- The SQL version is significantly faster than Python because it uses set-based
  operations instead of row-by-row processing.
- Foreign key checks and unique checks are disabled during migration for speed.
- For very large databases, consider running during low-traffic periods.
- The `00_run_all.sql` script disables `foreign_key_checks` and `unique_checks`
  for the session. Re-enable them at the end.

## Verification

After migration, run the Python `db_verify.py` script to verify data integrity,
or compare row counts between source and target tables.

## Troubleshooting

- **Duplicate key errors**: Some tables use `REPLACE INTO` to handle this. If you
  get errors, ensure you're running steps in order.
- **Foreign key constraint failures**: The script disables FK checks. If you run
  individual files, add `SET foreign_key_checks = 0;` at the top.
- **Memory issues**: For very large tables, consider increasing MySQL's
  `max_allowed_packet` and `innodb_buffer_pool_size`.
