-- Field of Honor: Week 4 (96915), the fourth PvP Season Journey quest, was not on the realm; Weeks 1-3 (96912-96914) are.
-- 2026_11_29_60_world_everlake_field_of_honor_week_4.sql: written by hand.
--
-- From EG Link's live quest records (title, texts, flags, objective 475013, rewards 300 of currency 1792 and 75,000 of
-- currency 3468), QuestieDB's Forever fixes and player traces (giver and ender 267525, as for Weeks 1-3) and ForeverDB.net
-- (giver and ender). Its objective is the client's criteria tree 229468 "Complete Arathi Basin Battlegrounds" (3).
-- Everything else is written as Week 3 has it: level 60 (Weeks 1-3's quest_classic_level and
-- quest_template_classic_level rows), sound kits 890 / 878, Expansion -2. Zone: Arathi Basin (3358), EG Link's area.
-- No turn-in texts: no source records them. Weeks 5-10 (96916-96921) are in the client but nobody has seen them on live yet.
-- Game names and text belong to Blizzard Entertainment.
--
-- Each row is recorded in `everlake_import_rows`. Never edit this file once it is deployed: a later fix is a new file.
-- Running it again changes nothing.
CREATE TABLE IF NOT EXISTS `everlake_import_rows` (
  `tbl` varchar(64) NOT NULL COMMENT 'world table of the row',
  `k1` bigint NOT NULL COMMENT 'the row''s key, in the table''s primary key order',
  `k2` bigint NOT NULL DEFAULT '0',
  `k3` bigint NOT NULL DEFAULT '0',
  `k4` bigint NOT NULL DEFAULT '0',
  `file` varchar(200) NOT NULL COMMENT 'the update file that added the row',
  `note` varchar(255) NOT NULL DEFAULT '' COMMENT 'the sources that gave it',
  PRIMARY KEY (`tbl`, `k1`, `k2`, `k3`, `k4`),
  KEY `file` (`file`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Rows the Everlake world import added';
START TRANSACTION;
SET @everlake_add := (
    NOT EXISTS (SELECT 1 FROM `quest_template` WHERE `ID` = 96915)
    AND NOT EXISTS (SELECT 1 FROM `quest_objectives` WHERE `ID` = 475013 OR `QuestID` = 96915)
    AND NOT EXISTS (SELECT 1 FROM `everlake_import_rows` WHERE `tbl` = 'quest_template' AND `k1` = 96915)
    AND EXISTS (SELECT 1 FROM `creature_template` WHERE `entry` = 267525)
);

INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestSortID`, `RewardXPMultiplier`, `RewardMoneyMultiplier`,
    `RewardArtifactXPMultiplier`, `Flags`, `RewardCurrencyID1`, `RewardCurrencyQty1`, `RewardCurrencyID2`, `RewardCurrencyQty2`,
    `AcceptedSoundKitID`, `CompleteSoundKitID`, `AllowableRaces`, `Expansion`, `LogTitle`, `LogDescription`, `QuestDescription`,
    `VerifiedBuild`)
SELECT 96915, 2, 3358, 1, 1, 1, 36700160, 1792, 300, 3468, 75000, 890, 878, 18446744073709551615, -2,
    'Field of Honor: Week 4', 'Complete 3 Arathi Basin battles.',
    'How hard you can swing a blade or hurl a spell isn''t the only measure of a fighter. Their ability to take in the battlefield and change tactics on the fly is just as important.$B$BYou''ll need that and more for this next challenge. Do you have that in you?',
    0
WHERE @everlake_add;
INSERT INTO `quest_objectives` (`ID`, `QuestID`, `Type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`, `Flags`, `Visible`,
    `Description`, `VerifiedBuild`)
SELECT 475013, 96915, 14, 0, 0, 229468, 1, 32, 1, 'Complete 3 Arathi Basin Battlegrounds', 0 WHERE @everlake_add;
INSERT INTO `quest_classic_level` (`ID`, `QuestLevel`, `MinLevel`, `MaxLevel`)
SELECT 96915, 60, 60, 0 WHERE @everlake_add AND NOT EXISTS (SELECT 1 FROM `quest_classic_level` WHERE `ID` = 96915);
INSERT INTO `quest_template_classic_level` (`ID`, `LevelType`, `QuestLevel`)
SELECT 96915, 2, 60 WHERE @everlake_add AND NOT EXISTS (SELECT 1 FROM `quest_template_classic_level` WHERE `ID` = 96915);
INSERT INTO `creature_queststarter` (`id`, `quest`, `VerifiedBuild`)
SELECT 267525, 96915, 0 WHERE @everlake_add AND NOT EXISTS (SELECT 1 FROM `creature_queststarter` WHERE `id` = 267525 AND `quest` = 96915);
INSERT INTO `creature_questender` (`id`, `quest`, `VerifiedBuild`)
SELECT 267525, 96915, 0 WHERE @everlake_add AND NOT EXISTS (SELECT 1 FROM `creature_questender` WHERE `id` = 267525 AND `quest` = 96915);

INSERT INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `file`, `note`)
SELECT x.`tbl`, x.`k1`, x.`k2`, '2026_11_29_60_world_everlake_field_of_honor_week_4.sql', x.`note`
FROM (
    SELECT 'quest_template' `tbl`, 96915 `k1`, 0 `k2`, 'seen-live: eglink' `note`
    UNION ALL SELECT 'quest_objectives', 475013, 0, 'seen-live: eglink'
    UNION ALL SELECT 'quest_classic_level', 96915, 0, 'as Weeks 1-3'
    UNION ALL SELECT 'quest_template_classic_level', 96915, 2, 'as Weeks 1-3'
    UNION ALL SELECT 'creature_queststarter', 267525, 96915, 'seen-live: questie traces, foreverdb'
    UNION ALL SELECT 'creature_questender', 267525, 96915, 'seen-live: questie traces, foreverdb'
) x
WHERE @everlake_add;
COMMIT;
