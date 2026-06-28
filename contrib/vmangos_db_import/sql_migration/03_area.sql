-- =============================================================================
-- 03_area.sql
-- Equivalent to: importer/area.py -> Import()
-- Imports: areatrigger_tavern, areatrigger_teleport, world_safe_locs
-- Cleans: instance_template
-- =============================================================================

USE `world`;

-- -----------------------------------------------------------------------------
-- areatrigger_tavern: Remove taverns that don't exist in VMangos
-- (The Python iterates Trinity rows and deletes those not found in vmangos)
-- -----------------------------------------------------------------------------
DELETE tri FROM `world`.`areatrigger_tavern` AS tri
WHERE NOT EXISTS (
    SELECT 1 FROM `tbcmangos`.`areatrigger_tavern` AS vm WHERE vm.`id` = tri.`id`
);

-- -----------------------------------------------------------------------------
-- areatrigger_teleport & world_safe_locs
-- The Python logic:
-- 1. For each Trinity teleport, if it exists in vmangos, DELETE it (will be re-added)
-- 2. For each Trinity teleport NOT in vmangos, update its world_safe_locs data
--    (Note: the Python has a bug here - it uses vm_row which is None in this branch)
-- 3. For each vmangos teleport NOT in Trinity, INSERT new world_safe_locs + teleport
--
-- Since we're importing into a fresh Trinity DB, we can simplify:
-- Delete all existing teleports and re-insert from vmangos.
-- -----------------------------------------------------------------------------

-- Ensure auto-increment is set on world_safe_locs
ALTER TABLE `world`.`world_safe_locs` MODIFY `ID` INT UNSIGNED AUTO_INCREMENT;

-- Remove existing teleports and their associated safe locs
-- First, get the safe loc IDs linked to existing teleports, then delete both
DELETE FROM `world`.`world_safe_locs`
WHERE `ID` IN (
    SELECT `PortLocID` FROM `world`.`areatrigger_teleport`
    WHERE `PortLocID` IS NOT NULL
);

DELETE FROM `world`.`areatrigger_teleport`;

-- Insert world_safe_locs from vmangos areatrigger_teleport
-- Use REPLACE to handle any remaining conflicts with existing safe locs
REPLACE INTO `world`.`world_safe_locs`
    (`ID`, `MapID`, `LocX`, `LocY`, `LocZ`, `Facing`, `Comment`)
SELECT
    `ID`,
    `target_map`,
    `target_position_x`,
    `target_position_y`,
    `target_position_z`,
    `target_orientation`,
    `name`
FROM `tbcmangos`.`areatrigger_teleport`;

-- Now insert the teleports, linking to the safe locs by matching the ID
-- (we preserved the ID from vmangos in both tables)
REPLACE INTO `world`.`areatrigger_teleport`
    (`ID`, `PortLocID`, `Name`)
SELECT
    vm.`ID`,
    vm.`ID`,
    vm.`name`
FROM `tbcmangos`.`areatrigger_teleport` vm;

-- -----------------------------------------------------------------------------
-- instance_template: Remove instances for maps beyond MaxMapId (533)
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`instance_template`
WHERE `map` > 533;
