-- =============================================================================
-- 09_loot.sql
-- Equivalent to: importer/loot.py -> Import()
-- Imports: all loot template tables
-- =============================================================================

USE `world`;


-- Clear obsolete loot tables
DELETE FROM `world`.`milling_loot_template`;
DELETE FROM `world`.`prospecting_loot_template`;
DELETE FROM `world`.`spell_loot_template`;

-- -----------------------------------------------------------------------------
-- creature_loot_template
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`creature_loot_template`;

INSERT INTO `world`.`creature_loot_template`
    (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`,
     `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT
    `entry`,
    `item`,
    IF(`mincountOrRef` < 0, -`mincountOrRef`, 0),
    ABS(`ChanceOrQuestChance`),
    `ChanceOrQuestChance` < 0,
    0x1,
    `groupid`,
    IF(`mincountOrRef` > 0, `mincountOrRef`, 1),
    `maxcount`,
    NULL
FROM `tbcmangos`.`creature_loot_template`;

-- -----------------------------------------------------------------------------
-- disenchant_loot_template
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`disenchant_loot_template`;

INSERT INTO `world`.`disenchant_loot_template`
    (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`,
     `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT
    `entry`,
    `item`,
    IF(`mincountOrRef` < 0, -`mincountOrRef`, 0),
    ABS(`ChanceOrQuestChance`),
    `ChanceOrQuestChance` < 0,
    0x1,
    `groupid`,
    IF(`mincountOrRef` > 0, `mincountOrRef`, 1),
    `maxcount`,
    NULL
FROM `tbcmangos`.`disenchant_loot_template`;

-- -----------------------------------------------------------------------------
-- fishing_loot_template
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`fishing_loot_template`;

INSERT INTO `world`.`fishing_loot_template`
    (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`,
     `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT
    `entry`,
    `item`,
    IF(`mincountOrRef` < 0, -`mincountOrRef`, 0),
    ABS(`ChanceOrQuestChance`),
    `ChanceOrQuestChance` < 0,
    0x1,
    `groupid`,
    IF(`mincountOrRef` > 0, `mincountOrRef`, 1),
    `maxcount`,
    NULL
FROM `tbcmangos`.`fishing_loot_template`;

-- -----------------------------------------------------------------------------
-- gameobject_loot_template
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`gameobject_loot_template`;

INSERT INTO `world`.`gameobject_loot_template`
    (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`,
     `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT
    `entry`,
    `item`,
    IF(`mincountOrRef` < 0, -`mincountOrRef`, 0),
    ABS(`ChanceOrQuestChance`),
    `ChanceOrQuestChance` < 0,
    0x1,
    `groupid`,
    IF(`mincountOrRef` > 0, `mincountOrRef`, 1),
    `maxcount`,
    NULL
FROM `tbcmangos`.`gameobject_loot_template`;

-- -----------------------------------------------------------------------------
-- item_loot_template
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`item_loot_template`;

INSERT INTO `world`.`item_loot_template`
    (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`,
     `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT
    `entry`,
    `item`,
    IF(`mincountOrRef` < 0, -`mincountOrRef`, 0),
    ABS(`ChanceOrQuestChance`),
    `ChanceOrQuestChance` < 0,
    0x1,
    `groupid`,
    IF(`mincountOrRef` > 0, `mincountOrRef`, 1),
    `maxcount`,
    NULL
FROM `tbcmangos`.`item_loot_template`;

-- -----------------------------------------------------------------------------
-- mail_loot_template
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`mail_loot_template`;

INSERT INTO `world`.`mail_loot_template`
    (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`,
     `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT
    `entry`,
    `item`,
    IF(`mincountOrRef` < 0, -`mincountOrRef`, 0),
    ABS(`ChanceOrQuestChance`),
    `ChanceOrQuestChance` < 0,
    0x1,
    `groupid`,
    IF(`mincountOrRef` > 0, `mincountOrRef`, 1),
    `maxcount`,
    NULL
FROM `tbcmangos`.`mail_loot_template`;

-- -----------------------------------------------------------------------------
-- pickpocketing_loot_template
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`pickpocketing_loot_template`;

INSERT INTO `world`.`pickpocketing_loot_template`
    (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`,
     `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT
    `entry`,
    `item`,
    IF(`mincountOrRef` < 0, -`mincountOrRef`, 0),
    ABS(`ChanceOrQuestChance`),
    `ChanceOrQuestChance` < 0,
    0x1,
    `groupid`,
    IF(`mincountOrRef` > 0, `mincountOrRef`, 1),
    `maxcount`,
    NULL
FROM `tbcmangos`.`pickpocketing_loot_template`;

-- -----------------------------------------------------------------------------
-- reference_loot_template
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`reference_loot_template`;

INSERT INTO `world`.`reference_loot_template`
    (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`,
     `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT
    `entry`,
    `item`,
    IF(`mincountOrRef` < 0, -`mincountOrRef`, 0),
    ABS(`ChanceOrQuestChance`),
    `ChanceOrQuestChance` < 0,
    0x1,
    `groupid`,
    IF(`mincountOrRef` > 0, `mincountOrRef`, 1),
    `maxcount`,
    NULL
FROM `tbcmangos`.`reference_loot_template`;

-- -----------------------------------------------------------------------------
-- skinning_loot_template
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`skinning_loot_template`;

INSERT INTO `world`.`skinning_loot_template`
    (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`,
     `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT
    `entry`,
    `item`,
    IF(`mincountOrRef` < 0, -`mincountOrRef`, 0),
    ABS(`ChanceOrQuestChance`),
    `ChanceOrQuestChance` < 0,
    0x1,
    `groupid`,
    IF(`mincountOrRef` > 0, `mincountOrRef`, 1),
    `maxcount`,
    NULL
FROM `tbcmangos`.`skinning_loot_template`;
