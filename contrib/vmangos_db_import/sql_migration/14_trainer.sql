-- =============================================================================
-- 14_trainer.sql
-- Equivalent to: importer/trainer.py -> Import()
-- Imports: trainer, creature_trainer, trainer_spell
-- =============================================================================

USE `world`;


-- -----------------------------------------------------------------------------
-- trainer (from vmangos.trainer_greeting + creature_template)
-- Maps: Entry -> Id, TrainerType -> Type, Text -> Greeting
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`trainer`
    (`Id`, `Type`, `Greeting`, `VerifiedBuild`)
SELECT
    tg.`Entry`,
    ct.`TrainerType`,
    tg.`Text`,
    40618
FROM `tbcmangos`.`trainer_greeting` tg
INNER JOIN `tbcmangos`.`creature_template` ct ON ct.`entry` = tg.`Entry`;

-- -----------------------------------------------------------------------------
-- creature_trainer (from vmangos.trainer_greeting + creature_template)
-- Maps: Entry -> CreatureID, Entry -> TrainerID, GossipMenuId -> MenuID
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`creature_trainer`
    (`CreatureID`, `TrainerID`, `MenuID`, `OptionID`)
SELECT
    tg.`Entry`, tg.`Entry`, ct.`GossipMenuId`, 0
FROM `tbcmangos`.`trainer_greeting` tg
INNER JOIN `tbcmangos`.`creature_template` ct ON ct.`entry` = tg.`Entry`;

-- -----------------------------------------------------------------------------
-- trainer_spell (from vmangos.npc_trainer and npc_trainer_template)
-- Maps: spell -> SpellId, spellcost -> MoneyCost, reqskill -> ReqSkillLine,
--       reqskillvalue -> ReqSkillRank, reqlevel -> ReqLevel
-- Adds: ReqAbility1/2/3 = 0
-- -----------------------------------------------------------------------------
-- First, delete spells that don't exist in vmangos
DELETE ts FROM `world`.`trainer_spell` ts
WHERE NOT EXISTS (
    SELECT 1 FROM `tbcmangos`.`npc_trainer` nt WHERE nt.`spell` = ts.`SpellId`
) AND NOT EXISTS (
    SELECT 1 FROM `tbcmangos`.`npc_trainer_template` ntt WHERE ntt.`spell` = ts.`SpellId`
);

-- Insert from npc_trainer (direct trainer spells)
REPLACE INTO `world`.`trainer_spell`
    (`TrainerId`, `SpellId`, `MoneyCost`, `ReqSkillLine`, `ReqSkillRank`,
     `ReqAbility1`, `ReqAbility2`, `ReqAbility3`, `ReqLevel`, `VerifiedBuild`)
SELECT
    `entry`, `spell`, `spellcost`, `reqskill`, `reqskillvalue`,
    0, 0, 0, `reqlevel`, 40618
FROM `tbcmangos`.`npc_trainer`;

-- Insert from npc_trainer_template (template-based trainer spells)
-- The Python looks up the creature's TrainerTemplateId and applies template spells
REPLACE INTO `world`.`trainer_spell`
    (`TrainerId`, `SpellId`, `MoneyCost`, `ReqSkillLine`, `ReqSkillRank`,
     `ReqAbility1`, `ReqAbility2`, `ReqAbility3`, `ReqLevel`, `VerifiedBuild`)
SELECT
    ct.`entry`, ntt.`spell`, ntt.`spellcost`, ntt.`reqskill`, ntt.`reqskillvalue`,
    0, 0, 0, ntt.`reqlevel`, 40618
FROM `tbcmangos`.`npc_trainer_template` ntt
INNER JOIN `tbcmangos`.`creature_template` ct ON ct.`TrainerTemplateId` = ntt.`entry`;
