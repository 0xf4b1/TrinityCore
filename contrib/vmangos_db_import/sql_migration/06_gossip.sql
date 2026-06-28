-- =============================================================================
-- 06_gossip.sql
-- Equivalent to: importer/gossip.py -> Import()
-- Imports: gossip_menu, gossip_menu_option
-- Cleans: gossip_menu_addon
-- =============================================================================

USE `world`;

-- -----------------------------------------------------------------------------
-- gossip_menu_option must be deleted BEFORE gossip_menu due to foreign key refs
-- -----------------------------------------------------------------------------
DELETE FROM `gossip_menu_option`;

-- -----------------------------------------------------------------------------
-- gossip_menu (from vmangos.gossip_menu)
-- Maps: entry -> MenuID, text_id -> TextID
-- -----------------------------------------------------------------------------
DELETE FROM `gossip_menu`;

REPLACE INTO `gossip_menu`
    (`MenuID`, `TextID`, `VerifiedBuild`)
SELECT `entry`, `text_id`, 40618
FROM `tbcmangos`.`gossip_menu`;

-- -----------------------------------------------------------------------------
-- gossip_menu_option (from vmangos.gossip_menu_option)
-- Maps: menu_id -> MenuID, id -> OptionID, option_icon -> OptionNpc,
--       option_text -> OptionText, option_broadcast_text -> OptionBroadcastTextID,
--       npc_option_npcflag -> OptionNpcFlag (with conversion),
--       action_menu_id -> ActionMenuID, action_poi_id -> ActionPoiID,
--       box_coded -> BoxCoded, box_money -> BoxMoney, box_text -> BoxText,
--       box_broadcast_text -> BoxBroadcastTextID
-- Skips rows where option_text starts with "GOSSIP_OPTION_"
-- -----------------------------------------------------------------------------
REPLACE INTO `gossip_menu_option`
    (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`,
     `OptionNpcFlag`, `Language`, `ActionMenuID`, `ActionPoiID`,
     `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`)
SELECT
    `menu_id`,
    `id`,
    `option_icon`,
    `option_text`,
    `option_broadcast_text`,
    -- Convert NPC flags from VMangos to TrinityCore format
    CAST(
        IF(`npc_option_npcflag` & CAST(0x00000001 AS UNSIGNED), CAST(0x00000001 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000002 AS UNSIGNED), CAST(0x00000002 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000004 AS UNSIGNED), CAST(0x00000080 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000008 AS UNSIGNED), CAST(0x00002000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000010 AS UNSIGNED), CAST(0x00000010 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000020 AS UNSIGNED), CAST(0x00004000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000040 AS UNSIGNED), CAST(0x00008000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000080 AS UNSIGNED), CAST(0x00010000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000100 AS UNSIGNED), CAST(0x00020000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000200 AS UNSIGNED), CAST(0x00040000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000400 AS UNSIGNED), CAST(0x00080000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00000800 AS UNSIGNED), CAST(0x00100000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00001000 AS UNSIGNED), CAST(0x00200000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00002000 AS UNSIGNED), CAST(0x00400000 AS UNSIGNED), 0) |
        IF(`npc_option_npcflag` & CAST(0x00004000 AS UNSIGNED), CAST(0x00001000 AS UNSIGNED), 0)
    AS UNSIGNED),
    0,
    GREATEST(0, `action_menu_id`),
    `action_poi_id`,
    `box_coded`,
    `box_money`,
    `box_text`,
    `box_broadcast_text`,
    40618
FROM `tbcmangos`.`gossip_menu_option`
WHERE `option_text` IS NULL OR `option_text` NOT LIKE 'GOSSIP_OPTION_%';

-- -----------------------------------------------------------------------------
-- gossip_menu_addon: cleared
-- -----------------------------------------------------------------------------
DELETE FROM `gossip_menu_addon`;
