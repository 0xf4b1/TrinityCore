-- =============================================================================
-- 13_spell.sql
-- Equivalent to: importer/spell.py -> Import()
-- Imports: spell_target_position, spell_group, spell_threat, spell_ranks
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- spell_target_position (from vmangos.spell_target_position)
-- Maps: id -> ID, target_map -> MapID, target_position_x/y/z -> PositionX/Y/Z
-- Adds: EffectIndex = 0
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`spell_target_position`
    (`ID`, `EffectIndex`, `MapID`, `PositionX`, `PositionY`, `PositionZ`)
SELECT
    `id`, 0, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`
FROM `tbcmangos`.`spell_target_position`;

-- -----------------------------------------------------------------------------
-- spell_group (from vmangos.spell_group_spell)
-- Maps: Id -> id, SpellId -> spell_id
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`spell_group`
    (`id`, `spell_id`)
SELECT `Id`, `SpellId`
FROM `tbcmangos`.`spell_group_spell`;

-- -----------------------------------------------------------------------------
-- spell_threat (from vmangos.spell_threat)
-- Maps: entry -> entry, Threat -> flatMod, multiplier -> pctMod, ap_bonus -> apPctMod
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`spell_threat`
    (`entry`, `flatMod`, `pctMod`, `apPctMod`)
SELECT
    `entry`, `Threat`, `multiplier`, `ap_bonus`
FROM `tbcmangos`.`spell_threat`;

-- -----------------------------------------------------------------------------
-- spell_ranks (from vmangos.spell_chain)
-- Maps: first_spell -> first_spell_id, rank -> rank, spell_id -> spell_id
-- The Python deletes existing entries first to avoid duplicate key issues
-- -----------------------------------------------------------------------------
-- Use REPLACE to handle both existing rows and duplicates in source data
REPLACE INTO `spell_ranks`
    (`first_spell_id`, `rank`, `spell_id`)
SELECT `first_spell`, `rank`, `spell_id`
FROM `tbcmangos`.`spell_chain`;
