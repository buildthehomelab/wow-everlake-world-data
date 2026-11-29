-- Skinnable creatures on live that still have no skinning table on the realm: third pass.
-- 2026_11_29_98_world_everlake_missing_skinning_tables_3.sql: written by hand, not tried in game (2026-11-29).
--
-- Rechecked after 2026_11_28_107 and 2026_11_28_111. Against Wowhead Forever's skinning tabs (925 spawned creatures have
-- one) nothing is missing: no table lacks an item live gives in 10% of 50 or more skins, and the only creatures with a
-- tab and no table are Kuroma 269275 and Kamuro 269276 (15 and 17 skins, left out as before).
-- Three spawned beasts have no skinning tab on Wowhead, but both sources show live skins them:
--   Bloodhound Runt 263470 (20 spawns; Wowhead's drop tab counts 4,725 hides and leathers in 17,331 kills),
--   Slavering Hound 255267 (3; 1,126 in 2,385) and Riding Wolf 262065 (3; 664 in 1,628). Icy Veins records the same
--   items from its skinning spells, in shares within a few points of Wowhead's.
-- Tables as 2026_11_28_111: one group (GroupId 1), one item per skin, each item's share of the hides and leathers on
-- Wowhead's drop tab, stack sizes as Wowhead shows. Table id = the creature id.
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
SET @EVERLAKE_FILE := '2026_11_29_98_world_everlake_missing_skinning_tables_3.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_skin`;
CREATE TEMPORARY TABLE `everlake_skin` (`entry` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL, `chance` FLOAT NOT NULL,
  `grp` TINYINT UNSIGNED NOT NULL, `mn` TINYINT UNSIGNED NOT NULL, `mx` TINYINT UNSIGNED NOT NULL, `note` VARCHAR(80) NOT NULL,
  PRIMARY KEY (`entry`, `item`));
INSERT INTO `everlake_skin` (`entry`, `item`, `chance`, `grp`, `mn`, `mx`, `note`) VALUES
(263470,2318,63.238,1,1,2,'Wowhead Forever drops 2988 of 4725 leather, Icy Veins 61.9%'),
(263470,2319,25.143,1,1,2,'Wowhead Forever drops 1188 of 4725 leather, Icy Veins 25.3%'),
(263470,783,7.513,1,1,1,'Wowhead Forever drops 355 of 4725 leather, Icy Veins 7.1%'),
(263470,4232,2.857,1,1,1,'Wowhead Forever drops 135 of 4725 leather, Icy Veins 3.3%'),
(263470,249427,1.249,1,2,3,'Wowhead Forever drops 59 of 4725 leather, Icy Veins 1.2%'),
(255267,4304,76.11,1,1,1,'Wowhead Forever drops 857 of 1126 leather, Icy Veins 67.9%'),
(255267,8170,18.384,1,1,1,'Wowhead Forever drops 207 of 1126 leather, Icy Veins 25.6%'),
(255267,8169,2.842,1,1,1,'Wowhead Forever drops 32 of 1126 leather, Icy Veins 3.8%'),
(255267,249428,2.664,1,2,3,'Wowhead Forever drops 30 of 1126 leather, Icy Veins 2.6%'),
(262065,4304,46.988,1,1,1,'Wowhead Forever drops 312 of 664 leather, Icy Veins 56.4%'),
(262065,4234,38.554,1,1,1,'Wowhead Forever drops 256 of 664 leather, Icy Veins 25.5%'),
(262065,4235,4.819,1,1,1,'Wowhead Forever drops 32 of 664 leather, Icy Veins 7.3%'),
(262065,8169,4.367,1,1,1,'Wowhead Forever drops 29 of 664 leather, Icy Veins 3.6%'),
(262065,8368,2.861,1,1,1,'Wowhead Forever drops 19 of 664 leather, Icy Veins 3.6%'),
(262065,249428,2.41,1,2,3,'Wowhead Forever drops 16 of 664 leather, Icy Veins 3.6%');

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
SELECT 'creature_template_difficulty', o.`entry`, 98, 0, 0, @EVERLAKE_FILE, 'SkinLootID 0 -> its new skinning table (Wowhead Forever leather, Icy Veins skins)' FROM `everlake_skin_ok` o;
UPDATE `creature_template_difficulty` d JOIN `everlake_skin_ok` o ON o.`entry` = d.`Entry` SET d.`SkinLootID` = d.`Entry` WHERE d.`DifficultyID` = 0;
DROP TEMPORARY TABLE `everlake_skin_ok`;
DROP TEMPORARY TABLE `everlake_skin`;

COMMIT;
