-- Creatures whose loot table lacks an item they drop often on live.
-- 2026_11_28_106_world_everlake_creature_loot_items_on_live.sql: written by hand, not tried in game (2026-11-28).
--
-- 2026_11_28_60 gave loot to spawned creatures with none. This checks the rest: every spawned creature with a loot table
-- (4,689; none points at an empty table) against Wowhead Forever's drop tabs. An item counts as missing when live drops it
-- in at least 10% of 50 or more kills and the realm's table cannot give it, directly or through its reference tables
-- (5 levels deep). That leaves 336 items on 199 creatures, kept only where a second source agrees:
--   a) Icy Veins has the creature with 30 or more kills: the item must drop there at no less than 40% of Wowhead's rate.
--      51 items on 21 creatures pass. Of the rest, 59 fail: mostly leather (Light, Medium, Heavy) on Wailing Caverns,
--      Shadowfang Keep and Razorfen beasts, which Icy Veins drops in 0.1% of kills: Wowhead counts it from skinning.
--   b) Icy Veins has too few kills: Wowhead alone, with 100 or more kills, no leather and no quest items (those were
--      2026_11_28_90's). 112 items on 64 creatures.
-- What goes in (163 rows on 85 creatures): the small bags Forever's rares drop (Small Red Pouch 805, Small Blue Pouch 828,
-- Small Black Pouch 5571 and Small Green Pouch 5572, 10% to 25% each, on 27 rares such as Bjarn, Morgaine the Sly,
-- Matriarch Bristlefur and the 2761xx rares), cloth (Linen on the Scarlet Converts and Rattlecage Skeletons, about 28%
-- of 66,000 kills; Silk, Mageweave and Runecloth on Forever's Dreamfire, Legashi, Deadwood and Eastgrotto mobs), beast
-- parts and meat, Dreamscale on the Nightmare dragons, Blue Dragonscale on Azuregos, Pattern: Core Felcloth Bag on Lord
-- Kazzak, Pusillin's four blues, Dustwraith's Mutilator and Ruuzlu's Embrace of the Lycan.
-- Left out: Sentinel's Lamellar Legguards 22753, which Wowhead shows on Alterac Valley's officers at 16% to 37% with
-- nothing to confirm it. Leather and quest items as above.
-- Rows as the realm's own: GroupId 0, chance = drops / kills, stack sizes as Wowhead shows. A row goes in only while the
-- creature still uses that loot table, no other creature uses it, and the item is not in it yet. Every added row is
-- recorded in everlake_import_rows. Never edit this file once it is deployed: a later fix is a new file. Running it again
-- changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_28_106_world_everlake_creature_loot_items_on_live.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_li`;
CREATE TEMPORARY TABLE `everlake_li` (`creature` INT UNSIGNED NOT NULL, `loot` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL,
  `chance` FLOAT NOT NULL, `mn` TINYINT UNSIGNED NOT NULL, `mx` TINYINT UNSIGNED NOT NULL, `note` VARCHAR(120) NOT NULL,
  PRIMARY KEY (`creature`, `item`));
INSERT INTO `everlake_li` (`creature`, `loot`, `item`, `chance`, `mn`, `mx`, `note`) VALUES
(61,61,805,14.554,1,1,'Wowhead Forever 31/213, Icy Veins 14.2%'),
(61,61,828,12.676,1,1,'Wowhead Forever 27/213, Icy Veins 12.8%'),
(61,61,5571,10.329,1,1,'Wowhead Forever 22/213, Icy Veins 11.3%'),
(99,99,5572,15.743,1,1,'Wowhead Forever 54/343, Icy Veins 15.9%'),
(100,100,3233,62.295,1,1,'Wowhead Forever 190/305, Icy Veins 57.3%'),
(1130,1130,805,15.385,1,1,'Wowhead Forever 22/143'),
(1130,1130,828,18.881,1,1,'Wowhead Forever 27/143'),
(1130,1130,5571,13.986,1,1,'Wowhead Forever 20/143'),
(1130,1130,5572,24.476,1,1,'Wowhead Forever 35/143'),
(1132,1132,5571,13.816,1,1,'Wowhead Forever 21/152'),
(1137,1137,5571,11.333,1,1,'Wowhead Forever 17/150, Icy Veins 13.2%'),
(1260,1260,805,10.49,1,1,'Wowhead Forever 15/143'),
(1260,1260,828,13.986,1,1,'Wowhead Forever 20/143'),
(1260,1260,5571,10.49,1,1,'Wowhead Forever 15/143'),
(1260,1260,5572,14.685,1,1,'Wowhead Forever 21/143'),
(1506,1506,2589,28.294,1,1,'Wowhead Forever 9968/35230, Icy Veins 27.0%'),
(1533,1533,828,15.385,1,1,'Wowhead Forever 44/286, Icy Veins 15.4%'),
(1890,1890,2589,29.63,1,1,'Wowhead Forever 9280/31320, Icy Veins 29.1%'),
(1936,1936,5571,13.679,1,1,'Wowhead Forever 29/212, Icy Veins 12.0%'),
(1936,1936,5572,13.679,1,1,'Wowhead Forever 29/212, Icy Veins 12.7%'),
(3535,3535,805,14.103,1,1,'Wowhead Forever 33/234'),
(3535,3535,828,13.248,1,1,'Wowhead Forever 31/234'),
(3535,3535,5571,14.957,1,1,'Wowhead Forever 35/234'),
(3535,3535,5572,17.094,1,1,'Wowhead Forever 40/234'),
(5720,5720,8165,16.438,1,2,'Wowhead Forever 36/219'),
(5722,5722,8165,11.837,1,2,'Wowhead Forever 29/245'),
(5785,5785,805,13.542,1,1,'Wowhead Forever 13/96, Icy Veins 18.9%'),
(5785,5785,828,16.667,1,1,'Wowhead Forever 16/96, Icy Veins 13.5%'),
(5785,5785,5571,13.542,1,1,'Wowhead Forever 13/96, Icy Veins 17.6%'),
(5785,5785,5572,15.625,1,1,'Wowhead Forever 15/96, Icy Veins 20.3%'),
(5786,5786,3233,91.346,1,1,'Wowhead Forever 95/104'),
(5807,5807,805,21.359,1,1,'Wowhead Forever 22/103'),
(5822,5822,805,11.111,1,1,'Wowhead Forever 24/216, Icy Veins 12.2%'),
(5822,5822,828,16.204,1,1,'Wowhead Forever 35/216, Icy Veins 9.1%'),
(5822,5822,5571,12.037,1,1,'Wowhead Forever 26/216, Icy Veins 16.2%'),
(5822,5822,5572,11.574,1,1,'Wowhead Forever 25/216, Icy Veins 7.6%'),
(5824,5824,805,10.938,1,1,'Wowhead Forever 14/128, Icy Veins 11.5%'),
(5824,5824,828,12.5,1,1,'Wowhead Forever 16/128, Icy Veins 12.5%'),
(5824,5824,5571,18.75,1,1,'Wowhead Forever 24/128, Icy Veins 15.4%'),
(5824,5824,5572,12.5,1,1,'Wowhead Forever 16/128, Icy Veins 14.4%'),
(6109,6109,15415,76.331,1,1,'Wowhead Forever 1032/1352'),
(6907,6907,4306,17.802,1,1,'Wowhead Forever 81/455'),
(6907,6907,7453,12.747,1,1,'Wowhead Forever 58/455'),
(6908,6908,4306,22.222,1,1,'Wowhead Forever 72/324'),
(7797,7797,9479,32.086,1,1,'Wowhead Forever 952/2967, Icy Veins 29.4%'),
(8503,8503,805,12.23,1,1,'Wowhead Forever 17/139'),
(8503,8503,828,15.827,1,1,'Wowhead Forever 22/139'),
(10081,10081,12469,51.829,1,1,'Wowhead Forever 85/164'),
(12397,12397,21371,21.441,1,1,'Wowhead Forever 363/1693'),
(14354,14354,18303,21.429,1,1,'Wowhead Forever 57/266'),
(14354,14354,18304,21.429,1,1,'Wowhead Forever 57/266'),
(14354,14354,18316,22.556,1,1,'Wowhead Forever 60/266'),
(14354,14354,18320,16.917,1,1,'Wowhead Forever 45/266'),
(14431,14431,5571,14.458,1,1,'Wowhead Forever 24/166, Icy Veins 20.3%'),
(14432,14432,828,16.176,1,1,'Wowhead Forever 22/136'),
(14457,14457,7091,38.65,1,1,'Wowhead Forever 63/163'),
(14888,14888,20381,15.046,1,1,'Wowhead Forever 82/545'),
(14889,14889,20381,15.676,1,1,'Wowhead Forever 58/370'),
(14890,14890,20381,14.591,1,1,'Wowhead Forever 82/562'),
(221174,221174,4306,24.64,1,3,'Wowhead Forever 668/2711'),
(221175,221175,4306,24.655,1,3,'Wowhead Forever 697/2827'),
(221176,221176,3175,11.52,1,1,'Wowhead Forever 460/3993'),
(221176,221176,4402,15.202,1,1,'Wowhead Forever 607/3993'),
(221259,221259,4599,12.291,1,1,'Wowhead Forever 763/6208'),
(221260,221260,4460,26.37,1,1,'Wowhead Forever 1482/5620'),
(221260,221260,6444,16.619,1,1,'Wowhead Forever 934/5620'),
(221261,221261,4306,18.582,1,2,'Wowhead Forever 2935/15795'),
(221261,221261,4338,43.71,1,2,'Wowhead Forever 6904/15795'),
(221262,221262,4306,17.34,1,2,'Wowhead Forever 2473/14262'),
(221262,221262,4338,46.319,1,2,'Wowhead Forever 6606/14262'),
(221263,221263,4608,13.189,1,1,'Wowhead Forever 770/5838'),
(221266,221266,4338,32.806,1,2,'Wowhead Forever 477/1454'),
(221267,221267,4306,14.455,1,4,'Wowhead Forever 183/1266'),
(221267,221267,4338,15.64,1,4,'Wowhead Forever 198/1266'),
(221328,221328,3712,37.286,1,1,'Wowhead Forever 3399/9116'),
(221328,221328,4555,50.976,1,1,'Wowhead Forever 4647/9116'),
(221328,221328,4556,47.016,1,1,'Wowhead Forever 4286/9116'),
(221328,221328,7973,31.176,1,1,'Wowhead Forever 2842/9116'),
(222233,222233,4338,17.872,1,4,'Wowhead Forever 42/235'),
(222286,222286,4338,15.385,1,4,'Wowhead Forever 24/156'),
(236496,236496,14047,19.231,1,2,'Wowhead Forever 25/130'),
(236867,236867,14047,23.044,1,2,'Wowhead Forever 324/1406'),
(236874,236874,14047,27.348,1,2,'Wowhead Forever 431/1576'),
(236876,236876,14047,25.273,1,2,'Wowhead Forever 278/1100'),
(249224,249224,3712,39.6,1,1,'Wowhead Forever 594/1500'),
(249224,249224,4555,65.133,1,1,'Wowhead Forever 977/1500'),
(249224,249224,4556,17.267,1,1,'Wowhead Forever 259/1500'),
(249224,249224,7973,17.067,1,1,'Wowhead Forever 256/1500'),
(249229,249229,8948,11.447,2,4,'Wowhead Forever 121/1057'),
(249236,249236,14047,22.628,1,2,'Wowhead Forever 31/137'),
(249474,249474,4584,16.706,1,1,'Wowhead Forever 70/419'),
(255174,255174,5637,15.918,1,1,'Wowhead Forever 124/779, Icy Veins 16.7%'),
(255174,255174,8146,13.094,1,1,'Wowhead Forever 102/779, Icy Veins 12.7%'),
(255174,255174,11393,12.709,1,1,'Wowhead Forever 99/779, Icy Veins 13.7%'),
(255174,255174,11394,15.148,1,1,'Wowhead Forever 118/779, Icy Veins 9.8%'),
(255906,255906,3402,12.642,1,1,'Wowhead Forever 111/878'),
(257915,257915,4306,10.202,1,2,'Wowhead Forever 819/8028, Icy Veins 9.8%'),
(259874,259874,14047,26.642,1,3,'Wowhead Forever 73/274'),
(259875,259875,14047,16.667,1,3,'Wowhead Forever 30/180'),
(259876,259876,14047,23.684,1,3,'Wowhead Forever 27/114'),
(260235,260235,3010,10.341,1,1,'Wowhead Forever 103/996, Icy Veins 7.4%'),
(260443,260443,14047,30.159,1,3,'Wowhead Forever 38/126'),
(260444,260444,14047,28.8,1,3,'Wowhead Forever 36/125'),
(260818,260818,14047,30.841,1,3,'Wowhead Forever 33/107'),
(261771,261771,5128,16.667,1,1,'Wowhead Forever 23/138'),
(261771,261771,5133,21.014,1,1,'Wowhead Forever 29/138'),
(261783,261783,5133,20,1,1,'Wowhead Forever 21/105'),
(261898,261898,4587,14.348,1,2,'Wowhead Forever 33/230'),
(261898,261898,4588,10.87,1,1,'Wowhead Forever 25/230'),
(261898,261898,20015,20,1,1,'Wowhead Forever 46/230'),
(261934,261934,20015,12.316,1,1,'Wowhead Forever 67/544'),
(262117,262117,5128,10.236,1,1,'Wowhead Forever 13/127'),
(262300,262300,14047,12.121,2,4,'Wowhead Forever 20/165'),
(262301,262301,14047,13.725,2,4,'Wowhead Forever 21/153'),
(267182,267182,14047,33.636,1,3,'Wowhead Forever 37/110'),
(271080,271080,805,19.13,1,1,'Wowhead Forever 66/345, Icy Veins 16.5%'),
(271080,271080,828,17.101,1,1,'Wowhead Forever 59/345, Icy Veins 20.4%'),
(271080,271080,5571,14.493,1,1,'Wowhead Forever 50/345, Icy Veins 15.7%'),
(271080,271080,5572,13.333,1,1,'Wowhead Forever 46/345, Icy Veins 16.2%'),
(272307,272307,274964,19.337,1,1,'Wowhead Forever 35/181'),
(272389,272389,11418,14.052,1,1,'Wowhead Forever 343/2441'),
(274300,274300,805,18,1,1,'Wowhead Forever 18/100'),
(274300,274300,828,24,1,1,'Wowhead Forever 24/100'),
(274300,274300,3299,12,1,1,'Wowhead Forever 12/100'),
(274300,274300,5571,23,1,1,'Wowhead Forever 23/100'),
(274300,274300,5572,26,1,1,'Wowhead Forever 26/100'),
(276089,276089,805,17.703,1,1,'Wowhead Forever 37/209'),
(276089,276089,828,18.182,1,1,'Wowhead Forever 38/209'),
(276089,276089,5571,20.574,1,1,'Wowhead Forever 43/209'),
(276089,276089,5572,19.617,1,1,'Wowhead Forever 41/209'),
(276099,276099,805,17.514,1,1,'Wowhead Forever 31/177'),
(276099,276099,828,18.079,1,1,'Wowhead Forever 32/177'),
(276099,276099,5571,17.514,1,1,'Wowhead Forever 31/177'),
(276099,276099,5572,15.819,1,1,'Wowhead Forever 28/177'),
(276105,276105,117,11.765,1,1,'Wowhead Forever 12/102'),
(276105,276105,805,19.608,1,1,'Wowhead Forever 20/102'),
(276105,276105,828,24.51,1,1,'Wowhead Forever 25/102'),
(276105,276105,5571,15.686,1,1,'Wowhead Forever 16/102'),
(276105,276105,5572,16.667,1,1,'Wowhead Forever 17/102'),
(276109,276109,805,16.346,1,1,'Wowhead Forever 17/104'),
(276109,276109,828,13.462,1,1,'Wowhead Forever 14/104'),
(276109,276109,5571,15.385,1,1,'Wowhead Forever 16/104'),
(276109,276109,5572,23.077,1,1,'Wowhead Forever 24/104'),
(276111,276111,805,20.94,1,1,'Wowhead Forever 49/234'),
(276111,276111,828,18.376,1,1,'Wowhead Forever 43/234'),
(276111,276111,5571,17.949,1,1,'Wowhead Forever 42/234'),
(276111,276111,5572,18.376,1,1,'Wowhead Forever 43/234'),
(276180,276180,805,24.852,1,1,'Wowhead Forever 42/169, Icy Veins 21.5%'),
(276180,276180,828,21.302,1,1,'Wowhead Forever 36/169, Icy Veins 26.4%'),
(276180,276180,5571,21.302,1,1,'Wowhead Forever 36/169, Icy Veins 23.9%'),
(276180,276180,5572,17.751,1,1,'Wowhead Forever 30/169, Icy Veins 21.5%'),
(276189,276189,805,15.458,1,1,'Wowhead Forever 81/524, Icy Veins 18.4%'),
(276189,276189,828,22.137,1,1,'Wowhead Forever 116/524, Icy Veins 17.1%'),
(276189,276189,5571,16.412,1,1,'Wowhead Forever 86/524, Icy Veins 14.9%'),
(276189,276189,5572,15.649,1,1,'Wowhead Forever 82/524, Icy Veins 22.7%'),
(276194,276194,805,15.023,1,1,'Wowhead Forever 32/213, Icy Veins 15.4%'),
(276194,276194,828,12.676,1,1,'Wowhead Forever 27/213, Icy Veins 16.0%'),
(276194,276194,5571,14.554,1,1,'Wowhead Forever 31/213, Icy Veins 14.8%'),
(276194,276194,5572,13.615,1,1,'Wowhead Forever 29/213, Icy Veins 13.6%'),
(276198,276198,805,17.838,1,1,'Wowhead Forever 66/370, Icy Veins 21.4%'),
(276198,276198,828,16.486,1,1,'Wowhead Forever 61/370, Icy Veins 12.4%'),
(276198,276198,5571,21.622,1,1,'Wowhead Forever 80/370, Icy Veins 19.9%'),
(276198,276198,5572,16.486,1,1,'Wowhead Forever 61/370, Icy Veins 15.1%');

-- only while the creature still uses that table, no other creature uses it, and the item is not in it yet
DELETE l FROM `everlake_li` l
WHERE NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = l.`creature` AND d.`DifficultyID` = 0 AND d.`LootID` = l.`loot`)
   OR EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`LootID` = l.`loot` AND d.`Entry` <> l.`creature`)
   OR EXISTS (SELECT 1 FROM `creature_loot_template` c WHERE c.`Entry` = l.`loot` AND c.`ItemType` = 0 AND c.`Item` = l.`item`);

INSERT INTO `creature_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT l.`loot`, 0, l.`item`, l.`chance`, 0, 1, 0, l.`mn`, l.`mx`, LEFT(l.`note`, 100) FROM `everlake_li` l;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_loot_template', l.`loot`, 0, l.`item`, 0, @EVERLAKE_FILE, l.`note` FROM `everlake_li` l;
DROP TEMPORARY TABLE `everlake_li`;

COMMIT;
