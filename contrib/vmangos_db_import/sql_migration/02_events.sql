-- =============================================================================
-- 02_events.sql
-- Equivalent to: importer/event.py -> Import()
-- Imports: game_event, game_event_seasonal_questrelation
-- =============================================================================

USE `world`;

-- Clear existing event data (same as Python)
DELETE FROM `world`.`game_event`;
DELETE FROM `world`.`game_event_arena_seasons`;
DELETE FROM `world`.`game_event_battleground_holiday`;
DELETE FROM `world`.`game_event_condition`;
DELETE FROM `world`.`game_event_creature`;
DELETE FROM `world`.`game_event_creature_quest`;
DELETE FROM `world`.`game_event_gameobject`;
DELETE FROM `world`.`game_event_model_equip`;
DELETE FROM `world`.`game_event_npcflag`;
DELETE FROM `world`.`game_event_npc_vendor`;
DELETE FROM `world`.`game_event_pool`;
DELETE FROM `world`.`game_event_prerequisite`;
DELETE FROM `world`.`game_event_quest_condition`;
DELETE FROM `world`.`game_event_seasonal_questrelation`;

-- -----------------------------------------------------------------------------
-- game_event (from vmangos.game_event joined with game_event_time)
-- Only imports events with entry <= 255
-- Clamps timestamps between 1970-01-02 and 2038-01-18
-- -----------------------------------------------------------------------------
INSERT INTO `world`.`game_event`
    (`eventEntry`, `start_time`, `end_time`, `occurence`, `length`,
     `holiday`, `holidayStage`, `description`, `world_event`, `announce`)
SELECT
    ge.`entry`,
    GREATEST(LEAST(et.`start_time`, '2038-01-18 00:00:00'), '1970-01-02 00:00:00'),
    GREATEST(LEAST(et.`end_time`, '2038-01-18 00:00:00'), '1970-01-02 00:00:00'),
    ge.`occurence`,
    ge.`length`,
    ge.`holiday`,
    0,
    ge.`description`,
    0,
    2
FROM `tbcmangos`.`game_event` ge
INNER JOIN `tbcmangos`.`game_event_time` et ON ge.`entry` = et.`entry`
WHERE ge.`entry` <= 255;

-- -----------------------------------------------------------------------------
-- game_event_seasonal_questrelation (from vmangos.game_event_quest)
-- Maps: quest -> questId, event -> eventEntry
-- -----------------------------------------------------------------------------
INSERT INTO `world`.`game_event_seasonal_questrelation`
    (`questId`, `eventEntry`)
SELECT `quest`, `event`
FROM `tbcmangos`.`game_event_quest`;
