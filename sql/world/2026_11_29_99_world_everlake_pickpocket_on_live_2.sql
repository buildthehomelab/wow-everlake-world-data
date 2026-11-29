-- Creatures that live rogues pick from but the realm gives nothing, or not the item: second pass.
-- 2026_11_29_99_world_everlake_pickpocket_on_live_2.sql: written by hand, not tried in game (2026-11-29).
--
-- Rechecked after 2026_11_28_95 and 2026_11_28_112 with their rules, against Wowhead Forever's pickpocketing tabs
-- (1,931 spawned creatures have one; Icy Veins records no pickpocketing).
--   a) No pickpocket table, 10 or more recorded picks: 29 creatures. Most had no tab when 2026_11_28_95 was written
--      (Timberling 2022 alone 142 picks). Mature Paletusk 255851 and Young Paletusk 258331 were in it, but
--      2026_11_23_08 had already put a Worn Junkbox row under their ids without pointing them at it, and 2026_11_28_95
--      only fills empty tables. Here those two adopt that table and get the rest of their rows.
--      18 of the 29 get a table: Timberling, Fleshflay Ravener, Blackthorne Adept and Cultist, both Paletusks, Wormwing
--      Harpy, Forgotten Soldier, Archmage Ataeric, Admiral Lamora, Mosshide Alpha, Magram Marauder, Hurley, Executioner
--      Morg, Foreman Thistlenettle, Burning Blade Invoker, Outcast Scout and Legashi Soulstealer. The other 11 have only
--      items seen once, or rows from under 10 picks.
--   b) A pickpocket table that lacks an item live gives in at least 10% of 50 or more picks: 9 items on 5 creatures, all
--      added. Grand Crusader Dathrohan 10812 (Hickory Pipe, Heavy Junkbox, Deep Fried Plantains, Alterac Swiss,
--      Homemade Cherry Pie), Vile Fin Tidecaller 1958 (Piece of Coral), Kegan Darkmar 2414 (Rag Doll), Syndicate
--      Smuggler 267065 (Empty Hip Flask) and Dragonmaw Soulbinder 271348 (Lucky Charm).
-- Wowhead files Heavy Junkbox 16885 under quest items on some pages; it is not one (item class 15), so it goes in.
-- Rows as the realm's other pickpocket tables: GroupId 0, chance = picks with the item / picks, stack sizes as Wowhead
-- shows; items seen once left out. Table id = the creature id. A creature's rows go in only while its PickPocketLootID
-- is 0 or its own id and no other creature points at that id; each row only while the item is not in it yet.
-- Every added row is recorded in everlake_import_rows. Never edit this file once it is deployed: a later fix is a new
-- file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_29_99_world_everlake_pickpocket_on_live_2.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_pp`;
CREATE TEMPORARY TABLE `everlake_pp` (`entry` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL, `chance` FLOAT NOT NULL,
  `mn` TINYINT UNSIGNED NOT NULL, `mx` TINYINT UNSIGNED NOT NULL, `note` VARCHAR(120) NOT NULL, PRIMARY KEY (`entry`, `item`));
INSERT INTO `everlake_pp` VALUES
(2022,785,1.408,1,1,'Wowhead Forever 2/142'),
(2022,2447,2.113,1,1,'Wowhead Forever 3/142'),
(249228,3419,9.259,1,1,'Wowhead Forever 10/108'),
(249228,3928,4.630,1,1,'Wowhead Forever 5/108'),
(249228,8948,9.259,1,1,'Wowhead Forever 10/108'),
(249228,16885,6.481,1,1,'Wowhead Forever 7/108'),
(264570,3928,3.571,1,1,'Wowhead Forever 3/84'),
(264570,5432,17.857,1,1,'Wowhead Forever 15/84'),
(264570,8950,2.381,1,1,'Wowhead Forever 2/84'),
(264570,8953,3.571,1,1,'Wowhead Forever 3/84'),
(264570,16885,5.952,1,1,'Wowhead Forever 5/84'),
(255851,3771,5.714,1,1,'Wowhead Forever 4/70'),
(255851,5429,12.857,1,1,'Wowhead Forever 9/70'),
(255851,16883,15.714,1,1,'Wowhead Forever 11/70'),
(249551,3928,3.571,1,1,'Wowhead Forever 2/56'),
(249551,5432,10.714,1,1,'Wowhead Forever 6/56'),
(249551,16885,5.357,1,1,'Wowhead Forever 3/56'),
(249220,5430,5.128,1,1,'Wowhead Forever 2/39'),
(249220,16885,5.128,1,1,'Wowhead Forever 2/39'),
(249247,3419,9.375,1,1,'Wowhead Forever 3/32'),
(249247,8948,15.625,1,1,'Wowhead Forever 5/32'),
(249247,16885,9.375,1,1,'Wowhead Forever 3/32'),
(258331,3771,6.667,1,1,'Wowhead Forever 2/30'),
(258331,5429,10.000,1,1,'Wowhead Forever 3/30'),
(258331,16883,10.000,1,1,'Wowhead Forever 3/30'),
(2120,16882,7.407,1,1,'Wowhead Forever 2/27'),
(257861,4601,9.524,1,1,'Wowhead Forever 2/21'),
(257861,5432,9.524,1,1,'Wowhead Forever 2/21'),
(1014,929,10.000,1,1,'Wowhead Forever 2/20'),
(1014,3770,15.000,1,1,'Wowhead Forever 3/20'),
(1014,16882,25.000,1,1,'Wowhead Forever 5/20'),
(262838,3771,12.500,1,1,'Wowhead Forever 2/16'),
(262838,16883,18.750,1,1,'Wowhead Forever 3/16'),
(258963,5432,26.667,1,1,'Wowhead Forever 4/15'),
(256891,5428,15.385,1,1,'Wowhead Forever 2/13'),
(626,4605,16.667,1,1,'Wowhead Forever 2/12'),
(626,5370,25.000,1,1,'Wowhead Forever 3/12'),
(4705,4544,25.000,1,1,'Wowhead Forever 3/12'),
(4705,16883,25.000,1,1,'Wowhead Forever 3/12'),
(254283,3771,16.667,1,1,'Wowhead Forever 2/12'),
(254283,5429,16.667,1,1,'Wowhead Forever 2/12'),
(236867,5430,20.000,1,1,'Wowhead Forever 2/10'),
(1958,5371,12.000,1,1,'Wowhead Forever 6/50'),
(2414,5433,17.647,1,1,'Wowhead Forever 9/51'),
(10812,5432,39.560,1,1,'Wowhead Forever 36/91'),
(10812,16885,23.077,1,1,'Wowhead Forever 21/91'),
(10812,8953,16.484,1,1,'Wowhead Forever 15/91'),
(10812,8932,13.187,1,1,'Wowhead Forever 12/91'),
(10812,8950,12.088,1,1,'Wowhead Forever 11/91'),
(267065,5431,14.474,1,1,'Wowhead Forever 11/76'),
(271348,5373,11.905,1,1,'Wowhead Forever 15/126');

-- creatures whose PickPocketLootID is 0 or their own id, with no other creature pointing at that id
DROP TEMPORARY TABLE IF EXISTS `everlake_pp_ok`;
CREATE TEMPORARY TABLE `everlake_pp_ok` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `setid` TINYINT NOT NULL);
INSERT INTO `everlake_pp_ok` (`entry`, `setid`)
SELECT d.`Entry`, IF(d.`PickPocketLootID` = 0, 1, 0) FROM `creature_template_difficulty` d
WHERE d.`DifficultyID` = 0 AND d.`PickPocketLootID` IN (0, d.`Entry`)
  AND d.`Entry` IN (SELECT DISTINCT p.`entry` FROM `everlake_pp` p)
  AND NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d2 WHERE d2.`PickPocketLootID` = d.`Entry` AND d2.`Entry` <> d.`Entry`);
-- each item only while the table lacks it
DELETE p FROM `everlake_pp` p
WHERE NOT EXISTS (SELECT 1 FROM `everlake_pp_ok` o WHERE o.`entry` = p.`entry`)
   OR EXISTS (SELECT 1 FROM `pickpocketing_loot_template` l WHERE l.`Entry` = p.`entry` AND l.`ItemType` = 0 AND l.`Item` = p.`item`);

INSERT INTO `pickpocketing_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT p.`entry`, 0, p.`item`, p.`chance`, 0, 1, 0, p.`mn`, p.`mx`, LEFT(p.`note`, 100) FROM `everlake_pp` p;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'pickpocketing_loot_template', p.`entry`, 0, p.`item`, 0, @EVERLAKE_FILE, p.`note` FROM `everlake_pp` p;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_difficulty', o.`entry`, 99, 0, 0, @EVERLAKE_FILE, 'PickPocketLootID 0 -> its own table (Wowhead Forever picks)'
FROM `everlake_pp_ok` o WHERE o.`setid` = 1 AND EXISTS (SELECT 1 FROM `pickpocketing_loot_template` l WHERE l.`Entry` = o.`entry`);
UPDATE `creature_template_difficulty` d JOIN `everlake_pp_ok` o ON o.`entry` = d.`Entry`
SET d.`PickPocketLootID` = d.`Entry`
WHERE d.`DifficultyID` = 0 AND o.`setid` = 1 AND EXISTS (SELECT 1 FROM `pickpocketing_loot_template` l WHERE l.`Entry` = o.`entry`);
DROP TEMPORARY TABLE `everlake_pp_ok`;
DROP TEMPORARY TABLE `everlake_pp`;

COMMIT;
