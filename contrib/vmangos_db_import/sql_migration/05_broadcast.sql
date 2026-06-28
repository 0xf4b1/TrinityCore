-- =============================================================================
-- 05_broadcast.sql
-- Equivalent to: importer/broadcast.py -> Import()
-- Imports: broadcast_text (into hotfixes DB)
-- Note: The CSV import (BroadcastTexts1.csv) is not included here as it requires
-- file-level access. Run that separately if needed.
-- =============================================================================

USE `hotfixes`;

-- -----------------------------------------------------------------------------
-- broadcast_text from vmangos.broadcast_text -> hotfixes.broadcast_text
-- Maps: Id -> ID, Text -> Text, Text1 -> Text1, LanguageID -> LanguageID,
--       SoundEntriesID1 -> SoundKitID1, EmoteID1/2/3, EmoteDelay1/2/3
-- -----------------------------------------------------------------------------
REPLACE INTO `hotfixes`.`broadcast_text`
    (`Text`, `Text1`, `ID`, `LanguageID`, `ConditionID`, `EmotesID`, `Flags`,
     `ChatBubbleDurationMs`, `VoiceOverPriorityID`, `SoundKitID1`, `SoundKitID2`,
     `EmoteID1`, `EmoteID2`, `EmoteID3`,
     `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`,
     `VerifiedBuild`)
SELECT
    `Text`, `Text1`, `Id`, `LanguageID`, 0, 0, 0, 0, 0,
    `SoundEntriesID1`, 0,
    `EmoteID1`, `EmoteID2`, `EmoteID3`,
    `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`,
    40618
FROM `tbcmangos`.`broadcast_text`;
