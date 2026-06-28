-- =============================================================================
-- 18_gameobject.sql
-- Equivalent to: importer/gameobject.py -> Import()
-- Imports: gameobject_template, gameobject_template_addon, gameobject (entries),
--          game_event_gameobject
--
-- IMPORTANT: The Python assigns new GUIDs to gameobject entries starting from
-- MAX(guid)+1. For a fresh Trinity DB import, we preserve the original GUIDs.
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- gameobject_template (from vmangos.gameobject_template)
-- Maps: entry -> entry, type -> type, displayId -> displayId, name -> name,
--       size -> size, data0-23 -> Data0-23 (with int32 conversion)
-- Adds: ContentTuningId=0, VerifiedBuild=40618
-- Special: For chest (type 3), ensures data5 >= data4
--          For fishing hole (type 25), ensures data3 >= data2
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`gameobject_template`
    (`entry`, `type`, `displayId`, `name`, `size`, `ContentTuningId`,
     `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`,
     `Data8`, `Data9`, `Data10`, `Data11`, `Data12`, `Data13`, `Data14`, `Data15`,
     `Data16`, `Data17`, `Data18`, `Data19`, `Data20`, `Data21`, `Data22`, `Data23`,
     `VerifiedBuild`)
SELECT
    `entry`, `type`, `displayId`, `name`, COALESCE(`size`, 1.0), 0,
    -- uint32 to int32 conversion: if value > 2147483647, subtract 4294967296
    IF(`data0` > 2147483647, `data0` - 4294967296, `data0`),
    IF(`data1` > 2147483647, `data1` - 4294967296, `data1`),
    IF(`data2` > 2147483647, `data2` - 4294967296, `data2`),
    IF(`data3` > 2147483647, `data3` - 4294967296, `data3`),
    IF(`data4` > 2147483647, `data4` - 4294967296, `data4`),
    IF(`data5` > 2147483647, `data5` - 4294967296, `data5`),
    IF(`data6` > 2147483647, `data6` - 4294967296, `data6`),
    IF(`data7` > 2147483647, `data7` - 4294967296, `data7`),
    IF(`data8` > 2147483647, `data8` - 4294967296, `data8`),
    IF(`data9` > 2147483647, `data9` - 4294967296, `data9`),
    IF(`data10` > 2147483647, `data10` - 4294967296, `data10`),
    IF(`data11` > 2147483647, `data11` - 4294967296, `data11`),
    IF(`data12` > 2147483647, `data12` - 4294967296, `data12`),
    IF(`data13` > 2147483647, `data13` - 4294967296, `data13`),
    IF(`data14` > 2147483647, `data14` - 4294967296, `data14`),
    IF(`data15` > 2147483647, `data15` - 4294967296, `data15`),
    IF(`data16` > 2147483647, `data16` - 4294967296, `data16`),
    IF(`data17` > 2147483647, `data17` - 4294967296, `data17`),
    IF(`data18` > 2147483647, `data18` - 4294967296, `data18`),
    IF(`data19` > 2147483647, `data19` - 4294967296, `data19`),
    IF(`data20` > 2147483647, `data20` - 4294967296, `data20`),
    IF(`data21` > 2147483647, `data21` - 4294967296, `data21`),
    IF(`data22` > 2147483647, `data22` - 4294967296, `data22`),
    IF(`data23` > 2147483647, `data23` - 4294967296, `data23`),
    40618
FROM `tbcmangos`.`gameobject_template`;

-- Fix chest data: ensure data5 >= data4 for type 3 (chest)
UPDATE `world`.`gameobject_template`
SET `Data5` = GREATEST(`Data4`, `Data5`)
WHERE `type` = 3;

-- Fix fishing hole data: ensure data3 >= data2 for type 25 (fishing hole)
UPDATE `world`.`gameobject_template`
SET `Data3` = GREATEST(`Data2`, `Data3`)
WHERE `type` = 25;

-- -----------------------------------------------------------------------------
-- gameobject_template_addon (from vmangos.gameobject_template)
-- Maps: entry -> entry, faction -> faction, flags -> flags,
--       mingold -> mingold, maxgold -> maxgold
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`gameobject_template_addon`
    (`entry`, `faction`, `flags`, `mingold`, `maxgold`)
SELECT
    `entry`, COALESCE(`faction`, 0), COALESCE(`flags`, 0),
    COALESCE(`mingold`, 0), COALESCE(`maxgold`, 0)
FROM `tbcmangos`.`gameobject_template`;

-- -----------------------------------------------------------------------------
-- gameobject entries (from vmangos.gameobject)
-- Maps: guid -> guid, id -> id, map -> map, position_x/y/z, orientation,
--       rotation0-3, spawntimesecsmin -> spawntimesecs, animprogress, state
-- Adds: spawnDifficulties='0', PhaseId=0, VerifiedBuild=40618
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`game_event_gameobject`;
DELETE FROM `world`.`gameobject`;
DELETE FROM `world`.`gameobject_addon`;

INSERT INTO `world`.`gameobject`
    (`guid`, `id`, `map`, `spawnDifficulties`, `PhaseId`,
     `position_x`, `position_y`, `position_z`, `orientation`,
     `rotation0`, `rotation1`, `rotation2`, `rotation3`,
     `spawntimesecs`, `VerifiedBuild`)
SELECT
    `guid`, `id`, `map`, '0', 0,
    `position_x`, `position_y`, `position_z`, `orientation`,
    COALESCE(`rotation0`, 0), COALESCE(`rotation1`, 0),
    COALESCE(`rotation2`, 0), COALESCE(`rotation3`, 0),
    COALESCE(`spawntimesecsmin`, 300),
    40618
FROM `tbcmangos`.`gameobject`;

-- -----------------------------------------------------------------------------
-- game_event_gameobject (from vmangos.game_event_gameobject)
-- Maps: event -> eventEntry, guid -> guid
-- Only imports events in range -128 to 127
-- -----------------------------------------------------------------------------
INSERT INTO `world`.`game_event_gameobject`
    (`eventEntry`, `guid`)
SELECT `event`, `guid`
FROM `tbcmangos`.`game_event_gameobject`
WHERE `event` >= -128 AND `event` <= 127;

-- -----------------------------------------------------------------------------
-- Update spawnDifficulties based on map type
-- -----------------------------------------------------------------------------
UPDATE `world`.`gameobject` SET `spawnDifficulties` = '0', `VerifiedBuild` = 40618
WHERE `map` IN (0, 1, 25, 35, 37, 42, 369, 449, 450, 451);

UPDATE `world`.`gameobject` SET `spawnDifficulties` = '1', `VerifiedBuild` = 40618
WHERE `map` IN (13, 29, 33, 34, 36, 43, 44, 47, 48, 70, 90, 109, 129, 189, 209, 229, 230, 269, 289, 329, 349, 389, 429);

UPDATE `world`.`gameobject` SET `spawnDifficulties` = '148', `VerifiedBuild` = 40618
WHERE `map` IN (169, 309, 509, 531);

UPDATE `world`.`gameobject` SET `spawnDifficulties` = '9', `VerifiedBuild` = 40618
WHERE `map` IN (169, 249, 409, 469, 531, 533);
