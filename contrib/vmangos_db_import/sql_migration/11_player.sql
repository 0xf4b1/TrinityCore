-- =============================================================================
-- 11_player.sql
-- Equivalent to: importer/player.py -> Import()
-- Imports: player_xp_for_level, exploration_basexp, playercreateinfo,
--          playercreateinfo_action, player_classlevelstats
-- Cleans: class_expansion_requirement, race_unlock_requirement,
--         playercreateinfo, playercreateinfo_cast_spell
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- Clean class_expansion_requirement: only keep valid class/race combos
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`class_expansion_requirement`
WHERE `ClassID` NOT IN (1,2,3,4,5,7,8,9,11)
   OR `RaceID` NOT IN (1,2,3,4,5,6,7,8,9);

-- -----------------------------------------------------------------------------
-- Clean race_unlock_requirement: only keep valid races
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`race_unlock_requirement`
WHERE `raceID` NOT IN (1,2,3,4,5,6,7,8,9);

-- -----------------------------------------------------------------------------
-- Clean playercreateinfo: only keep valid class/race combos
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`playercreateinfo`
WHERE `class` NOT IN (1,2,3,4,5,7,8,9,11)
   OR `race` NOT IN (1,2,3,4,5,6,7,8,9);

DELETE FROM `world`.`playercreateinfo_action`
WHERE `class` NOT IN (1,2,3,4,5,7,8,9,11)
   OR `race` NOT IN (1,2,3,4,5,6,7,8,9);

-- -----------------------------------------------------------------------------
-- player_xp_for_level (from vmangos.player_xp_for_level)
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`player_xp_for_level`;

INSERT INTO `world`.`player_xp_for_level` (`Level`, `Experience`)
SELECT `lvl`, `xp_for_next_level`
FROM `tbcmangos`.`player_xp_for_level`;

-- -----------------------------------------------------------------------------
-- exploration_basexp (from vmangos.exploration_basexp)
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`exploration_basexp`;

INSERT INTO `world`.`exploration_basexp` (`level`, `basexp`)
SELECT `level`, `basexp`
FROM `tbcmangos`.`exploration_basexp`;

-- -----------------------------------------------------------------------------
-- playercreateinfo: Update positions from vmangos
-- Maps: map -> map, position_x/y/z, orientation, race, class
-- -----------------------------------------------------------------------------
UPDATE `world`.`playercreateinfo` tri
INNER JOIN `tbcmangos`.`playercreateinfo` vm
    ON tri.`race` = vm.`race` AND tri.`class` = vm.`class`
SET
    tri.`map` = vm.`map`,
    tri.`position_x` = vm.`position_x`,
    tri.`position_y` = vm.`position_y`,
    tri.`position_z` = vm.`position_z`,
    tri.`orientation` = vm.`orientation`;

-- -----------------------------------------------------------------------------
-- playercreateinfo_action: Replace actions from vmangos
-- The Python deletes per race/class combo, then re-inserts
-- -----------------------------------------------------------------------------
-- Delete existing actions for valid race/class combos
DELETE FROM `world`.`playercreateinfo_action`
WHERE (`race`, `class`) IN (
    SELECT `race`, `class` FROM `tbcmangos`.`playercreateinfo_action`
);

-- Insert from vmangos
INSERT INTO `world`.`playercreateinfo_action`
    (`race`, `class`, `button`, `action`, `type`)
SELECT `race`, `class`, `button`, `action`, `type`
FROM `tbcmangos`.`playercreateinfo_action`;

-- -----------------------------------------------------------------------------
-- playercreateinfo_cast_spell: cleared
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`playercreateinfo_cast_spell`;

-- -----------------------------------------------------------------------------
-- player_classlevelstats: Import from vmangos.player_levelstats
-- Maps: race, class, level, str, agi, sta, inte, spi
-- Updates existing or inserts new
-- Also updates basehp/basemana from vmangos.player_classlevelstats
-- -----------------------------------------------------------------------------
INSERT INTO `world`.`player_classlevelstats`
    (`race`, `class`, `level`, `str`, `agi`, `sta`, `inte`, `spi`, `basehp`, `basemana`, `VerifiedBuild`)
SELECT
    `race`, `class`, `level`, `str`, `agi`, `sta`, `inte`, `spi`, 0, 0, 40618
FROM `tbcmangos`.`player_levelstats`
ON DUPLICATE KEY UPDATE
    `str` = VALUES(`str`),
    `agi` = VALUES(`agi`),
    `sta` = VALUES(`sta`),
    `inte` = VALUES(`inte`),
    `spi` = VALUES(`spi`),
    `VerifiedBuild` = 40618;

-- Update basehp and basemana from vmangos.player_classlevelstats
UPDATE `world`.`player_classlevelstats` tri
INNER JOIN `tbcmangos`.`player_classlevelstats` vm
    ON tri.`class` = vm.`class` AND tri.`level` = vm.`level`
SET
    tri.`basehp` = vm.`basehp`,
    tri.`basemana` = vm.`basemana`;
