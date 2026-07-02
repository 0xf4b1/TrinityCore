-- =============================================================================
-- VMangos -> TrinityCore Database Migration (SQL version)
-- =============================================================================
-- This is the master script that runs all migration steps in order.
-- Equivalent to running db_import.py
--
-- USAGE:
--   mysql -u root -p < 00_run_all.sql
--
-- Or from MySQL CLI:
--   SOURCE 00_run_all.sql;
--
-- IMPORTANT:
-- 1. Ensure the source database 'tbcmangos' exists and has vmangos data
-- 2. Ensure the target databases 'world' and 'hotfixes' exist
-- 3. Run this against the MySQL server where these databases are hosted
-- 4. The script uses REPLACE INTO for idempotent re-runs where possible
-- 5. Some steps use DELETE + INSERT for a clean migration
--
-- DATABASE CONNECTIONS (from database.py):
--   tri_world  -> world
--   tri_hotfix -> hotfixes
--   vm_world   -> tbcmangos
-- =============================================================================

-- Set session variables for performance
SET SESSION foreign_key_checks = 0;
SET SESSION unique_checks = 0;
SET SESSION sql_mode = '';

-- Include all migration steps
SOURCE 01_misc.sql;
SOURCE 02_events.sql;
SOURCE 03_area.sql;
SOURCE 04_battleground.sql;
SOURCE 05_broadcast.sql;
SOURCE 06_gossip.sql;
SOURCE 07_graveyard.sql;
SOURCE 08_item.sql;
SOURCE 09_loot.sql;
SOURCE 10_npc.sql;
SOURCE 11_player.sql;
SOURCE 12_quest.sql;
SOURCE 13_spell.sql;
SOURCE 14_trainer.sql;
SOURCE 15_transport.sql;
SOURCE 16_creature_template.sql;
SOURCE 17_creature_entry.sql;
SOURCE 18_gameobject.sql;
SOURCE 19_pool.sql;
SOURCE 20_playercreateinfo.sql;
SOURCE 21_player_racestats.sql;
SOURCE 22_race_unlock_requirement.sql;
SOURCE 23_class_expansion_requirement.sql;
SOURCE 24_creature_classlevelstats.sql;
SOURCE 25_trinity_string.sql;

-- Re-enable checks
SET SESSION foreign_key_checks = 1;
SET SESSION unique_checks = 1;

SELECT 'Migration complete!' AS status;
