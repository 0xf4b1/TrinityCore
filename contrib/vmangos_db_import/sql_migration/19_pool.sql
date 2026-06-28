-- =============================================================================
-- 19_pool.sql
-- Equivalent to: importer/pool.py -> Clear() + Import()
-- Imports: pool_template, pool_members
--
-- WARNING: The pool migration is the most complex part of the importer.
-- The Python uses a "tri_closest" function that matches vmangos GUIDs to Trinity
-- GUIDs by position (within 0.001 units). This is essentially a JOIN on position.
--
-- For a fresh Trinity DB import where creature/gameobject GUIDs are preserved
-- from vmangos, this simplifies to a direct mapping.
-- If GUIDs differ between vmangos and Trinity, you need the position-matching logic.
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- Clear existing pool data
-- -----------------------------------------------------------------------------
DELETE FROM `world`.`pool_template`;
DELETE FROM `world`.`pool_members`;

-- -----------------------------------------------------------------------------
-- pool_template (from vmangos.pool_template)
-- Maps: entry -> entry, max_limit -> max_limit, description -> description
-- -----------------------------------------------------------------------------
INSERT INTO `world`.`pool_template`
    (`entry`, `max_limit`, `description`)
SELECT `entry`, `max_limit`, `description`
FROM `tbcmangos`.`pool_template`;

-- -----------------------------------------------------------------------------
-- pool_members (from vmangos.pool_pool, pool_creature, pool_gameobject,
--               pool_creature_template, pool_gameobject_template)
--
-- For fresh imports where GUIDs are preserved, we can directly map.
-- type: 0=Creature, 1=GameObject, 2=Pool
-- -----------------------------------------------------------------------------

-- Pool-to-pool members (from pool_pool)
INSERT INTO `world`.`pool_members`
    (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`)
SELECT 2, `pool_id`, `mother_pool`, `chance`, `description`
FROM `tbcmangos`.`pool_pool`;

-- Creature pool members (from pool_creature)
-- type=0 for creatures
INSERT INTO `world`.`pool_members`
    (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`)
SELECT 0, `guid`, `pool_entry`, `chance`, `description`
FROM `tbcmangos`.`pool_creature`;

-- Gameobject pool members (from pool_gameobject)
-- type=1 for gameobjects
INSERT INTO `world`.`pool_members`
    (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`)
SELECT 1, `guid`, `pool_entry`, `chance`, `description`
FROM `tbcmangos`.`pool_gameobject`;

-- Creature template pool members (from pool_creature_template)
-- For each creature template in the pool, find all creature spawns with that ID
INSERT INTO `world`.`pool_members`
    (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`)
SELECT 0, c.`guid`, pct.`pool_entry`, pct.`chance`, pct.`description`
FROM `tbcmangos`.`pool_creature_template` pct
INNER JOIN `world`.`creature` c ON c.`id` = pct.`id`;

-- Gameobject template pool members (from pool_gameobject_template)
INSERT INTO `world`.`pool_members`
    (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`)
SELECT 1, go.`guid`, pgt.`pool_entry`, pgt.`chance`, pgt.`description`
FROM `tbcmangos`.`pool_gameobject_template` pgt
INNER JOIN `world`.`gameobject` go ON go.`id` = pgt.`id`;
