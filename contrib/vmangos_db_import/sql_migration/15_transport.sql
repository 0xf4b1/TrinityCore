-- =============================================================================
-- 15_transport.sql
-- Equivalent to: importer/transport.py -> Import()
-- Imports: transports, gameobject_template (transport entries)
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- transports (from vmangos.transports)
-- Maps: entry -> entry, name -> name
-- Adds: phaseUseFlags=0, phaseid=0, phasegroup=0, ScriptName=''
-- GUID is auto-assigned starting from 1
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`transports`;

INSERT INTO `world`.`transports`
    (`guid`, `entry`, `name`, `phaseUseFlags`, `phaseid`, `phasegroup`, `ScriptName`)
SELECT
    @row := @row + 1,
    `entry`, `name`, 0, 0, 0, ''
FROM `tbcmangos`.`transports`, (SELECT @row := 0) r;

-- -----------------------------------------------------------------------------
-- gameobject_template: Update transport entries from vmangos
-- Maps: type, displayId, size, data0-6
-- -----------------------------------------------------------------------------
UPDATE `world`.`gameobject_template` tri
INNER JOIN `tbcmangos`.`gameobject_template` vm ON tri.`entry` = vm.`entry`
INNER JOIN `tbcmangos`.`transports` t ON t.`entry` = vm.`entry`
SET
    tri.`type` = vm.`type`,
    tri.`displayId` = vm.`displayId`,
    tri.`size` = vm.`size`,
    tri.`Data0` = vm.`data0`,
    tri.`Data1` = vm.`data1`,
    tri.`Data2` = vm.`data2`,
    tri.`Data3` = vm.`data3`,
    tri.`Data4` = vm.`data4`,
    tri.`Data5` = vm.`data5`,
    tri.`Data6` = vm.`data6`;
