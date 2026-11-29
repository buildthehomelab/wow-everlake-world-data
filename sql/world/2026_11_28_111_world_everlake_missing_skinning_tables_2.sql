-- Skinnable creatures on live that still have no skinning table on the realm.
-- 2026_11_28_111_world_everlake_missing_skinning_tables_2.sql: written by hand, not tried in game (2026-11-28).
--
-- Rechecked after 2026_11_28_80. 24 spawned creatures (and 3 that 2026_11_28_110 spawns) have a skinning tab on their
-- Wowhead Forever page but no skinning table:
--   Draka 12121 and Duros 12122 were in 2026_11_28_80 but left out by its "table id is free" guard: their unspawned
--   TBC/Wrath copies (22540, 22546, 31964, 31970) already point at that empty id. Here an id only unspawned creatures
--   point at counts as free (those copies then skin the same, and nobody meets them).
--   The others had no tab when 2026_11_28_80 was written: Forever's Emerald Dream creatures (Nightmare Runner and
--   Weaver, the Wyrmkin Terrorwalkers, Nightstalkers, Starhunters and Berserkers, the Terror, Nightterror, Wrath and
--   Frenzied Whelps, Dreamwater Vicejaw and the Dream rares Ylanthrius, Amokarok, Larsera, Florius, Ghamoo-Raja,
--   Tyrannikus and Ceruleos; Wyrmkin Nightstalker alone 13,533 skins), Battlescarred Steelbeak, Famished Blackworg, and
--   2026_11_28_110's Coyote Prowler, Bear and Bloodwing Bat.
-- Tables as 2026_11_28_80: one group (GroupId 1), one item per skin, each item's share of Wowhead's recorded skins (items
-- seen once left out), stack sizes as Wowhead shows; Starshell 219487, which live gives on top of the leather (the
-- items add up to more than the skins), as its own roll (GroupId 0). Table id = the creature id.
-- Left out: Kuroma 269275 and Kamuro 269276 (15 and 17 skins).
-- Only while SkinLootID is still 0, the id has no skinning rows, and every other creature pointing at it is unspawned.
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
SET @EVERLAKE_FILE := '2026_11_28_111_world_everlake_missing_skinning_tables_2.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_skin`;
CREATE TEMPORARY TABLE `everlake_skin` (`entry` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL, `chance` FLOAT NOT NULL,
  `grp` TINYINT UNSIGNED NOT NULL, `mn` TINYINT UNSIGNED NOT NULL, `mx` TINYINT UNSIGNED NOT NULL, `note` VARCHAR(80) NOT NULL,
  PRIMARY KEY (`entry`, `item`));
INSERT INTO `everlake_skin` (`entry`, `item`, `chance`, `grp`, `mn`, `mx`, `note`) VALUES
(12121,8170,80.447,1,1,2,'Wowhead Forever skinning 144/179'),
(12121,4304,11.732,1,1,2,'Wowhead Forever skinning 21/179'),
(12121,8171,5.028,1,1,1,'Wowhead Forever skinning 9/179'),
(12121,8368,2.793,1,1,1,'Wowhead Forever skinning 5/179'),
(12122,8170,77.297,1,1,2,'Wowhead Forever skinning 143/185'),
(12122,4304,9.73,1,1,2,'Wowhead Forever skinning 18/185'),
(12122,8368,8.649,1,1,1,'Wowhead Forever skinning 16/185'),
(12122,8171,4.324,1,1,1,'Wowhead Forever skinning 8/185'),
(221171,2319,73.748,1,1,1,'Wowhead Forever skinning 913/1238'),
(221171,4232,5.412,1,1,1,'Wowhead Forever skinning 67/1238'),
(221171,4234,19.144,1,1,1,'Wowhead Forever skinning 237/1238'),
(221171,4235,1.696,1,1,1,'Wowhead Forever skinning 21/1238'),
(221172,2319,72.911,1,1,1,'Wowhead Forever skinning 829/1137'),
(221172,4232,4.837,1,1,1,'Wowhead Forever skinning 55/1137'),
(221172,4234,20.229,1,1,1,'Wowhead Forever skinning 230/1137'),
(221172,4235,2.023,1,1,1,'Wowhead Forever skinning 23/1137'),
(221176,2319,68.734,1,1,1,'Wowhead Forever skinning 1640/2386'),
(221176,4232,4.694,1,1,1,'Wowhead Forever skinning 112/2386'),
(221176,4234,19.656,1,1,1,'Wowhead Forever skinning 469/2386'),
(221176,4235,1.509,1,1,1,'Wowhead Forever skinning 36/2386'),
(221176,219402,5.407,1,4,6,'Wowhead Forever skinning 129/2386'),
(221200,2319,34.218,1,1,2,'Wowhead Forever skinning 374/1093'),
(221200,4232,2.104,1,1,1,'Wowhead Forever skinning 23/1093'),
(221200,4234,11.162,1,1,2,'Wowhead Forever skinning 122/1093'),
(221200,4235,1.738,1,1,1,'Wowhead Forever skinning 19/1093'),
(221200,219402,50.778,1,4,6,'Wowhead Forever skinning 555/1093'),
(221204,2319,35.185,1,1,2,'Wowhead Forever skinning 19/54'),
(221204,4232,3.704,1,1,1,'Wowhead Forever skinning 2/54'),
(221204,4234,11.111,1,1,2,'Wowhead Forever skinning 6/54'),
(221204,219402,48.148,1,4,6,'Wowhead Forever skinning 26/54'),
(221207,2319,69.048,1,1,2,'Wowhead Forever skinning 58/84'),
(221207,4232,9.524,1,1,1,'Wowhead Forever skinning 8/84'),
(221207,4234,16.667,1,1,2,'Wowhead Forever skinning 14/84'),
(221207,4235,4.762,1,1,1,'Wowhead Forever skinning 4/84'),
(221259,4234,20.505,1,1,2,'Wowhead Forever skinning 2775/13533'),
(221259,4235,2.66,1,1,1,'Wowhead Forever skinning 360/13533'),
(221259,4304,23.919,1,1,2,'Wowhead Forever skinning 3237/13533'),
(221259,8169,2.409,1,1,1,'Wowhead Forever skinning 326/13533'),
(221259,219446,50.506,1,4,6,'Wowhead Forever skinning 6835/13533'),
(221260,4234,21.304,1,1,1,'Wowhead Forever skinning 3319/15579'),
(221260,4235,1.425,1,1,1,'Wowhead Forever skinning 222/15579'),
(221260,4304,25.316,1,1,1,'Wowhead Forever skinning 3944/15579'),
(221260,8169,2.009,1,1,1,'Wowhead Forever skinning 313/15579'),
(221260,219446,49.945,1,4,6,'Wowhead Forever skinning 7781/15579'),
(221265,4234,20.615,1,1,2,'Wowhead Forever skinning 114/553'),
(221265,4235,2.17,1,1,1,'Wowhead Forever skinning 12/553'),
(221265,4304,23.146,1,1,2,'Wowhead Forever skinning 128/553'),
(221265,8169,2.351,1,1,1,'Wowhead Forever skinning 13/553'),
(221265,219446,51.718,1,4,6,'Wowhead Forever skinning 286/553'),
(221325,4304,22.368,1,1,2,'Wowhead Forever skinning 136/608'),
(221325,8165,8.882,1,1,1,'Wowhead Forever skinning 54/608'),
(221325,8169,3.289,1,1,1,'Wowhead Forever skinning 20/608'),
(221325,8170,28.783,1,1,2,'Wowhead Forever skinning 175/608'),
(221325,8171,4.441,1,1,1,'Wowhead Forever skinning 27/608'),
(221325,15412,32.237,1,1,1,'Wowhead Forever skinning 196/608'),
(221326,4304,38.167,1,1,1,'Wowhead Forever skinning 279/731'),
(221326,8165,3.694,1,1,1,'Wowhead Forever skinning 27/731'),
(221326,8169,3.967,1,1,1,'Wowhead Forever skinning 29/731'),
(221326,8170,49.658,1,1,1,'Wowhead Forever skinning 363/731'),
(221326,8171,4.514,1,1,1,'Wowhead Forever skinning 33/731'),
(221328,4304,41.265,1,1,1,'Wowhead Forever skinning 1351/3274'),
(221328,8169,2.779,1,1,1,'Wowhead Forever skinning 91/3274'),
(221328,8170,50.153,1,1,1,'Wowhead Forever skinning 1642/3274'),
(221328,8171,3.971,1,1,1,'Wowhead Forever skinning 130/3274'),
(221328,219487,52.352,0,4,6,'Wowhead Forever skinning 1714/3274'),
(221331,4304,28.846,1,1,2,'Wowhead Forever skinning 15/52'),
(221331,8165,13.462,1,1,1,'Wowhead Forever skinning 7/52'),
(221331,8170,17.308,1,1,2,'Wowhead Forever skinning 9/52'),
(221331,8171,9.615,1,1,1,'Wowhead Forever skinning 5/52'),
(221331,15412,28.846,1,1,1,'Wowhead Forever skinning 15/52'),
(221334,4304,36.449,1,1,2,'Wowhead Forever skinning 39/107'),
(221334,8169,4.673,1,1,1,'Wowhead Forever skinning 5/107'),
(221334,8170,54.206,1,1,2,'Wowhead Forever skinning 58/107'),
(221334,219487,62.617,0,4,6,'Wowhead Forever skinning 67/107'),
(221367,4304,11.379,1,1,2,'Wowhead Forever skinning 137/1204'),
(221367,8165,4.9,1,1,1,'Wowhead Forever skinning 59/1204'),
(221367,8169,0.914,1,1,1,'Wowhead Forever skinning 11/1204'),
(221367,8170,16.528,1,1,2,'Wowhead Forever skinning 199/1204'),
(221367,8171,1.578,1,1,1,'Wowhead Forever skinning 19/1204'),
(221367,15412,16.196,1,1,1,'Wowhead Forever skinning 195/1204'),
(221367,219517,48.505,1,4,6,'Wowhead Forever skinning 584/1204'),
(221369,4304,19.424,1,1,1,'Wowhead Forever skinning 519/2672'),
(221369,8165,2.058,1,1,1,'Wowhead Forever skinning 55/2672'),
(221369,8169,1.46,1,1,1,'Wowhead Forever skinning 39/2672'),
(221369,8170,24.925,1,1,1,'Wowhead Forever skinning 666/2672'),
(221369,8171,2.208,1,1,1,'Wowhead Forever skinning 59/2672'),
(221369,219517,49.925,1,1,1,'Wowhead Forever skinning 1334/2672'),
(221393,4304,12.857,1,1,2,'Wowhead Forever skinning 9/70'),
(221393,8170,17.143,1,1,2,'Wowhead Forever skinning 12/70'),
(221393,15412,25.714,1,1,1,'Wowhead Forever skinning 18/70'),
(221393,219517,42.857,1,4,6,'Wowhead Forever skinning 30/70'),
(221651,4304,25.714,1,1,1,'Wowhead Forever skinning 9/35'),
(221651,8165,5.714,1,1,1,'Wowhead Forever skinning 2/35'),
(221651,8170,51.429,1,1,1,'Wowhead Forever skinning 18/35'),
(221651,8171,17.143,1,1,1,'Wowhead Forever skinning 6/35'),
(249974,8170,38.889,1,1,1,'Wowhead Forever skinning 14/36'),
(249974,248825,52.778,1,1,1,'Wowhead Forever skinning 19/36'),
(259263,4234,38.618,1,1,1,'Wowhead Forever skinning 285/738'),
(259263,4235,3.794,1,1,1,'Wowhead Forever skinning 28/738'),
(259263,4304,50,1,1,1,'Wowhead Forever skinning 369/738'),
(259263,8169,4.336,1,1,1,'Wowhead Forever skinning 32/738'),
(259263,8368,1.355,1,1,1,'Wowhead Forever skinning 10/738'),
(259263,249428,1.897,1,2,3,'Wowhead Forever skinning 14/738'),
(263681,4234,42.298,1,1,1,'Wowhead Forever skinning 173/409'),
(263681,4235,1.956,1,1,1,'Wowhead Forever skinning 8/409'),
(263681,4304,51.1,1,1,1,'Wowhead Forever skinning 209/409'),
(263681,8169,3.667,1,1,1,'Wowhead Forever skinning 15/409'),
(263681,249428,0.978,1,2,3,'Wowhead Forever skinning 4/409'),
(269254,4304,71.212,1,1,1,'Wowhead Forever skinning 94/132'),
(269254,8169,8.333,1,1,1,'Wowhead Forever skinning 11/132'),
(269254,8170,15.909,1,1,1,'Wowhead Forever skinning 21/132'),
(269254,249428,3.788,1,2,3,'Wowhead Forever skinning 5/132'),
(277881,2318,37.5,1,1,2,'Wowhead Forever skinning 9/24'),
(277881,2319,62.5,1,1,2,'Wowhead Forever skinning 15/24');

-- only creatures that still have SkinLootID 0, whose id has no skinning rows and no spawned creature pointing at it
DROP TEMPORARY TABLE IF EXISTS `everlake_skin_ok`;
CREATE TEMPORARY TABLE `everlake_skin_ok` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY);
INSERT INTO `everlake_skin_ok` (`entry`)
SELECT DISTINCT s.`entry` FROM `everlake_skin` s
WHERE EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = s.`entry` AND d.`DifficultyID` = 0 AND d.`SkinLootID` = 0)
  AND NOT EXISTS (SELECT 1 FROM `skinning_loot_template` l WHERE l.`Entry` = s.`entry`)
  AND NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`SkinLootID` = s.`entry` AND d.`Entry` <> s.`entry`
                  AND EXISTS (SELECT 1 FROM `creature` c WHERE c.`id` = d.`Entry`));
INSERT INTO `skinning_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT s.`entry`, 0, s.`item`, s.`chance`, 0, 1, s.`grp`, s.`mn`, s.`mx`, s.`note`
FROM `everlake_skin` s JOIN `everlake_skin_ok` o ON o.`entry` = s.`entry`;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'skinning_loot_template', s.`entry`, 0, s.`item`, 0, @EVERLAKE_FILE, s.`note`
FROM `everlake_skin` s JOIN `everlake_skin_ok` o ON o.`entry` = s.`entry`;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_difficulty', o.`entry`, 111, 0, 0, @EVERLAKE_FILE, 'SkinLootID 0 -> its new skinning table (Wowhead Forever skins)' FROM `everlake_skin_ok` o;
UPDATE `creature_template_difficulty` d JOIN `everlake_skin_ok` o ON o.`entry` = d.`Entry` SET d.`SkinLootID` = d.`Entry` WHERE d.`DifficultyID` = 0;
DROP TEMPORARY TABLE `everlake_skin_ok`;
DROP TEMPORARY TABLE `everlake_skin`;

COMMIT;
