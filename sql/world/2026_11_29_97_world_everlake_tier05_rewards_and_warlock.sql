-- Tier 0.5 (Dungeon Set 2) quest chain matched to live: no doubled rewards, the Alliance warlock's "Anthion's Parting
-- Words", and Bodley's Unfortunate Fate given by live's Deliana and Mokvar.
-- 2026_11_29_97_world_everlake_tier05_rewards_and_warlock.sql: written by hand from the tracker's kept facts, not tried
-- in game (2026-11-29).
--
-- a) Doubled rewards. For the single-set classes (hunter, rogue, warlock) live's 841xx quests hand the armour pieces
--    over directly: EG Link's 71139 quest records give "items" and no "choices" for 84164, 84168, 84169, 84175, 84177,
--    84180, 84184, 84188, 84191, 84196, 84200, 84209 (Icy Veins' Forever records agree). The realm gives those pieces
--    AND a choice of the set box that holds the same pieces (227341, 227348, 227354, 227366, 227373, 227379, 227388,
--    227395, 227401; filled by 2026_11_23_16), so each turn-in paid out twice. The box choice goes, here and on the
--    three twins EG Link has no 71139 record for (84172, 84193, 84201: the other faction's copy of the same quest gives
--    items only). Classes with several sets (druid, paladin, priest, shaman, warrior) keep their box choices: EG Link
--    lists those boxes as choices. Mage quests never had a box.
-- b) 84185, the Alliance warlock's "Anthion's Parting Words" (Anthion Harmon 16016 -> Deliana 230319), was missing,
--    so Alliance warlocks could not upgrade their Dreadmist Sandals, Leggings and Mantle. From EG Link's 70959-71091
--    records and Icy Veins' Forever record (the same fields): objectives 451988-451990 (16704, 16699, 16701), rewards
--    226908, 226910, 226912, start item 22047, level 60 (min 58), zone Ironforge 1537, Alliance races, XP difficulty 7
--    with multiplier 2, next quest 8960; Wowhead Forever names 16016 as giver and 230319 as ender. Other columns are
--    copied from the Horde copy 84193 (INFERRED). Class (warlock) and chain (after The Challenge 9015) as 84193.
--    Request and reward texts are those of the Alliance rogue copy 84184 (Icy Veins' dialog record for 84184; none
--    exists for 84185, INFERRED).
-- c) Bodley's Unfortunate Fate 8960 (to Bodley) was given only by the old Deliana 16013, who stands nowhere on the
--    realm. Wowhead Forever, Icy Veins and QuestieDB all name live's Deliana 230319 and Mokvar 230317 as its givers.
-- d) Every live "Anthion's Parting Words" leads to 8960 (EG Link nextQuestId, both factions). The Horde copies 84187-
--    84194 and 97413 pointed at 9032 instead, so a Horde player who finished them could never take 8960 (it requires one
--    of the quests that name it as next). They now point at 8960. The old copies 8957 and 9016-9022 are left alone.
--
-- Rows change only while they still hold what this file expects. Every added row and every change is recorded in
-- everlake_import_rows. Never edit this file once it is deployed: a later fix is a new file. Running it again changes
-- nothing. Game text belongs to Blizzard Entertainment.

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
SET @EVERLAKE_FILE := '2026_11_29_97_world_everlake_tier05_rewards_and_warlock.sql';

START TRANSACTION;

-- a) doubled rewards: drop the box choice where the quest already gives the box's pieces
DROP TEMPORARY TABLE IF EXISTS `everlake_t05_box`;
CREATE TEMPORARY TABLE `everlake_t05_box` (`quest` INT UNSIGNED NOT NULL PRIMARY KEY, `box` INT UNSIGNED NOT NULL,
  `note` VARCHAR(60) NOT NULL);
INSERT INTO `everlake_t05_box` VALUES
(84164, 227341, 'EG Link 71139 items only'), (84172, 227341, 'twin 84164 items only'),
(84168, 227348, 'EG Link 71139 items only'), (84175, 227348, 'EG Link 71139 items only'),
(84169, 227354, 'EG Link 71139 items only'), (84177, 227354, 'EG Link 71139 items only'),
(84180, 227366, 'EG Link 71139 items only'), (84188, 227366, 'EG Link 71139 items only'),
(84184, 227373, 'EG Link 71139 items only'), (84191, 227373, 'EG Link 71139 items only'),
(84193, 227379, 'twin 84185 items only'),
(84196, 227388, 'EG Link 71139 items only'),
(84200, 227395, 'EG Link 71139 items only'),
(84201, 227401, 'twin 84209 items only'), (84209, 227401, 'EG Link 71139 items only');
DELETE b FROM `everlake_t05_box` b
WHERE NOT EXISTS (SELECT 1 FROM `quest_template` q WHERE q.`ID` = b.`quest` AND q.`RewardChoiceItemID1` = b.`box`
                  AND q.`RewardItem1` <> 0 AND q.`RewardChoiceItemID2` = 0);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'quest_template', b.`quest`, 97, 0, 0, @EVERLAKE_FILE,
       CONCAT('RewardChoiceItemID1 ', b.`box`, ' -> 0 (', b.`note`, ')') FROM `everlake_t05_box` b;
UPDATE `quest_template` q JOIN `everlake_t05_box` b ON b.`quest` = q.`ID`
SET q.`RewardChoiceItemID1` = 0, q.`RewardChoiceItemQuantity1` = 0, q.`RewardChoiceItemDisplayID1` = 0;
DROP TEMPORARY TABLE `everlake_t05_box`;

-- b) 84185 Anthion's Parting Words (Alliance warlock)
SET @NOTE := 'EG Link 70959-71091 + Icy Veins quest 84185; giver/ender Wowhead Forever';
SET @MISSING := (SELECT COUNT(*) = 0 FROM `quest_template` WHERE `ID` = 84185)
            AND (SELECT COUNT(*) = 1 FROM `quest_template` WHERE `ID` = 84193);

DROP TEMPORARY TABLE IF EXISTS `everlake_t05_quest`;
CREATE TEMPORARY TABLE `everlake_t05_quest` SELECT * FROM `quest_template` WHERE `ID` = 84193 AND @MISSING;
UPDATE `everlake_t05_quest` SET `ID` = 84185, `QuestSortID` = 1537, `RewardXPDifficulty` = 7, `RewardXPMultiplier` = 2,
  `StartItem` = 22047, `Flags` = 0, `RewardItem1` = 226908, `RewardAmount1` = 1, `RewardItem2` = 226910, `RewardAmount2` = 1,
  `RewardItem3` = 226912, `RewardAmount3` = 1, `RewardChoiceItemID1` = 0, `RewardChoiceItemQuantity1` = 0,
  `RewardChoiceItemDisplayID1` = 0, `AllowableRaces` = 6130900294268439629,
  `LogDescription` = 'Return to Deliana in Ironforge with a set of Dreadmist Sandals, Dreadmist Leggings and Dreadmist Mantle.',
  `QuestDescription` = 'Valthalak''s soul was stored in this amulet.  In our greed we foolishly split it into three parts, not knowing the curse that would await us.$B$BThe only way to stop Valthalak''s spell is to put the medallion back together.  Return to Deliana and tell her that Bodley is her only hope for finding the remaining pieces.  Speak to her about any rewards you''ve arranged for.$B$BI, for once, shall rest in peace.  I wish you the best of luck; you shall need every bit of it!',
  `VerifiedBuild` = 0;
INSERT INTO `quest_template` SELECT * FROM `everlake_t05_quest`;
DROP TEMPORARY TABLE `everlake_t05_quest`;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `file`, `note`)
SELECT 'quest_template', 84185, @EVERLAKE_FILE, CONCAT(@NOTE, '; other columns INFERRED from 84193') FROM DUAL WHERE @MISSING;

INSERT INTO `quest_objectives` (`ID`, `QuestID`, `Type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`, `Flags`, `Description`, `VerifiedBuild`)
SELECT 451988, 84185, 1, 0, 0, 16704, 1, 32, '', 0 FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `quest_objectives` WHERE `ID` = 451988)
UNION ALL
SELECT 451989, 84185, 1, 1, 1, 16699, 1, 32, '', 0 FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `quest_objectives` WHERE `ID` = 451989)
UNION ALL
SELECT 451990, 84185, 1, 2, 2, 16701, 1, 32, '', 0 FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `quest_objectives` WHERE `ID` = 451990);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `file`, `note`)
SELECT 'quest_objectives', o.`ID`, @EVERLAKE_FILE, @NOTE FROM `quest_objectives` o WHERE @MISSING AND o.`QuestID` = 84185;

INSERT INTO `quest_classic_level` (`ID`, `QuestLevel`, `MinLevel`, `MaxLevel`)
SELECT 84185, 60, 58, 0 FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `quest_classic_level` WHERE `ID` = 84185);
INSERT INTO `quest_template_classic_level` (`ID`, `LevelType`, `QuestLevel`)
SELECT 84185, 2, 60 FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `quest_template_classic_level` WHERE `ID` = 84185);
INSERT INTO `quest_template_addon` (`ID`, `AllowableClasses`, `PrevQuestID`, `NextQuestID`)
SELECT 84185, 256, 9015, 8960 FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `quest_template_addon` WHERE `ID` = 84185);
INSERT INTO `quest_request_items` (`ID`, `CompletionText`, `VerifiedBuild`)
SELECT 84185, 'You''re back, $N.  You must tell me all about what you''ve found out.  But first let us arrange for your reward.', 0
FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `quest_request_items` WHERE `ID` = 84185);
INSERT INTO `quest_offer_reward` (`ID`, `RewardText`, `VerifiedBuild`)
SELECT 84185, 'I can''t believe our lives are all but forfeit all because of a stupid medallion!  And you''re sure Anthion mentioned Bodley?$B$BWell, you''ve done your job so let''s get your reward out of the way.', 0
FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `quest_offer_reward` WHERE `ID` = 84185);
INSERT INTO `creature_queststarter` (`id`, `quest`, `VerifiedBuild`)
SELECT 16016, 84185, 0 FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `creature_queststarter` WHERE `id` = 16016 AND `quest` = 84185);
INSERT INTO `creature_questender` (`id`, `quest`, `VerifiedBuild`)
SELECT 230319, 84185, 0 FROM DUAL WHERE @MISSING AND NOT EXISTS (SELECT 1 FROM `creature_questender` WHERE `id` = 230319 AND `quest` = 84185);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `file`, `note`)
SELECT 'quest_classic_level', 84185, 0, @EVERLAKE_FILE, @NOTE FROM DUAL WHERE @MISSING
UNION ALL
SELECT 'quest_template_classic_level', 84185, 2, @EVERLAKE_FILE, @NOTE FROM DUAL WHERE @MISSING
UNION ALL
SELECT 'quest_template_addon', 84185, 0, @EVERLAKE_FILE, 'INFERRED: warlock class and chain of the Horde copy 84193; next 8960 EG Link' FROM DUAL WHERE @MISSING
UNION ALL
SELECT 'quest_request_items', 84185, 0, @EVERLAKE_FILE, 'INFERRED: Icy Veins dialog of the Alliance rogue copy 84184' FROM DUAL WHERE @MISSING
UNION ALL
SELECT 'quest_offer_reward', 84185, 0, @EVERLAKE_FILE, 'INFERRED: Icy Veins dialog of the Alliance rogue copy 84184' FROM DUAL WHERE @MISSING
UNION ALL
SELECT 'creature_queststarter', 16016, 84185, @EVERLAKE_FILE, 'Wowhead Forever giver' FROM DUAL WHERE @MISSING
UNION ALL
SELECT 'creature_questender', 230319, 84185, @EVERLAKE_FILE, 'Wowhead Forever ender' FROM DUAL WHERE @MISSING;

-- c) Bodley's Unfortunate Fate from live's Deliana and Mokvar
SET @NEW_DELIANA := (SELECT COUNT(*) = 0 FROM `creature_queststarter` WHERE `id` = 230319 AND `quest` = 8960)
                AND (SELECT COUNT(*) = 1 FROM `quest_template` WHERE `ID` = 8960);
SET @NEW_MOKVAR := (SELECT COUNT(*) = 0 FROM `creature_queststarter` WHERE `id` = 230317 AND `quest` = 8960)
               AND (SELECT COUNT(*) = 1 FROM `quest_template` WHERE `ID` = 8960);
INSERT INTO `creature_queststarter` (`id`, `quest`, `VerifiedBuild`)
SELECT 230319, 8960, 0 FROM DUAL WHERE @NEW_DELIANA
UNION ALL
SELECT 230317, 8960, 0 FROM DUAL WHERE @NEW_MOKVAR;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `file`, `note`)
SELECT 'creature_queststarter', 230319, 8960, @EVERLAKE_FILE, 'Wowhead Forever + Icy Veins + QuestieDB giver' FROM DUAL WHERE @NEW_DELIANA
UNION ALL
SELECT 'creature_queststarter', 230317, 8960, @EVERLAKE_FILE, 'Wowhead Forever + Icy Veins + QuestieDB giver' FROM DUAL WHERE @NEW_MOKVAR;

-- d) Horde Anthion's Parting Words lead to 8960, as live's do
DROP TEMPORARY TABLE IF EXISTS `everlake_t05_next`;
CREATE TEMPORARY TABLE `everlake_t05_next` (`quest` INT UNSIGNED NOT NULL PRIMARY KEY);
INSERT INTO `everlake_t05_next` VALUES (84187), (84188), (84189), (84190), (84191), (84192), (84193), (84194), (97413);
DELETE n FROM `everlake_t05_next` n
WHERE NOT EXISTS (SELECT 1 FROM `quest_template_addon` a WHERE a.`ID` = n.`quest` AND a.`NextQuestID` = 9032);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'quest_template_addon', n.`quest`, 97, 0, 0, @EVERLAKE_FILE, 'NextQuestID 9032 -> 8960 (EG Link nextQuestId)'
FROM `everlake_t05_next` n;
UPDATE `quest_template_addon` a JOIN `everlake_t05_next` n ON n.`quest` = a.`ID` SET a.`NextQuestID` = 8960;
DROP TEMPORARY TABLE `everlake_t05_next`;

COMMIT;
