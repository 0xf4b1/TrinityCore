-- =============================================================================
-- 17_creature_entry.sql
-- Equivalent to: importer/creature.py -> import_entries_vmangos()
-- Imports: creature (spawn entries), creature_equip_template, game_event_creature
--
-- IMPORTANT: The Python importer does a row-by-row migration with GUID preservation
-- and position matching. For a fresh Trinity DB import, we can simplify by:
-- 1. Clearing existing creature data
-- 2. Inserting directly from vmangos with the same GUIDs
-- 3. Updating spawnDifficulties based on map type
--
-- NOTE: This assumes you're importing into a fresh/empty Trinity creature table.
-- If you need to preserve existing Trinity creature data, use the Python importer.
-- =============================================================================

USE `world`;


-- Clear existing creature data
DELETE FROM `world`.`game_event_creature`;
DELETE FROM `world`.`creature_equip_template`;
DELETE FROM `world`.`creature`;
DELETE FROM `world`.`creature_addon`;
DELETE FROM `world`.`creature_formations`;

-- -----------------------------------------------------------------------------
-- creature (from vmangos.creature)
-- Maps: guid -> guid, id -> id, map -> map, position_x/y/z, orientation,
--       spawntimesecsmin -> spawntimesecs, spawndist -> wander_distance,
--       MovementType -> MovementType
-- Adds: phaseId=0, modelid=0, equipment_id=0 (set below), VerifiedBuild=40618
-- -----------------------------------------------------------------------------
INSERT INTO `world`.`creature`
    (`guid`, `id`, `map`, `spawnDifficulties`, `phaseId`, `modelid`,
     `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`,
     `spawntimesecs`, `wander_distance`, `MovementType`, `VerifiedBuild`)
SELECT
    c.`guid`, c.`id`, c.`map`, '0', 0, 0,
    0,  -- equipment_id will be updated below
    c.`position_x`, c.`position_y`, c.`position_z`, c.`orientation`,
    c.`spawntimesecsmin`, COALESCE(c.`spawndist`, 0),
    COALESCE(c.`MovementType`, 0),
    40618
FROM `tbcmangos`.`creature` c;

-- -----------------------------------------------------------------------------
-- creature_equip_template (from vmangos.creature_equip_template)
-- vmangos stores equipment in creature_template.EquipmentTemplateId
-- (creature_addon doesn't have equipment_id in vmangos)
-- -----------------------------------------------------------------------------
INSERT IGNORE INTO `world`.`creature_equip_template`
    (`CreatureID`, `ID`, `ItemID1`, `AppearanceModID1`, `ItemVisual1`,
     `ItemID2`, `AppearanceModID2`, `ItemVisual2`,
     `ItemID3`, `AppearanceModID3`, `ItemVisual3`, `VerifiedBuild`)
SELECT DISTINCT
    ct.`EquipmentTemplateId`, ct.`EquipmentTemplateId`,
    ce.`equipentry1`, 0, 0,
    ce.`equipentry2`, 0, 0,
    ce.`equipentry3`, 0, 0,
    40618
FROM `tbcmangos`.`creature_template` ct
INNER JOIN `tbcmangos`.`creature_equip_template` ce ON ce.`entry` = ct.`EquipmentTemplateId`
WHERE ct.`EquipmentTemplateId` > 0;

-- Update creature equipment_id references from creature_template
UPDATE `world`.`creature` tri
INNER JOIN `tbcmangos`.`creature_template` ct ON tri.`id` = ct.`Entry`
SET tri.`equipment_id` = ct.`EquipmentTemplateId`
WHERE ct.`EquipmentTemplateId` > 0;

-- -----------------------------------------------------------------------------
-- game_event_creature (from vmangos.game_event_creature)
-- Maps: event -> eventEntry, guid -> guid
-- Only imports events in range -128 to 127
-- -----------------------------------------------------------------------------
INSERT INTO `world`.`game_event_creature`
    (`eventEntry`, `guid`)
SELECT `event`, `guid`
FROM `tbcmangos`.`game_event_creature`
WHERE `event` >= -128 AND `event` <= 127;

-- -----------------------------------------------------------------------------
-- Update spawnDifficulties based on map type
-- Normal maps: 0, Dungeon maps: 1, Raid20 maps: 148, Raid40 maps: 9
-- -----------------------------------------------------------------------------
UPDATE `world`.`creature` SET `spawnDifficulties` = '0', `VerifiedBuild` = 40618
WHERE `map` IN (0, 1, 25, 35, 37, 42, 369, 449, 450, 451);

UPDATE `world`.`creature` SET `spawnDifficulties` = '1', `VerifiedBuild` = 40618
WHERE `map` IN (13, 29, 33, 34, 36, 43, 44, 47, 48, 70, 90, 109, 129, 189, 209, 229, 230, 269, 289, 329, 349, 389, 429);

UPDATE `world`.`creature` SET `spawnDifficulties` = '148', `VerifiedBuild` = 40618
WHERE `map` IN (169, 309, 509, 531);

UPDATE `world`.`creature` SET `spawnDifficulties` = '9', `VerifiedBuild` = 40618
WHERE `map` IN (169, 249, 409, 469, 531, 533);
