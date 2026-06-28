-- =============================================================================
-- 10_npc.sql
-- Equivalent to: importer/npc.py -> Import()
-- Imports: npc_text, npc_vendor
-- Note: npc_text requires generating new broadcast_text IDs in the hotfixes DB.
-- This is done by first inserting new broadcast_text rows, then linking them.
-- =============================================================================

USE `world`;

-- -----------------------------------------------------------------------------
-- npc_text & broadcast_text (from vmangos.npc_text)
-- The Python generates new broadcast_text IDs starting from MAX(ID)+1 in hotfixes.
-- For each of the 8 text slots per npc_text row, if text exists, it creates a
-- broadcast_text entry and links it.
--
-- Strategy: Use a temporary mapping table to generate sequential IDs,
-- insert into hotfixes.broadcast_text, then build npc_text with the mapping.
-- -----------------------------------------------------------------------------

-- Step 1: Create mapping table with generated IDs
DROP TEMPORARY TABLE IF EXISTS _npc_text_bt_mapping;
CREATE TEMPORARY TABLE _npc_text_bt_mapping (
    vm_id INT NOT NULL,
    slot INT NOT NULL,
    bt_id INT NOT NULL,
    PRIMARY KEY (vm_id, slot)
);

-- Get the starting broadcast_text ID from hotfixes DB
SET @next_bt_id = (SELECT COALESCE(MAX(`ID`), 0) FROM `hotfixes`.`broadcast_text`);

-- Populate mapping for each slot that has text (slots 0-7)
-- Each slot gets its own batch of sequential IDs
INSERT INTO _npc_text_bt_mapping (vm_id, slot, bt_id)
SELECT `ID`, 0, (@next_bt_id := @next_bt_id + 1)
FROM `tbcmangos`.`npc_text`
WHERE (`text0_0` IS NOT NULL AND `text0_0` != '') OR (`text0_1` IS NOT NULL AND `text0_1` != '');

SET @next_bt_id = (SELECT COALESCE(MAX(bt_id), @next_bt_id) FROM _npc_text_bt_mapping);

INSERT INTO _npc_text_bt_mapping (vm_id, slot, bt_id)
SELECT `ID`, 1, (@next_bt_id := @next_bt_id + 1)
FROM `tbcmangos`.`npc_text`
WHERE (`text1_0` IS NOT NULL AND `text1_0` != '') OR (`text1_1` IS NOT NULL AND `text1_1` != '');

SET @next_bt_id = (SELECT COALESCE(MAX(bt_id), @next_bt_id) FROM _npc_text_bt_mapping);

INSERT INTO _npc_text_bt_mapping (vm_id, slot, bt_id)
SELECT `ID`, 2, (@next_bt_id := @next_bt_id + 1)
FROM `tbcmangos`.`npc_text`
WHERE (`text2_0` IS NOT NULL AND `text2_0` != '') OR (`text2_1` IS NOT NULL AND `text2_1` != '');

SET @next_bt_id = (SELECT COALESCE(MAX(bt_id), @next_bt_id) FROM _npc_text_bt_mapping);

INSERT INTO _npc_text_bt_mapping (vm_id, slot, bt_id)
SELECT `ID`, 3, (@next_bt_id := @next_bt_id + 1)
FROM `tbcmangos`.`npc_text`
WHERE (`text3_0` IS NOT NULL AND `text3_0` != '') OR (`text3_1` IS NOT NULL AND `text3_1` != '');

SET @next_bt_id = (SELECT COALESCE(MAX(bt_id), @next_bt_id) FROM _npc_text_bt_mapping);

INSERT INTO _npc_text_bt_mapping (vm_id, slot, bt_id)
SELECT `ID`, 4, (@next_bt_id := @next_bt_id + 1)
FROM `tbcmangos`.`npc_text`
WHERE (`text4_0` IS NOT NULL AND `text4_0` != '') OR (`text4_1` IS NOT NULL AND `text4_1` != '');

SET @next_bt_id = (SELECT COALESCE(MAX(bt_id), @next_bt_id) FROM _npc_text_bt_mapping);

INSERT INTO _npc_text_bt_mapping (vm_id, slot, bt_id)
SELECT `ID`, 5, (@next_bt_id := @next_bt_id + 1)
FROM `tbcmangos`.`npc_text`
WHERE (`text5_0` IS NOT NULL AND `text5_0` != '') OR (`text5_1` IS NOT NULL AND `text5_1` != '');

SET @next_bt_id = (SELECT COALESCE(MAX(bt_id), @next_bt_id) FROM _npc_text_bt_mapping);

INSERT INTO _npc_text_bt_mapping (vm_id, slot, bt_id)
SELECT `ID`, 6, (@next_bt_id := @next_bt_id + 1)
FROM `tbcmangos`.`npc_text`
WHERE (`text6_0` IS NOT NULL AND `text6_0` != '') OR (`text6_1` IS NOT NULL AND `text6_1` != '');

SET @next_bt_id = (SELECT COALESCE(MAX(bt_id), @next_bt_id) FROM _npc_text_bt_mapping);

INSERT INTO _npc_text_bt_mapping (vm_id, slot, bt_id)
SELECT `ID`, 7, (@next_bt_id := @next_bt_id + 1)
FROM `tbcmangos`.`npc_text`
WHERE (`text7_0` IS NOT NULL AND `text7_0` != '') OR (`text7_1` IS NOT NULL AND `text7_1` != '');

-- Step 2: Insert broadcast_text rows using the mapping
INSERT INTO `hotfixes`.`broadcast_text`
    (`ID`, `LanguageID`, `Text`, `Text1`, `EmoteID1`, `EmoteID2`, `EmoteID3`,
     `VerifiedBuild`, `ConditionID`, `EmotesID`, `Flags`,
     `ChatBubbleDurationMs`, `VoiceOverPriorityID`, `SoundKitID1`, `SoundKitID2`,
     `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`)
SELECT
    m.bt_id,
    COALESCE(CASE m.slot
        WHEN 0 THEN nt.`lang0` WHEN 1 THEN nt.`lang1` WHEN 2 THEN nt.`lang2` WHEN 3 THEN nt.`lang3`
        WHEN 4 THEN nt.`lang4` WHEN 5 THEN nt.`lang5` WHEN 6 THEN nt.`lang6` WHEN 7 THEN nt.`lang7`
    END, 0),
    COALESCE(CASE m.slot
        WHEN 0 THEN NULLIF(nt.`text0_0`, '') WHEN 1 THEN NULLIF(nt.`text1_0`, '') WHEN 2 THEN NULLIF(nt.`text2_0`, '') WHEN 3 THEN NULLIF(nt.`text3_0`, '')
        WHEN 4 THEN NULLIF(nt.`text4_0`, '') WHEN 5 THEN NULLIF(nt.`text5_0`, '') WHEN 6 THEN NULLIF(nt.`text6_0`, '') WHEN 7 THEN NULLIF(nt.`text7_0`, '')
    END, ''),
    COALESCE(CASE m.slot
        WHEN 0 THEN NULLIF(nt.`text0_1`, '') WHEN 1 THEN NULLIF(nt.`text1_1`, '') WHEN 2 THEN NULLIF(nt.`text2_1`, '') WHEN 3 THEN NULLIF(nt.`text3_1`, '')
        WHEN 4 THEN NULLIF(nt.`text4_1`, '') WHEN 5 THEN NULLIF(nt.`text5_1`, '') WHEN 6 THEN NULLIF(nt.`text6_1`, '') WHEN 7 THEN NULLIF(nt.`text7_1`, '')
    END, ''),
    COALESCE(CASE m.slot
        WHEN 0 THEN nt.`em0_0` WHEN 1 THEN nt.`em1_0` WHEN 2 THEN nt.`em2_0` WHEN 3 THEN nt.`em3_0`
        WHEN 4 THEN nt.`em4_0` WHEN 5 THEN nt.`em5_0` WHEN 6 THEN nt.`em6_0` WHEN 7 THEN nt.`em7_0`
    END, 0),
    COALESCE(CASE m.slot
        WHEN 0 THEN nt.`em0_1` WHEN 1 THEN nt.`em1_1` WHEN 2 THEN nt.`em2_1` WHEN 3 THEN nt.`em3_1`
        WHEN 4 THEN nt.`em4_1` WHEN 5 THEN nt.`em5_1` WHEN 6 THEN nt.`em6_1` WHEN 7 THEN nt.`em7_1`
    END, 0),
    COALESCE(CASE m.slot
        WHEN 0 THEN nt.`em0_2` WHEN 1 THEN nt.`em1_2` WHEN 2 THEN nt.`em2_2` WHEN 3 THEN nt.`em3_2`
        WHEN 4 THEN nt.`em4_2` WHEN 5 THEN nt.`em5_2` WHEN 6 THEN nt.`em6_2` WHEN 7 THEN nt.`em7_2`
    END, 0),
    40618, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
FROM _npc_text_bt_mapping m
INNER JOIN `tbcmangos`.`npc_text` nt ON nt.`ID` = m.vm_id;

-- Step 3: Insert npc_text with the broadcast text IDs
-- Use a single pass with conditional aggregation instead of 8 self-joins
DELETE FROM `npc_text`;

INSERT INTO `npc_text`
    (`ID`, `VerifiedBuild`,
     `Probability0`, `Probability1`, `Probability2`, `Probability3`,
     `Probability4`, `Probability5`, `Probability6`, `Probability7`,
     `BroadcastTextID0`, `BroadcastTextID1`, `BroadcastTextID2`, `BroadcastTextID3`,
     `BroadcastTextID4`, `BroadcastTextID5`, `BroadcastTextID6`, `BroadcastTextID7`)
SELECT
    nt.`ID`,
    40618,
    COALESCE(nt.`prob0`, 0), COALESCE(nt.`prob1`, 0), COALESCE(nt.`prob2`, 0), COALESCE(nt.`prob3`, 0),
    COALESCE(nt.`prob4`, 0), COALESCE(nt.`prob5`, 0), COALESCE(nt.`prob6`, 0), COALESCE(nt.`prob7`, 0),
    COALESCE(MAX(CASE WHEN m.slot = 0 THEN m.bt_id END), 0),
    COALESCE(MAX(CASE WHEN m.slot = 1 THEN m.bt_id END), 0),
    COALESCE(MAX(CASE WHEN m.slot = 2 THEN m.bt_id END), 0),
    COALESCE(MAX(CASE WHEN m.slot = 3 THEN m.bt_id END), 0),
    COALESCE(MAX(CASE WHEN m.slot = 4 THEN m.bt_id END), 0),
    COALESCE(MAX(CASE WHEN m.slot = 5 THEN m.bt_id END), 0),
    COALESCE(MAX(CASE WHEN m.slot = 6 THEN m.bt_id END), 0),
    COALESCE(MAX(CASE WHEN m.slot = 7 THEN m.bt_id END), 0)
FROM `tbcmangos`.`npc_text` nt
LEFT JOIN _npc_text_bt_mapping m ON m.vm_id = nt.`ID`
GROUP BY nt.`ID`;

DROP TEMPORARY TABLE IF EXISTS _npc_text_bt_mapping;

-- -----------------------------------------------------------------------------
-- npc_vendor (from vmangos.npc_vendor and npc_vendor_template)
-- Maps: entry -> entry, item -> item, slot -> slot, maxcount -> maxcount,
--       incrtime -> incrtime
-- Adds: ExtendedCost=0, type=1, PlayerConditionID=0, IgnoreFiltering=1
-- -----------------------------------------------------------------------------
DELETE FROM `npc_vendor`;

-- Direct vendor entries
INSERT INTO `npc_vendor`
    (`entry`, `item`, `slot`, `maxcount`, `incrtime`, `ExtendedCost`,
     `type`, `BonusListIDs`, `PlayerConditionID`, `IgnoreFiltering`, `VerifiedBuild`)
SELECT
    `entry`, `item`, `slot`, `maxcount`, `incrtime`, 0,
    1, NULL, 0, 1, 40618
FROM `tbcmangos`.`npc_vendor`;

-- Template-based vendor entries (npc_vendor_template applied to creatures)
-- For each creature template that has a VendorTemplateId, apply the template items
INSERT INTO `npc_vendor`
    (`entry`, `item`, `slot`, `maxcount`, `incrtime`, `ExtendedCost`,
     `type`, `BonusListIDs`, `PlayerConditionID`, `IgnoreFiltering`, `VerifiedBuild`)
SELECT
    ct.`entry`, vt.`item`, vt.`slot`, vt.`maxcount`, vt.`incrtime`, 0,
    1, NULL, 0, 1, 40618
FROM `tbcmangos`.`npc_vendor_template` vt
INNER JOIN `tbcmangos`.`creature_template` ct ON ct.`VendorTemplateId` = vt.`entry`;
