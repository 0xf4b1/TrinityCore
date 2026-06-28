-- =============================================================================
-- 04_battleground.sql
-- Equivalent to: importer/battleground.py -> Import()
-- Cleans battleground-related tables
-- =============================================================================

USE `world`;

-- Remove battlefield templates
DELETE FROM `world`.`battlefield_template`;

-- Remove battlegrounds with ID >= 4 (custom WoW ones)
DELETE FROM `world`.`battleground_template` WHERE `ID` >= 4;
DELETE FROM `world`.`battlemaster_entry` WHERE `bg_template` >= 4;
