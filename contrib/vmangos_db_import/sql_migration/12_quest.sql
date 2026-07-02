-- =============================================================================
-- 12_quest.sql
-- Equivalent to: importer/quest.py -> Import()
-- Imports: quest_template, quest_template_addon, quest_objectives,
--          quest_offer_reward, quest_request_items
-- Cleans: quest_poi, quest_poi_points, and removes modern quests (Expansion > 2)
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- Remove POI data
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`quest_poi_points`;
DELETE FROM `world`.`quest_poi`;

-- -----------------------------------------------------------------------------
-- Remove modern quests (Expansion > 2 and not VerifiedBuild 40618)
-- The Python iterates and deletes related rows in multiple tables
-- -----------------------------------------------------------------------------
DELETE qo FROM `world`.`quest_objectives` qo
INNER JOIN `world`.`quest_template` qt ON qo.`QuestID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qol FROM `world`.`quest_objectives_locale` qol
INNER JOIN `world`.`quest_template` qt ON qol.`QuestId` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qor FROM `world`.`quest_offer_reward` qor
INNER JOIN `world`.`quest_template` qt ON qor.`ID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qorl FROM `world`.`quest_offer_reward_locale` qorl
INNER JOIN `world`.`quest_template` qt ON qorl.`ID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qp FROM `world`.`quest_poi` qp
INNER JOIN `world`.`quest_template` qt ON qp.`QuestID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qpp FROM `world`.`quest_poi_points` qpp
INNER JOIN `world`.`quest_template` qt ON qpp.`QuestID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qpm FROM `world`.`quest_pool_members` qpm
INNER JOIN `world`.`quest_template` qt ON qpm.`questId` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qri FROM `world`.`quest_request_items` qri
INNER JOIN `world`.`quest_template` qt ON qri.`ID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qril FROM `world`.`quest_request_items_locale` qril
INNER JOIN `world`.`quest_template` qt ON qril.`ID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qrds FROM `world`.`quest_reward_display_spell` qrds
INNER JOIN `world`.`quest_template` qt ON qrds.`QuestID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qta FROM `world`.`quest_template_addon` qta
INNER JOIN `world`.`quest_template` qt ON qta.`ID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE qtl FROM `world`.`quest_template_locale` qtl
INNER JOIN `world`.`quest_template` qt ON qtl.`ID` = qt.`ID`
WHERE qt.`Expansion` > 2 AND qt.`VerifiedBuild` != 40618;

DELETE FROM `world`.`quest_template`
WHERE `Expansion` > 2 AND `VerifiedBuild` != 40618;

-- Clean orphaned records
DELETE FROM `world`.`quest_details` WHERE `ID` NOT IN (SELECT `ID` FROM `world`.`quest_template`);
DELETE FROM `world`.`quest_greeting` WHERE `ID` NOT IN (SELECT `ID` FROM `world`.`quest_template`);
DELETE FROM `world`.`quest_visual_effect` WHERE `ID` NOT IN (SELECT `ID` FROM `world`.`quest_objectives`);

-- -----------------------------------------------------------------------------
-- quest_template (from vmangos.quest_template)
-- Maps: entry -> ID, Method -> QuestType, QuestLevel -> QuestLevel (clamped),
--       MinLevel -> MinLevel (clamped), ZoneOrSort -> QuestSortID, Type -> QuestInfoID,
--       SuggestedPlayers -> SuggestedGroupNum, NextQuestInChain -> RewardNextQuest,
--       RewSpell -> RewardDisplaySpell1, RewSpellCast -> RewardSpell,
--       SrcItemId -> StartItem, QuestFlags -> Flags, RewItemId1-4 -> RewardItem1-4,
--       RewItemCount1-4 -> RewardAmount1-4, ReqSourceId1-4 -> ItemDrop1-4,
--       ReqSourceCount1-4 -> ItemDropQuantity1-4, RewChoiceItemId1-6 -> RewardChoiceItemID1-6,
--       RewChoiceItemCount1-6 -> RewardChoiceItemQuantity1-6,
--       PointMapId -> POIContinent, PointX -> POIx, PointY -> POIy, PointOpt -> POIPriority,
--       RewRepFaction1-5 -> RewardFactionID1-5, Title -> LogTitle, Objectives -> LogDescription,
--       Details -> QuestDescription, EndText -> AreaDescription
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`quest_template`
    (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`,
     `SuggestedGroupNum`, `RewardNextQuest`, `RewardDisplaySpell1`, `RewardSpell`,
     `StartItem`, `Flags`, `FlagsEx`, `FlagsEx2`,
     `RewardItem1`, `RewardAmount1`, `RewardItem2`, `RewardAmount2`,
     `RewardItem3`, `RewardAmount3`, `RewardItem4`, `RewardAmount4`,
     `ItemDrop1`, `ItemDropQuantity1`, `ItemDrop2`, `ItemDropQuantity2`,
     `ItemDrop3`, `ItemDropQuantity3`, `ItemDrop4`, `ItemDropQuantity4`,
     `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`,
     `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`,
     `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`,
     `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`,
     `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`,
     `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`,
     `POIContinent`, `POIx`, `POIy`, `POIPriority`,
     `RewardFactionID1`, `RewardFactionID2`, `RewardFactionID3`,
     `RewardFactionID4`, `RewardFactionID5`, `AllowableRaces`,
     `Expansion`, `LogTitle`, `LogDescription`, `QuestDescription`, `AreaDescription`,
     `VerifiedBuild`)
SELECT
    `entry`,
    `Method`,
    LEAST(127, GREATEST(-128, `QuestLevel`)),
    LEAST(127, GREATEST(-128, `MinLevel`)),
    `ZoneOrSort`,
    `Type`,
    `SuggestedPlayers`,
    `NextQuestInChain`,
    `RewSpell`,
    `RewSpellCast`,
    `SrcItemId`,
    `QuestFlags`,
    0,
    0,
    `RewItemId1`, `RewItemCount1`, `RewItemId2`, `RewItemCount2`,
    `RewItemId3`, `RewItemCount3`, `RewItemId4`, `RewItemCount4`,
    `ReqSourceId1`, `ReqSourceCount1`, `ReqSourceId2`, `ReqSourceCount2`,
    `ReqSourceId3`, `ReqSourceCount3`, `ReqSourceId4`, `ReqSourceCount4`,
    `RewChoiceItemId1`, `RewChoiceItemCount1`,
    `RewChoiceItemId2`, `RewChoiceItemCount2`,
    `RewChoiceItemId3`, `RewChoiceItemCount3`,
    `RewChoiceItemId4`, `RewChoiceItemCount4`,
    `RewChoiceItemId5`, `RewChoiceItemCount5`,
    `RewChoiceItemId6`, `RewChoiceItemCount6`,
    `PointMapId`, `PointX`, `PointY`, `PointOpt`,
    `RewRepFaction1`, `RewRepFaction2`, `RewRepFaction3`,
    `RewRepFaction4`, `RewRepFaction5`, `RequiredRaces`,
    0,
    `Title`, `Objectives`, `Details`, `EndText`,
    40618
FROM `tbcmangos`.`quest_template`;

-- Update reward faction values with conversion
-- The Python rep_value_convert maps vmangos values to TC index/override
-- This uses a mapping table approach
UPDATE `world`.`quest_template` qt
INNER JOIN `tbcmangos`.`quest_template` vm ON qt.`ID` = vm.`entry`
SET
    `RewardFactionValue1` = CASE
        WHEN vm.`RewRepValue1` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN
            CASE vm.`RewRepValue1`
                WHEN -9 THEN -5 WHEN -8 THEN -1 WHEN -7 THEN -1000 WHEN -6 THEN -750
                WHEN -5 THEN -500 WHEN -4 THEN -375 WHEN -3 THEN -250 WHEN -2 THEN -125
                WHEN -1 THEN -50 WHEN 0 THEN 0 WHEN 1 THEN 10 WHEN 2 THEN 25
                WHEN 3 THEN 50 WHEN 4 THEN 75 WHEN 5 THEN 100 WHEN 6 THEN 150
                WHEN 7 THEN 200 WHEN 8 THEN 1 WHEN 9 THEN 5
            END
        ELSE 0
    END,
    `RewardFactionOverride1` = CASE
        WHEN vm.`RewRepValue1` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN 0
        ELSE vm.`RewRepValue1` * 100
    END,
    `RewardFactionValue2` = CASE
        WHEN vm.`RewRepValue2` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN
            CASE vm.`RewRepValue2`
                WHEN -9 THEN -5 WHEN -8 THEN -1 WHEN -7 THEN -1000 WHEN -6 THEN -750
                WHEN -5 THEN -500 WHEN -4 THEN -375 WHEN -3 THEN -250 WHEN -2 THEN -125
                WHEN -1 THEN -50 WHEN 0 THEN 0 WHEN 1 THEN 10 WHEN 2 THEN 25
                WHEN 3 THEN 50 WHEN 4 THEN 75 WHEN 5 THEN 100 WHEN 6 THEN 150
                WHEN 7 THEN 200 WHEN 8 THEN 1 WHEN 9 THEN 5
            END
        ELSE 0
    END,
    `RewardFactionOverride2` = CASE
        WHEN vm.`RewRepValue2` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN 0
        ELSE vm.`RewRepValue2` * 100
    END,
    `RewardFactionValue3` = CASE
        WHEN vm.`RewRepValue3` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN
            CASE vm.`RewRepValue3`
                WHEN -9 THEN -5 WHEN -8 THEN -1 WHEN -7 THEN -1000 WHEN -6 THEN -750
                WHEN -5 THEN -500 WHEN -4 THEN -375 WHEN -3 THEN -250 WHEN -2 THEN -125
                WHEN -1 THEN -50 WHEN 0 THEN 0 WHEN 1 THEN 10 WHEN 2 THEN 25
                WHEN 3 THEN 50 WHEN 4 THEN 75 WHEN 5 THEN 100 WHEN 6 THEN 150
                WHEN 7 THEN 200 WHEN 8 THEN 1 WHEN 9 THEN 5
            END
        ELSE 0
    END,
    `RewardFactionOverride3` = CASE
        WHEN vm.`RewRepValue3` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN 0
        ELSE vm.`RewRepValue3` * 100
    END,
    `RewardFactionValue4` = CASE
        WHEN vm.`RewRepValue4` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN
            CASE vm.`RewRepValue4`
                WHEN -9 THEN -5 WHEN -8 THEN -1 WHEN -7 THEN -1000 WHEN -6 THEN -750
                WHEN -5 THEN -500 WHEN -4 THEN -375 WHEN -3 THEN -250 WHEN -2 THEN -125
                WHEN -1 THEN -50 WHEN 0 THEN 0 WHEN 1 THEN 10 WHEN 2 THEN 25
                WHEN 3 THEN 50 WHEN 4 THEN 75 WHEN 5 THEN 100 WHEN 6 THEN 150
                WHEN 7 THEN 200 WHEN 8 THEN 1 WHEN 9 THEN 5
            END
        ELSE 0
    END,
    `RewardFactionOverride4` = CASE
        WHEN vm.`RewRepValue4` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN 0
        ELSE vm.`RewRepValue4` * 100
    END,
    `RewardFactionValue5` = CASE
        WHEN vm.`RewRepValue5` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN
            CASE vm.`RewRepValue5`
                WHEN -9 THEN -5 WHEN -8 THEN -1 WHEN -7 THEN -1000 WHEN -6 THEN -750
                WHEN -5 THEN -500 WHEN -4 THEN -375 WHEN -3 THEN -250 WHEN -2 THEN -125
                WHEN -1 THEN -50 WHEN 0 THEN 0 WHEN 1 THEN 10 WHEN 2 THEN 25
                WHEN 3 THEN 50 WHEN 4 THEN 75 WHEN 5 THEN 100 WHEN 6 THEN 150
                WHEN 7 THEN 200 WHEN 8 THEN 1 WHEN 9 THEN 5
            END
        ELSE 0
    END,
    `RewardFactionOverride5` = CASE
        WHEN vm.`RewRepValue5` IN (-9,-8,-7,-6,-5,-4,-3,-2,-1,0,1,2,3,4,5,6,7,8,9) THEN 0
        ELSE vm.`RewRepValue5` * 100
    END;

-- -----------------------------------------------------------------------------
-- quest_template_addon (from vmangos.quest_template)
-- Maps: entry -> ID, MaxLevel -> MaxLevel, RequiredClasses -> AllowableClasses,
--       SrcSpell -> SourceSpellID, PrevQuestId -> PrevQuestID,
--       NextQuestId -> NextQuestID (negative becomes 0),
--       ExclusiveGroup -> ExclusiveGroup, BreadcrumbForQuestId -> BreadcrumbForQuestId,
--       RequiredSkill -> RequiredSkillID, RequiredSkillValue -> RequiredSkillPoints,
--       RequiredMinRepFaction -> RequiredMinRepFaction,
--       RequiredMaxRepFaction -> RequiredMaxRepFaction,
--       RequiredMinRepValue -> RequiredMinRepValue,
--       RequiredMaxRepValue -> RequiredMaxRepValue,
--       SrcItemCount -> ProvidedItemCount
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`quest_template_addon`
    (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`,
     `NextQuestID`, `ExclusiveGroup`, `BreadcrumbForQuestId`,
     `RequiredSkillID`, `RequiredSkillPoints`,
     `RequiredMinRepFaction`, `RequiredMaxRepFaction`,
     `RequiredMinRepValue`, `RequiredMaxRepValue`,
     `ProvidedItemCount`, `SpecialFlags`)
SELECT
    `entry`, `MaxLevel`, `RequiredClasses`, `SrcSpell`, `PrevQuestId`,
    IF(`NextQuestId` < 0, 0, `NextQuestId`),
    `ExclusiveGroup`, `BreadcrumbForQuestId`,
    `RequiredSkill`, `RequiredSkillValue`,
    `RequiredMinRepFaction`, `RequiredMaxRepFaction`,
    `RequiredMinRepValue`, `RequiredMaxRepValue`,
    `SrcItemCount`, 0
FROM `tbcmangos`.`quest_template`;

-- -----------------------------------------------------------------------------
-- quest_objectives (from vmangos.quest_template)
-- The Python builds objectives from ReqCreatureOrGOId/Count, ReqItemId/Count,
-- RepObjectiveFaction/Value, RewOrReqMoney
-- Types: 0=Creature, 2=GO, 1=Item, 6=Reputation, 8=Money
-- -----------------------------------------------------------------------------
-- Delete existing objectives (must work around FK constraints)
-- Disable FK checks, truncate the table (resets auto-increment), then re-enable
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE `quest_visual_effect`;
TRUNCATE TABLE `quest_objectives`;
SET FOREIGN_KEY_CHECKS = 1;

-- ID column is not auto-increment, so we generate sequential IDs using a variable
SET @obj_id = 0;

-- Insert creature objectives (type 0 for positive ID, 2 for negative)
INSERT INTO `quest_objectives`
    (`ID`, `QuestID`, `type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`,
     `Flags`, `Flags2`, `ProgressBarWeight`, `Description`, `VerifiedBuild`)
SELECT
    @obj_id := @obj_id + 1,
    `entry`,
    IF(`ReqCreatureOrGOId1` > 0, 0, 2),
    0,
    0,
    `ReqCreatureOrGOId1`,
    `ReqCreatureOrGOCount1`,
    0, 0, 0,
    `ObjectiveText1`,
    40618
FROM `tbcmangos`.`quest_template`
WHERE `ReqCreatureOrGOCount1` > 0;

INSERT INTO `quest_objectives`
    (`ID`, `QuestID`, `type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`,
     `Flags`, `Flags2`, `ProgressBarWeight`, `Description`, `VerifiedBuild`)
SELECT
    @obj_id := @obj_id + 1,
    `entry`,
    IF(`ReqCreatureOrGOId2` > 0, 0, 2),
    1,
    1,
    `ReqCreatureOrGOId2`,
    `ReqCreatureOrGOCount2`,
    0, 0, 0,
    `ObjectiveText2`,
    40618
FROM `tbcmangos`.`quest_template`
WHERE `ReqCreatureOrGOCount2` > 0;

INSERT INTO `quest_objectives`
    (`ID`, `QuestID`, `type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`,
     `Flags`, `Flags2`, `ProgressBarWeight`, `Description`, `VerifiedBuild`)
SELECT
    @obj_id := @obj_id + 1,
    `entry`,
    IF(`ReqCreatureOrGOId3` > 0, 0, 2),
    2,
    2,
    `ReqCreatureOrGOId3`,
    `ReqCreatureOrGOCount3`,
    0, 0, 0,
    `ObjectiveText3`,
    40618
FROM `tbcmangos`.`quest_template`
WHERE `ReqCreatureOrGOCount3` > 0;

INSERT INTO `quest_objectives`
    (`ID`, `QuestID`, `type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`,
     `Flags`, `Flags2`, `ProgressBarWeight`, `Description`, `VerifiedBuild`)
SELECT
    @obj_id := @obj_id + 1,
    `entry`,
    IF(`ReqCreatureOrGOId4` > 0, 0, 2),
    3,
    3,
    `ReqCreatureOrGOId4`,
    `ReqCreatureOrGOCount4`,
    0, 0, 0,
    `ObjectiveText4`,
    40618
FROM `tbcmangos`.`quest_template`
WHERE `ReqCreatureOrGOCount4` > 0;

-- Insert item objectives (type 1)
INSERT INTO `quest_objectives`
    (`ID`, `QuestID`, `type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`,
     `Flags`, `Flags2`, `ProgressBarWeight`, `Description`, `VerifiedBuild`)
SELECT
    @obj_id := @obj_id + 1,
    qt.`entry`,
    1,
    obj.obj_order,
    obj.storage_index,
    obj.`ObjectID`,
    obj.`Amount`,
    0, 0, 0,
    obj.`Description`,
    40618
FROM `tbcmangos`.`quest_template` qt
INNER JOIN (
    SELECT `entry` AS quest_id, 4 AS obj_order, 4 AS storage_index,
           `ReqItemId1` AS `ObjectID`, `ReqItemCount1` AS `Amount`,
           '' AS `Description`
    FROM `tbcmangos`.`quest_template` WHERE `ReqItemCount1` > 0
    UNION ALL
    SELECT `entry`, 5, 5, `ReqItemId2`, `ReqItemCount2`, ''
    FROM `tbcmangos`.`quest_template` WHERE `ReqItemCount2` > 0
    UNION ALL
    SELECT `entry`, 6, 6, `ReqItemId3`, `ReqItemCount3`, ''
    FROM `tbcmangos`.`quest_template` WHERE `ReqItemCount3` > 0
    UNION ALL
    SELECT `entry`, 7, 7, `ReqItemId4`, `ReqItemCount4`, ''
    FROM `tbcmangos`.`quest_template` WHERE `ReqItemCount4` > 0
) obj ON obj.quest_id = qt.`entry`;

-- Insert reputation objective (type 6, storage_index = -1)
INSERT INTO `quest_objectives`
    (`ID`, `QuestID`, `type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`,
     `Flags`, `Flags2`, `ProgressBarWeight`, `Description`, `VerifiedBuild`)
SELECT
    @obj_id := @obj_id + 1,
    `entry`, 6, 8, -1, `RepObjectiveFaction`, `RepObjectiveValue`,
    0, 0, 0, '', 40618
FROM `tbcmangos`.`quest_template`
WHERE `RepObjectiveValue` > 0;

-- Insert money objective (type 8, storage_index = -1)
INSERT INTO `quest_objectives`
    (`ID`, `QuestID`, `type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`,
     `Flags`, `Flags2`, `ProgressBarWeight`, `Description`, `VerifiedBuild`)
SELECT
    @obj_id := @obj_id + 1,
    `entry`, 8, 9, -1, 0, `RewOrReqMoney`,
    0, 0, 0, '', 40618
FROM `tbcmangos`.`quest_template`
WHERE `RewOrReqMoney` < 0;

-- -----------------------------------------------------------------------------
-- quest_offer_reward (from vmangos.quest_template)
-- Maps: OfferRewardEmote1-4, OfferRewardEmoteDelay1-4, OfferRewardText
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`quest_offer_reward`
    (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`,
     `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`,
     `RewardText`, `VerifiedBuild`)
SELECT
    `entry`,
    `OfferRewardEmote1`, `OfferRewardEmote2`, `OfferRewardEmote3`, `OfferRewardEmote4`,
    `OfferRewardEmoteDelay1`, `OfferRewardEmoteDelay2`, `OfferRewardEmoteDelay3`, `OfferRewardEmoteDelay4`,
    `OfferRewardText`, 40618
FROM `tbcmangos`.`quest_template`;

-- -----------------------------------------------------------------------------
-- quest_request_items (from vmangos.quest_template)
-- Maps: CompleteEmote -> EmoteOnComplete, IncompleteEmote -> EmoteOnIncomplete,
--       RequestItemsText -> CompletionText
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`quest_request_items`
    (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`,
     `EmoteOnCompleteDelay`, `EmoteOnIncompleteDelay`,
     `CompletionText`, `VerifiedBuild`)
SELECT
    `entry`, `CompleteEmote`, `IncompleteEmote`, 0, 0, `RequestItemsText`, 40618
FROM `tbcmangos`.`quest_template`;

-- -----------------------------------------------------------------------------
-- Add queststarter and questender
-- -----------------------------------------------------------------------------
INSERT INTO `world`.`creature_queststarter` (id, quest) SELECT * FROM `tbcmangos`.`creature_questrelation`;
INSERT INTO `world`.`creature_questender` (id, quest) SELECT * FROM `tbcmangos`.`creature_involvedrelation`;