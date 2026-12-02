-- Quests and items the Forever tracker listed as missing or incomplete on 2 December 2026, where its sources say how live has them.
-- 2026_12_02_20_world_everlake_tracker_gaps_december.sql: written by hand, not tried in game (2026-12-02).
--
--  * Field of Honor: Week 5 (96916), new in client 71139. Title, texts and rewards: Wowhead Forever (300 Honor, 750 Rank
--    Points). Objective: the client's criteria tree 229470 "Kills in Arathi Basin" (25), in the same series as Weeks 1, 3
--    and 4 (229464, 229466, 229468). Giver and ender 267525: ForeverDB.net's player records. The rest as Week 4.
--    INFERRED: objective id 475014, the one after Weeks 3 and 4's 475012 and 475013. No source records turn-in texts.
--  * Chogg'Zac (256899), whose head Twilight No More! (95427) and Cut Off the Heads (95562) ask for, stood nowhere since the
--    core's 2026_11_27_41 took out his only spawn, because one live capture of 9 minutes did not see him. EG Link recorded
--    him there on builds 70959 and 71037: the middle of those records; height from the server's maps. Respawn as it was.
--  * Six rare creatures that stand on the realm each lacked one Forever item: Wowhead Forever's drop counts (2 to 9 recorded
--    kills, so the chances are rough); Questie records the same six drops.
--  * Money in Big Bag o' Gold and Jang's three bags of coins, which opened empty. Wowhead: 5 gold; 148, 761 and 1521 copper
--    on average. The bags' ranges are around those averages and reach the amounts players report (80 to 234; 1685 to 1726);
--    nobody reports the middle bag's, so its range is INFERRED.
--  * Message in a Bottle (274974): Jang has not sold it on live since 15 November 2026 (Wowhead: not available to players).
--  * Grant's Shield (79362) and Silvia's Sword (79363): shaman quests of both sides (Wowhead; EG Link recorded Horde and
--    Alliance players with them), kept to the Alliance here. Bath'rah the Windwatcher also takes Grant's Shield (Wowhead).
--
-- Every added row is recorded in `everlake_import_rows`. Never edit this file once it is deployed: a later fix is a new file.
-- Running it again changes nothing. Game names and text belong to Blizzard Entertainment.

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

-- Field of Honor: Week 5
SET @everlake_add := (
    NOT EXISTS (SELECT 1 FROM `quest_template` WHERE `ID` = 96916)
    AND NOT EXISTS (SELECT 1 FROM `quest_objectives` WHERE `ID` = 475014 OR `QuestID` = 96916)
    AND NOT EXISTS (SELECT 1 FROM `everlake_import_rows` WHERE `tbl` = 'quest_template' AND `k1` = 96916)
    AND EXISTS (SELECT 1 FROM `creature_template` WHERE `entry` = 267525)
);
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestSortID`, `RewardXPMultiplier`, `RewardMoneyMultiplier`,
    `RewardArtifactXPMultiplier`, `Flags`, `RewardCurrencyID1`, `RewardCurrencyQty1`, `RewardCurrencyID2`, `RewardCurrencyQty2`,
    `AcceptedSoundKitID`, `CompleteSoundKitID`, `AllowableRaces`, `Expansion`, `LogTitle`, `LogDescription`, `QuestDescription`,
    `VerifiedBuild`)
SELECT 96916, 2, 3358, 1, 1, 1, 36700160, 1792, 300, 3468, 75000, 890, 878, 18446744073709551615, -2,
    'Field of Honor: Week 5', 'Kill 25 players of the enemy faction in Arathi Basin.',
    'Different scenery, same wetwork. Let''s test your, uh... consistency.', 0
WHERE @everlake_add;
INSERT INTO `quest_objectives` (`ID`, `QuestID`, `Type`, `Order`, `StorageIndex`, `ObjectID`, `Amount`, `Flags`, `Visible`,
    `Description`, `VerifiedBuild`)
SELECT 475014, 96916, 14, 0, 0, 229470, 1, 32, 1, 'Kill 25 players in Arathi Basin', 0 WHERE @everlake_add;
INSERT INTO `quest_classic_level` (`ID`, `QuestLevel`, `MinLevel`, `MaxLevel`)
SELECT 96916, 60, 60, 0 WHERE @everlake_add AND NOT EXISTS (SELECT 1 FROM `quest_classic_level` WHERE `ID` = 96916);
INSERT INTO `quest_template_classic_level` (`ID`, `LevelType`, `QuestLevel`)
SELECT 96916, 2, 60 WHERE @everlake_add AND NOT EXISTS (SELECT 1 FROM `quest_template_classic_level` WHERE `ID` = 96916);
INSERT INTO `creature_queststarter` (`id`, `quest`, `VerifiedBuild`)
SELECT 267525, 96916, 0 WHERE @everlake_add AND NOT EXISTS (SELECT 1 FROM `creature_queststarter` WHERE `id` = 267525 AND `quest` = 96916);
INSERT INTO `creature_questender` (`id`, `quest`, `VerifiedBuild`)
SELECT 267525, 96916, 0 WHERE @everlake_add AND NOT EXISTS (SELECT 1 FROM `creature_questender` WHERE `id` = 267525 AND `quest` = 96916);
INSERT INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `file`, `note`)
SELECT x.`tbl`, x.`k1`, x.`k2`, '2026_12_02_20_world_everlake_tracker_gaps_december.sql', x.`note`
FROM (
    SELECT 'quest_template' `tbl`, 96916 `k1`, 0 `k2`, 'seen-live: wowhead' `note`
    UNION ALL SELECT 'quest_objectives', 475014, 0, 'client criteria tree 229470; id inferred'
    UNION ALL SELECT 'quest_classic_level', 96916, 0, 'as Week 4'
    UNION ALL SELECT 'quest_template_classic_level', 96916, 2, 'as Week 4'
    UNION ALL SELECT 'creature_queststarter', 267525, 96916, 'seen-live: foreverdb'
    UNION ALL SELECT 'creature_questender', 267525, 96916, 'seen-live: foreverdb'
) x
WHERE @everlake_add;

-- Chogg'Zac
SET @everlake_add := (
    EXISTS (SELECT 1 FROM `creature_template` WHERE `entry` = 256899)
    AND NOT EXISTS (SELECT 1 FROM `creature` WHERE `id` = 256899 OR `guid` = 920020500)
    AND NOT EXISTS (SELECT 1 FROM `everlake_import_rows` WHERE `tbl` = 'creature' AND `k1` = 920020500)
);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnDifficulties`, `phaseUseFlags`, `PhaseId`, `PhaseGroup`,
    `terrainSwapMap`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`,
    `wander_distance`, `currentwaypoint`, `curHealthPct`, `MovementType`, `npcflag`, `unit_flags`, `unit_flags2`, `unit_flags3`,
    `ScriptName`, `StringId`, `VerifiedBuild`)
SELECT 920020500, 256899, 0, 16591, 0, '0', 0, 0, 0, -1, 0, 0, -8123.8, -4068.2, 19.75, 0, 720, 5, 0, 100, 1, NULL, NULL, NULL,
    NULL, '', NULL, 0
WHERE @everlake_add;
INSERT INTO `everlake_import_rows` (`tbl`, `k1`, `file`, `note`)
SELECT 'creature', 920020500, '2026_12_02_20_world_everlake_tracker_gaps_december.sql', 'eglink@70959, @71037 positions; height from maps'
WHERE @everlake_add;

-- One Forever item each for six rares
DROP TEMPORARY TABLE IF EXISTS `everlake_tg`;
CREATE TEMPORARY TABLE `everlake_tg` (`creature` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL, `chance` FLOAT NOT NULL,
    `note` VARCHAR(120) NOT NULL, PRIMARY KEY (`creature`)) ENGINE=InnoDB;
INSERT INTO `everlake_tg` (`creature`, `item`, `chance`, `note`) VALUES
(1838, 278570, 25, 'Scarlet Interrogator: Mardenholde Armbands, Wowhead 1 of 4'),
(2751, 282551, 11.11, 'War Golem: Golem Fist, Wowhead 1 of 9'),
(2850, 282557, 50, 'Broken Tooth: Broken Tooth''s Flayed Hide, Wowhead 1 of 2'),
(9602, 282071, 25, 'Hahk''Zor: Shin Slicers, Wowhead 1 of 4'),
(10196, 284257, 50, 'General Colbatann: Icesworn Decapitator, Wowhead 2 of 4'),
(14474, 286590, 50, 'Zora: Silithid Queen''s Husk, Wowhead 1 of 2');
DELETE g FROM `everlake_tg` g
WHERE EXISTS (SELECT 1 FROM `creature_loot_template` l WHERE l.`Entry` = g.`creature` AND l.`Item` = g.`item`)
   OR NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d
                  WHERE d.`Entry` = g.`creature` AND d.`DifficultyID` = 0 AND d.`LootID` = g.`creature`)
   OR EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`LootID` = g.`creature` AND d.`Entry` <> g.`creature`)
   OR EXISTS (SELECT 1 FROM `everlake_import_rows` r
              WHERE r.`tbl` = 'creature_loot_template' AND r.`k1` = g.`creature` AND r.`k3` = g.`item`);
INSERT INTO `creature_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`,
    `MaxCount`, `Comment`)
SELECT `creature`, 0, `item`, `chance`, 0, 1, 0, 1, 1, 'Wowhead 2026-12-02 (few kills)' FROM `everlake_tg`;
INSERT INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `file`, `note`)
SELECT 'creature_loot_template', `creature`, 0, `item`, '2026_12_02_20_world_everlake_tracker_gaps_december.sql', `note`
FROM `everlake_tg`;
DROP TEMPORARY TABLE `everlake_tg`;

-- Money in the bags: Big Bag o' Gold, Handful of Coins, Small Bag of Coins, Hefty Sack of Coins
INSERT IGNORE INTO `item_template_addon` (`Id`) VALUES (243299), (276278), (276279), (276280);
UPDATE `item_template_addon` SET `MinMoneyLoot` = 50000, `MaxMoneyLoot` = 50000
WHERE `Id` = 243299 AND `MinMoneyLoot` = 0 AND `MaxMoneyLoot` = 0;
UPDATE `item_template_addon` SET `MinMoneyLoot` = 62, `MaxMoneyLoot` = 234
WHERE `Id` = 276278 AND `MinMoneyLoot` = 0 AND `MaxMoneyLoot` = 0;
UPDATE `item_template_addon` SET `MinMoneyLoot` = 658, `MaxMoneyLoot` = 864
WHERE `Id` = 276279 AND `MinMoneyLoot` = 0 AND `MaxMoneyLoot` = 0;
UPDATE `item_template_addon` SET `MinMoneyLoot` = 1316, `MaxMoneyLoot` = 1726
WHERE `Id` = 276280 AND `MinMoneyLoot` = 0 AND `MaxMoneyLoot` = 0;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `file`, `note`) VALUES
('item_template_addon', 243299, '2026_12_02_20_world_everlake_tracker_gaps_december.sql', 'money: wowhead worth'),
('item_template_addon', 276278, '2026_12_02_20_world_everlake_tracker_gaps_december.sql', 'money: wowhead worth, comments'),
('item_template_addon', 276279, '2026_12_02_20_world_everlake_tracker_gaps_december.sql', 'money: wowhead worth, range inferred'),
('item_template_addon', 276280, '2026_12_02_20_world_everlake_tracker_gaps_december.sql', 'money: wowhead worth, comments');

-- Message in a Bottle
DELETE FROM `npc_vendor` WHERE `entry` = 15078 AND `item` = 274974 AND `ExtendedCost` = 11646;

-- Grant's Shield and Silvia's Sword
UPDATE `quest_template` SET `AllowableRaces` = 18446744073709551615
WHERE `ID` IN (79362, 79363) AND `AllowableRaces` = 6130900294268439629;
UPDATE `quest_template_addon` SET `AllowableClasses` = 64 WHERE `ID` = 79362 AND `AllowableClasses` = 0;
SET @everlake_add := (
    EXISTS (SELECT 1 FROM `quest_template` WHERE `ID` = 79362)
    AND NOT EXISTS (SELECT 1 FROM `creature_questender` WHERE `id` = 6176 AND `quest` = 79362)
    AND NOT EXISTS (SELECT 1 FROM `everlake_import_rows` WHERE `tbl` = 'creature_questender' AND `k1` = 6176 AND `k2` = 79362)
);
INSERT INTO `creature_questender` (`id`, `quest`, `VerifiedBuild`) SELECT 6176, 79362, 0 WHERE @everlake_add;
INSERT INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `file`, `note`)
SELECT 'creature_questender', 6176, 79362, '2026_12_02_20_world_everlake_tracker_gaps_december.sql', 'seen-live: wowhead'
WHERE @everlake_add;

COMMIT;
