-- =============================================================================
-- 16_creature_template.sql
-- Equivalent to: importer/creature.py -> import_templates_vmangos()
-- Imports: creature_template, creature_template_addon, creature_template_model,
--          creature_template_resistance, creature_template_spell
-- NOTE: This file handles TEMPLATES only. Creature entries (spawns) are in 17_creature_entry.sql
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- creature_template (from vmangos.creature_template)
-- Maps: Entry -> ID, Name -> name, SubName -> subname, GossipMenuId -> gossip_menu_id,
--       MinLevel -> minlevel, MaxLevel -> maxlevel, Faction -> faction,
--       NpcFlags -> npcflag (with conversion), SpeedWalk -> speed_walk,
--       SpeedRun -> speed_run, Rank -> rank, DamageSchool -> dmgschool,
--       MeleeBaseAttackTime -> BaseAttackTime, RangedBaseAttackTime -> RangeAttackTime,
--       UnitClass -> unit_class, Family -> Family, TrainerClass -> trainer_class,
--       CreatureType -> type, LootId -> lootid, PickpocketLootId -> pickpocketloot,
--       SkinningLootId -> skinloot, MinLootGold -> mingold, MaxLootGold -> maxgold,
--       MovementType -> MovementType, HealthMultiplier -> HealthModifier,
--       PowerMultiplier -> ManaModifier, ArmorMultiplier -> ArmorModifier,
--       DamageMultiplier -> DamageModifier, ExperienceMultiplier -> ExperienceModifier,
--       RacialLeader -> RacialLeader, Civilian -> Civilian
-- Converts: StaticFlags1 -> type_flags, RegenHealth from StaticFlags1 bit
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`creature_template`
    (`entry`, `difficulty_entry_1`, `difficulty_entry_2`, `difficulty_entry_3`,
     `KillCredit1`, `KillCredit2`, `name`, `femaleName`, `subname`, `TitleAlt`,
     `IconName`, `gossip_menu_id`, `minlevel`, `maxlevel`, `HealthScalingExpansion`,
     `RequiredExpansion`, `VignetteID`, `faction`, `npcflag`, `speed_walk`, `speed_run`,
     `rank`, `dmgschool`, `BaseAttackTime`, `RangeAttackTime`, `BaseVariance`,
     `RangeVariance`, `unit_class`, `family`, `trainer_class`, `type`, `type_flags`,
     `lootid`, `pickpocketloot`, `skinloot`, `mingold`, `maxgold`, `MovementType`,
     `HealthModifier`, `ManaModifier`, `ArmorModifier`, `DamageModifier`,
     `ExperienceModifier`, `RacialLeader`, `RegenHealth`,
     `scale`, `VehicleId`, `HoverHeight`, `VerifiedBuild`)
SELECT
    `Entry`, 0, 0, 0,
    0, 0, `Name`, NULL, `SubName`, NULL,
    NULL, `GossipMenuId`, `MinLevel`, `MaxLevel`, 0,
    0, 0, `Faction`,
    -- Convert NPC flags from VMangos to TrinityCore format
    CAST(
        IF(`NpcFlags` & CAST(0x00000001 AS UNSIGNED), CAST(0x00000001 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000002 AS UNSIGNED), CAST(0x00000002 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000004 AS UNSIGNED), CAST(0x00000080 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000008 AS UNSIGNED), CAST(0x00002000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000010 AS UNSIGNED), CAST(0x00000010 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000020 AS UNSIGNED), CAST(0x00004000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000040 AS UNSIGNED), CAST(0x00008000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000080 AS UNSIGNED), CAST(0x00010000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000100 AS UNSIGNED), CAST(0x00020000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000200 AS UNSIGNED), CAST(0x00040000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000400 AS UNSIGNED), CAST(0x00080000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00000800 AS UNSIGNED), CAST(0x00100000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00001000 AS UNSIGNED), CAST(0x00200000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00002000 AS UNSIGNED), CAST(0x00400000 AS UNSIGNED), 0) |
        IF(`NpcFlags` & CAST(0x00004000 AS UNSIGNED), CAST(0x00001000 AS UNSIGNED), 0)
    AS UNSIGNED),
    `SpeedWalk`, `SpeedRun`, `Rank`, `DamageSchool`, `MeleeBaseAttackTime`,
    `RangedBaseAttackTime`, 1.0, 1.0, `UnitClass`, `Family`, `TrainerClass`,
    `CreatureType`,
    -- Convert StaticFlags1 to type_flags
    CAST(
        IF(`StaticFlags1` & CAST(0x00000010 AS UNSIGNED), CAST(0x00000001 AS UNSIGNED), 0) |  -- TAMEABLE
        IF(`StaticFlags1` & CAST(0x00200000 AS UNSIGNED), CAST(0x00000002 AS UNSIGNED), 0) |  -- VISIBLE_TO_GHOSTS
        IF(`StaticFlags1` & CAST(0x00010000 AS UNSIGNED), CAST(0x00000004 AS UNSIGNED), 0) |  -- RAID_BOSS_MOB
        IF(`StaticFlags1` & CAST(0x00800000 AS UNSIGNED), CAST(0x00000008 AS UNSIGNED), 0) |  -- DO_NOT_PLAY_WOUND_ANIM
        IF(`StaticFlags1` & CAST(0x01000000 AS UNSIGNED), CAST(0x00000010 AS UNSIGNED), 0) |  -- NO_FACTION_TOOLTIP
        IF(`StaticFlags1` & CAST(0x40000000 AS UNSIGNED), CAST(0x00000020 AS UNSIGNED), 0) |  -- MORE_AUDIBLE
        IF(`GossipMenuId` > 0, CAST(0x08000000 AS UNSIGNED), 0)            -- force gossip
    AS UNSIGNED),
    `LootId`, `PickpocketLootId`, `SkinningLootId`, `MinLootGold`, `MaxLootGold`,
    `MovementType`, `HealthMultiplier`, `PowerMultiplier`, `ArmorMultiplier`,
    `DamageMultiplier`, `ExperienceMultiplier`, `RacialLeader`,
    IF(`StaticFlags1` & CAST(0x00000400 AS UNSIGNED), 0, 1),  -- RegenHealth (inverted NO_AUTOMATIC_REGEN)
    1, 0, 1, 40618
FROM `tbcmangos`.`creature_template`;

-- -----------------------------------------------------------------------------
-- creature_template_addon: Update bytes2 for existing entries
-- The Python sets bytes2 = (0x1 << 0) + (0x10 << 8) OR'd with existing bytes2
-- -----------------------------------------------------------------------------
UPDATE `world`.`creature_template_addon` tri
INNER JOIN `tbcmangos`.`creature_template` vm ON tri.`entry` = vm.`Entry`
SET tri.`bytes2` = tri.`bytes2` | 0x00000110
WHERE tri.`bytes2` IS NOT NULL;

-- -----------------------------------------------------------------------------
-- creature_template_model (from vmangos.creature_template DisplayId fields)
-- The Python deletes existing models first, then inserts with sequential Idx
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`creature_template_model`
WHERE `CreatureID` IN (SELECT `Entry` FROM `tbcmangos`.`creature_template`);

-- Insert DisplayId1
INSERT INTO `world`.`creature_template_model`
    (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT `Entry`, 0, `DisplayId1`, COALESCE(`Scale`, 1), COALESCE(`DisplayIdProbability1`, 0), 40618
FROM `tbcmangos`.`creature_template` WHERE `DisplayId1` > 0;

-- Insert DisplayId2
INSERT INTO `world`.`creature_template_model`
    (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT `Entry`, 1, `DisplayId2`, COALESCE(`Scale`, 1), COALESCE(`DisplayIdProbability2`, 0), 40618
FROM `tbcmangos`.`creature_template` WHERE `DisplayId2` > 0;

-- Insert DisplayId3
INSERT INTO `world`.`creature_template_model`
    (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT `Entry`, 2, `DisplayId3`, COALESCE(`Scale`, 1), COALESCE(`DisplayIdProbability3`, 0), 40618
FROM `tbcmangos`.`creature_template` WHERE `DisplayId3` > 0;

-- Insert DisplayId4
INSERT INTO `world`.`creature_template_model`
    (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
SELECT `Entry`, 3, `DisplayId4`, COALESCE(`Scale`, 1), COALESCE(`DisplayIdProbability4`, 0), 40618
FROM `tbcmangos`.`creature_template` WHERE `DisplayId4` > 0;

-- -----------------------------------------------------------------------------
-- creature_template_resistance (from vmangos.creature_template)
-- Maps: ResistanceHoly -> School 1, ResistanceFire -> School 2, etc.
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`creature_template_resistance`
WHERE `CreatureID` IN (SELECT `Entry` FROM `tbcmangos`.`creature_template`);

INSERT INTO `world`.`creature_template_resistance`
    (`CreatureID`, `School`, `Resistance`, `VerifiedBuild`)
SELECT `Entry`, 1, `ResistanceHoly`, 40618 FROM `tbcmangos`.`creature_template` WHERE `ResistanceHoly` > 0
UNION ALL
SELECT `Entry`, 2, `ResistanceFire`, 40618 FROM `tbcmangos`.`creature_template` WHERE `ResistanceFire` > 0
UNION ALL
SELECT `Entry`, 3, `ResistanceNature`, 40618 FROM `tbcmangos`.`creature_template` WHERE `ResistanceNature` > 0
UNION ALL
SELECT `Entry`, 4, `ResistanceFrost`, 40618 FROM `tbcmangos`.`creature_template` WHERE `ResistanceFrost` > 0
UNION ALL
SELECT `Entry`, 5, `ResistanceShadow`, 40618 FROM `tbcmangos`.`creature_template` WHERE `ResistanceShadow` > 0
UNION ALL
SELECT `Entry`, 6, `ResistanceArcane`, 40618 FROM `tbcmangos`.`creature_template` WHERE `ResistanceArcane` > 0;

-- -----------------------------------------------------------------------------
-- creature_template_spell (from vmangos.creature_template_spells)
-- Maps: spell1-10 -> Spell with sequential Index
-- -----------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE `creature_template_spell`;
SET FOREIGN_KEY_CHECKS = 1;

REPLACE INTO `creature_template_spell`
    (`CreatureID`, `Index`, `Spell`, `VerifiedBuild`)
SELECT cts.`entry`, 0, cts.`spell1`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell1` > 0
UNION ALL
SELECT cts.`entry`, 1, cts.`spell2`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell2` > 0
UNION ALL
SELECT cts.`entry`, 2, cts.`spell3`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell3` > 0
UNION ALL
SELECT cts.`entry`, 3, cts.`spell4`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell4` > 0
UNION ALL
SELECT cts.`entry`, 4, cts.`spell5`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell5` > 0
UNION ALL
SELECT cts.`entry`, 5, cts.`spell6`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell6` > 0
UNION ALL
SELECT cts.`entry`, 6, cts.`spell7`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell7` > 0
UNION ALL
SELECT cts.`entry`, 7, cts.`spell8`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell8` > 0
UNION ALL
SELECT cts.`entry`, 8, cts.`spell9`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell9` > 0
UNION ALL
SELECT cts.`entry`, 9, cts.`spell10`, 40618 FROM `tbcmangos`.`creature_template_spells` cts WHERE cts.`spell10` > 0;

-- -----------------------------------------------------------------------------
-- creature_model_info (from vmangos.creature_model_info)
-- Maps: modelid -> DisplayID, bounding_radius -> BoundingRadius,
--       combat_reach -> CombatReach, modelid_other_gender -> DisplayID_Other_Gender
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`creature_model_info`;

REPLACE INTO `world`.`creature_model_info`
    (`DisplayID`, `BoundingRadius`, `CombatReach`, `DisplayID_Other_Gender`, `VerifiedBuild`)
SELECT
    `modelid`, `bounding_radius`, `combat_reach`, `modelid_other_gender`, 40618
FROM `tbcmangos`.`creature_model_info`;
