-- TrinityCore 3.3.5 -> 3.4.3 Characters Database Upgrade for NPCBots
-- This file adds all columns and tables that the 3.4.3 server expects but are missing in 3.3.5

-- 1. characters table: Add missing columns
ALTER TABLE `characters`
  ADD COLUMN `bonusTalentGroups` tinyint unsigned NOT NULL DEFAULT '0' AFTER `activeTalentGroup`,
  ADD COLUMN `personalTabardEmblemStyle` int NOT NULL DEFAULT '-1' AFTER `lastLoginBuild`,
  ADD COLUMN `personalTabardEmblemColor` int NOT NULL DEFAULT '-1' AFTER `personalTabardEmblemStyle`,
  ADD COLUMN `personalTabardBorderStyle` int NOT NULL DEFAULT '-1' AFTER `personalTabardEmblemColor`,
  ADD COLUMN `personalTabardBorderColor` int NOT NULL DEFAULT '-1' AFTER `personalTabardBorderStyle`,
  ADD COLUMN `personalTabardBackgroundColor` int NOT NULL DEFAULT '-1' AFTER `personalTabardBorderColor`;

-- 2. character_spell_favorite table: CREATE
CREATE TABLE IF NOT EXISTS `character_spell_favorite` (
  `guid` bigint unsigned NOT NULL DEFAULT '0' COMMENT 'Global Unique Identifier',
  `spell` int unsigned NOT NULL DEFAULT '0' COMMENT 'Spell Identifier',
  PRIMARY KEY (`guid`,`spell`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Player System';

-- 3. item_instance table: Add missing columns
ALTER TABLE `item_instance`
  ADD COLUMN `randomPropertiesId` int NOT NULL DEFAULT '0' AFTER `battlePetDisplayId`,
  ADD COLUMN `randomPropertiesSeed` int NOT NULL DEFAULT '0' AFTER `randomPropertiesId`,
  ADD COLUMN `context` tinyint unsigned NOT NULL DEFAULT '0' AFTER `randomPropertiesSeed`;

-- 4. character_glyphs table: Add glyphSlot column and fix primary key
ALTER TABLE `character_glyphs`
  ADD COLUMN `glyphSlot` tinyint unsigned NOT NULL DEFAULT '0' AFTER `talentGroup`;
-- Fix primary key (drop existing, add new)
ALTER TABLE `character_glyphs` DROP PRIMARY KEY;
ALTER TABLE `character_glyphs` ADD PRIMARY KEY (`guid`,`talentGroup`,`glyphSlot`,`glyphId`);

-- 5. character_skills table: Add professionSlot column
ALTER TABLE `character_skills`
  ADD COLUMN `professionSlot` tinyint NOT NULL DEFAULT '-1' AFTER `max`;

-- 6. character_action table: Add traitConfigId column and fix primary key
ALTER TABLE `character_action`
  ADD COLUMN `traitConfigId` int NOT NULL DEFAULT '0' AFTER `spec`;
-- Fix primary key
ALTER TABLE `character_action` DROP PRIMARY KEY;
ALTER TABLE `character_action` ADD PRIMARY KEY (`guid`,`spec`,`traitConfigId`,`button`);

-- 7. character_currency table: Add IncreasedCapQuantity column
ALTER TABLE `character_currency`
  ADD COLUMN `IncreasedCapQuantity` int unsigned NOT NULL DEFAULT '0' AFTER `TrackedQuantity`;

-- 8. character_stats table: Add missing maxpower columns and versatility
ALTER TABLE `character_stats`
  ADD COLUMN `maxpower8` int unsigned NOT NULL DEFAULT '0' AFTER `maxpower7`,
  ADD COLUMN `maxpower9` int unsigned NOT NULL DEFAULT '0' AFTER `maxpower8`,
  ADD COLUMN `maxpower10` int unsigned NOT NULL DEFAULT '0' AFTER `maxpower9`,
  ADD COLUMN `versatility` int NOT NULL DEFAULT '0' AFTER `mastery`;

-- 9. character_trait_entry table: CREATE
CREATE TABLE IF NOT EXISTS `character_trait_entry` (
  `guid` bigint unsigned NOT NULL,
  `traitConfigId` int NOT NULL,
  `traitNodeId` int NOT NULL,
  `traitNodeEntryId` int NOT NULL,
  `rank` int NOT NULL DEFAULT '0',
  `grantedRanks` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`guid`,`traitConfigId`,`traitNodeId`,`traitNodeEntryId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. character_trait_config table: CREATE
CREATE TABLE IF NOT EXISTS `character_trait_config` (
  `guid` bigint unsigned NOT NULL,
  `traitConfigId` int NOT NULL,
  `type` int NOT NULL,
  `chrSpecializationId` int DEFAULT NULL,
  `combatConfigFlags` int DEFAULT NULL,
  `localIdentifier` int DEFAULT NULL,
  `skillLineId` int DEFAULT NULL,
  `traitSystemId` int DEFAULT NULL,
  `name` varchar(260) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`guid`,`traitConfigId`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. item_loot_items table: Add missing columns
ALTER TABLE `item_loot_items`
  ADD COLUMN `random_properties_id` int NOT NULL DEFAULT '0' AFTER `needs_quest`,
  ADD COLUMN `random_properties_seed` int NOT NULL DEFAULT '0' AFTER `random_properties_id`,
  ADD COLUMN `context` tinyint unsigned NOT NULL DEFAULT '0' AFTER `random_properties_seed`;

-- 12. character_void_storage table: Add missing columns
ALTER TABLE `character_void_storage`
  ADD COLUMN `randomPropertiesId` int NOT NULL DEFAULT '0' AFTER `fixedScalingLevel`,
  ADD COLUMN `randomPropertiesSeed` int NOT NULL DEFAULT '0' AFTER `randomPropertiesId`,
  ADD COLUMN `context` tinyint unsigned NOT NULL DEFAULT '0' AFTER `randomPropertiesSeed`;
