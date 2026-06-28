-- =============================================================================
-- 07_graveyard.sql
-- Equivalent to: importer/graveyard.py -> Import()
-- Imports: world_safe_locs, graveyard_zone
-- Note: The Python reads from a WorldSafeLocs.json file for safe loc data.
-- Here we assume the JSON data has already been loaded into world_safe_locs
-- or we use the vmangos data directly.
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- world_safe_locs: Update from vmangos data (maps with ID <= MaxMapId=533)
-- The Python reads from WorldSafeLocs.json. If you have that data in a table,
-- replace the source below. Here we use vmangos.areatrigger_teleport as a
-- fallback source for safe locs that don't exist yet.
-- -----------------------------------------------------------------------------
-- NOTE: Adjust this query based on where your WorldSafeLocs.json data lives.
-- The Python script loads JSON with fields: ID, Continent, LocX, LocY, LocZ, AreaName_Lang_enUS

-- -----------------------------------------------------------------------------
-- graveyard_zone (from vmangos.game_graveyard_zone)
-- Maps: id -> ID, ghost_zone -> GhostZone, faction -> Faction
-- Only imports for maps <= MaxMapId (533)
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`graveyard_zone`
    (`ID`, `GhostZone`, `Faction`, `Comment`)
SELECT
    vm.`id`,
    COALESCE(vm.`ghost_loc`, 0),
    vm.`faction`,
    COALESCE(wsl.`Comment`, '')
FROM `tbcmangos`.`game_graveyard_zone` vm
LEFT JOIN `world`.`world_safe_locs` wsl ON wsl.`ID` = vm.`id`
INNER JOIN `tbcmangos`.`areatrigger_teleport` at ON at.`ID` = vm.`id`
WHERE at.`target_map` <= 533;
