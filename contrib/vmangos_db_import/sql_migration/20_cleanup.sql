-- =============================================================================
-- 20_cleanup.sql
-- Equivalent to: importer/cleanup.py -> Clean()
-- Cleans modern/obsolete data from Trinity databases
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- Clean battle pets
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`battle_pet_breeds`;
DELETE FROM `world`.`battle_pet_quality`;

-- -----------------------------------------------------------------------------
-- Clean garrison data
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`garrison_follower_class_spec_abilities`;
DELETE FROM `world`.`garrison_plot_finalize_info`;

-- -----------------------------------------------------------------------------
-- Clean world states (remove those that only reference maps > MaxMapId=533)
-- The Python splits the map list by comma and checks each map
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`world_state`
WHERE `MapId` > 533 OR (`MapId` IS NULL AND `AreaId` > 533);

-- NOTE: If your world_state table uses a different column structure (e.g., a
-- single map field or comma-separated list), adjust the above query accordingly.
-- The Python logic: split map list by comma, if ALL maps > 533, delete.

-- -----------------------------------------------------------------------------
-- Clean vehicle data
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`vehicle_accessory`;
DELETE FROM `world`.`vehicle_seat_addon`;
DELETE FROM `world`.`vehicle_template`;
DELETE FROM `world`.`vehicle_template_accessory`;

-- -----------------------------------------------------------------------------
-- Clean disables (spells/quests not in vmangos)
-- The Python deletes disables for spells/quests that don't exist in vmangos
-- -----------------------------------------------------------------------------
DELETE d FROM `world`.`disables` d
WHERE d.`sourceType` = 0 AND d.`entry` NOT IN (
    SELECT `entry` FROM `tbcmangos`.`spell_template`
);

DELETE d FROM `world`.`disables` d
WHERE d.`sourceType` = 1 AND d.`entry` NOT IN (
    SELECT `entry` FROM `tbcmangos`.`quest_template`
);

-- -----------------------------------------------------------------------------
-- Clean game_tele (remove teleports to maps > MaxMapId)
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`game_tele` WHERE `map` > 533;

-- -----------------------------------------------------------------------------
-- Clean access_requirement (remove for maps > MaxMapId)
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`access_requirement` WHERE `mapId` > 533;

-- -----------------------------------------------------------------------------
-- Clean achievements
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`achievement_dbc`;
DELETE FROM `world`.`achievement_reward`;
DELETE FROM `world`.`achievement_reward_locale`;
DELETE FROM `world`.`achievement_scripts`;

-- -----------------------------------------------------------------------------
-- Clean conversations
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`conversation_actors`;
DELETE FROM `world`.`conversation_line_template`;
DELETE FROM `world`.`conversation_template`;
