-- =============================================================================
-- 08_item.sql
-- Equivalent to: importer/item.py -> Import()
-- Imports: item_enchantment_template
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- item_enchantment_template (from vmangos.item_enchantment_template)
-- Maps: entry -> entry, ench -> ench, chance -> chance
-- Adds type = 0 (TODO in Python)
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`item_enchantment_template`;

INSERT INTO `world`.`item_enchantment_template`
    (`entry`, `type`, `ench`, `chance`)
SELECT `entry`, 0, `ench`, `chance`
FROM `tbcmangos`.`item_enchantment_template`;
