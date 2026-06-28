-- =============================================================================
-- 01_misc.sql
-- Equivalent to: importer/misc.py -> Import()
-- Imports: page_text, game_weather, points_of_interest
-- =============================================================================

USE `world`;

-- -----------------------------------------------------------------------------
-- page_text (from vmangos.page_text)
-- Maps: entry -> ID, text -> Text, next_page -> NextPageID
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`page_text`
    (`ID`, `Text`, `NextPageID`, `PlayerConditionID`, `Flags`, `VerifiedBuild`)
SELECT
    `entry`,
    `text`,
    `next_page`,
    0,
    0,
    40618
FROM `tbcmangos`.`page_text`;

-- For existing records, update only the mutable fields (Text, NextPageID, VerifiedBuild)
-- This handles the case where the Trinity DB already has page_text entries
UPDATE `world`.`page_text` AS tri
INNER JOIN `tbcmangos`.`page_text` AS vm ON tri.`ID` = vm.`entry`
SET
    tri.`Text` = vm.`text`,
    tri.`NextPageID` = vm.`next_page`,
    tri.`VerifiedBuild` = 40618;

-- -----------------------------------------------------------------------------
-- game_weather (from vmangos.game_weather)
-- Maps directly, adds empty ScriptName
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`game_weather`
    (`zone`, `spring_rain_chance`, `spring_snow_chance`, `spring_storm_chance`,
     `summer_rain_chance`, `summer_snow_chance`, `summer_storm_chance`,
     `fall_rain_chance`, `fall_snow_chance`, `fall_storm_chance`,
     `winter_rain_chance`, `winter_snow_chance`, `winter_storm_chance`,
     `ScriptName`)
SELECT
    `zone`, `spring_rain_chance`, `spring_snow_chance`, `spring_storm_chance`,
    `summer_rain_chance`, `summer_snow_chance`, `summer_storm_chance`,
    `fall_rain_chance`, `fall_snow_chance`, `fall_storm_chance`,
    `winter_rain_chance`, `winter_snow_chance`, `winter_storm_chance`,
    ''
FROM `tbcmangos`.`game_weather`;

-- Update existing records
UPDATE `world`.`game_weather` AS tri
INNER JOIN `tbcmangos`.`game_weather` AS vm ON tri.`zone` = vm.`zone`
SET
    tri.`spring_rain_chance` = vm.`spring_rain_chance`,
    tri.`spring_snow_chance` = vm.`spring_snow_chance`,
    tri.`spring_storm_chance` = vm.`spring_storm_chance`,
    tri.`summer_rain_chance` = vm.`summer_rain_chance`,
    tri.`summer_snow_chance` = vm.`summer_snow_chance`,
    tri.`summer_storm_chance` = vm.`summer_storm_chance`,
    tri.`fall_rain_chance` = vm.`fall_rain_chance`,
    tri.`fall_snow_chance` = vm.`fall_snow_chance`,
    tri.`fall_storm_chance` = vm.`fall_storm_chance`,
    tri.`winter_rain_chance` = vm.`winter_rain_chance`,
    tri.`winter_snow_chance` = vm.`winter_snow_chance`,
    tri.`winter_storm_chance` = vm.`winter_storm_chance`,
    tri.`ScriptName` = '';

-- -----------------------------------------------------------------------------
-- points_of_interest (from vmangos.points_of_interest)
-- Maps: entry -> ID, x -> PositionX, y -> PositionY, icon -> Icon,
--       flags -> Flags, data -> Importance, icon_name -> Name
-- -----------------------------------------------------------------------------
REPLACE INTO `world`.`points_of_interest`
    (`ID`, `PositionX`, `PositionY`, `PositionZ`, `Icon`, `Flags`,
     `Importance`, `Name`, `VerifiedBuild`)
SELECT
    `entry`, `x`, `y`, 0, `icon`, `flags`, `data`, `icon_name`, 40618
FROM `tbcmangos`.`points_of_interest`;

-- Update existing records
UPDATE `world`.`points_of_interest` AS tri
INNER JOIN `tbcmangos`.`points_of_interest` AS vm ON tri.`ID` = vm.`entry`
SET
    tri.`PositionX` = vm.`x`,
    tri.`PositionY` = vm.`y`,
    tri.`PositionZ` = 0,
    tri.`Icon` = vm.`icon`,
    tri.`Flags` = vm.`flags`,
    tri.`Importance` = vm.`data`,
    tri.`Name` = vm.`icon_name`,
    tri.`VerifiedBuild` = 40618;
