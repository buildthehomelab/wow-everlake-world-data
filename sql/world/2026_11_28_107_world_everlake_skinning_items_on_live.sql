-- Skinnable creatures whose skinning table lacks a hide or leather they give often on live.
-- 2026_11_28_107_world_everlake_skinning_items_on_live.sql: written by hand, not tried in game (2026-11-28).
--
-- 2026_11_28_80 gave skinning loot to creatures with none. This checks the rest: every spawned creature with a
-- SkinLootID (990; none points at an empty table) against Wowhead Forever's skinning tabs (917 have one). An item counts
-- as missing when live gives it in at least 10% of 50 or more skins and the realm's table cannot give it, directly or
-- through reference tables. 10 items on 9 creatures, all fixed here:
--   a) Gray Forest Wolf 1922: Rough Wolf Pelt 247877 in 2,112 of 12,377 skins, on top of the leather (live's items add up
--      to more than its skins), so it goes in as its own roll (GroupId 0). Prowler 118 also gives it on live (617 of
--      14,428), but its table is shared by 20 creatures and is left as it is.
--   b) Tables shared with creatures live skins differently: Jademir Oracle 5317, Verdantine Oracle 12478 and Dreamroarer
--      12497 (table 15412: Green Dragonscale only, live gives mostly Rugged Leather), Stanley 2274 (table 100006, no
--      Light Leather), Blighthound 11885 (table 100003, no Thick Leather) and Sorrow Wing 5928 (table 4015, no Heavy
--      Leather). Each gets a table of its own, id = its entry (free), and the others keep the shared one.
--   c) Tables only they use: The Beast 10430 (Rugged Leather 4-6 only; live gives Thick Leather in 58% of 2,623 skins)
--      and Emeraldon Oracle 12476 (no Worn Dragonscale; 14% on live). Their rows are replaced by live's.
-- New and replaced tables as the realm's own: one group (GroupId 1), one item per skin, each item's share of Wowhead's
-- recorded skins (items seen once left out), stack sizes as Wowhead shows.
-- Left alone: Rothos 5718 skins like the other green dragons, but with 42 skins on record.
-- A creature changes only while it still points at its old table, a new table id is still free, and a replaced table
-- still lacks the missing item. Every added row is recorded in everlake_import_rows. Never edit this file once it is
-- deployed: a later fix is a new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_28_107_world_everlake_skinning_items_on_live.sql';

START TRANSACTION;

-- a) Gray Forest Wolf: Rough Wolf Pelt as its own roll
INSERT INTO `skinning_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT 1922, 0, 247877, 17.064, 0, 1, 0, 1, 1, 'Wowhead Forever 2112/12377 skins'
FROM `creature_template_difficulty` d
WHERE d.`Entry` = 1922 AND d.`DifficultyID` = 0 AND d.`SkinLootID` = 1922
  AND NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` o WHERE o.`SkinLootID` = 1922 AND o.`Entry` <> 1922)
  AND NOT EXISTS (SELECT 1 FROM `skinning_loot_template` s WHERE s.`Entry` = 1922 AND s.`ItemType` = 0 AND s.`Item` = 247877);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'skinning_loot_template', 1922, 0, 247877, 0, @EVERLAKE_FILE, 'Wowhead Forever 2112/12377 skins'
FROM `skinning_loot_template` s WHERE s.`Entry` = 1922 AND s.`ItemType` = 0 AND s.`Item` = 247877 AND s.`GroupId` = 0;

-- b) and c) tables from Wowhead Forever's skin counts
DROP TEMPORARY TABLE IF EXISTS `everlake_sk`;
CREATE TEMPORARY TABLE `everlake_sk` (`creature` INT UNSIGNED NOT NULL, `old_loot` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL,
  `chance` FLOAT NOT NULL, `mn` TINYINT UNSIGNED NOT NULL, `mx` TINYINT UNSIGNED NOT NULL, `note` VARCHAR(120) NOT NULL,
  PRIMARY KEY (`creature`, `item`));
INSERT INTO `everlake_sk` (`creature`, `old_loot`, `item`, `chance`, `mn`, `mx`, `note`) VALUES
(5317,15412,8170,64.373,1,2,'Wowhead Forever 421/654 skins'),
(5317,15412,15412,16.514,1,1,'Wowhead Forever 108/654 skins'),
(5317,15412,8165,8.563,1,1,'Wowhead Forever 56/654 skins'),
(5317,15412,4304,5.81,1,2,'Wowhead Forever 38/654 skins'),
(5317,15412,8171,4.74,1,1,'Wowhead Forever 31/654 skins'),
(12478,15412,8170,62.705,1,2,'Wowhead Forever 306/488 skins'),
(12478,15412,15412,18.033,1,1,'Wowhead Forever 88/488 skins'),
(12478,15412,8165,8.607,1,1,'Wowhead Forever 42/488 skins'),
(12478,15412,8171,6.352,1,1,'Wowhead Forever 31/488 skins'),
(12478,15412,4304,4.303,1,2,'Wowhead Forever 21/488 skins'),
(12497,15412,8170,62.069,1,2,'Wowhead Forever 36/58 skins'),
(12497,15412,8165,17.241,1,1,'Wowhead Forever 10/58 skins'),
(12497,15412,15412,13.793,1,1,'Wowhead Forever 8/58 skins'),
(12497,15412,4304,3.448,2,2,'Wowhead Forever 2/58 skins'),
(12497,15412,8171,3.448,1,1,'Wowhead Forever 2/58 skins'),
(2274,100006,2319,53.136,1,1,'Wowhead Forever 305/574 skins'),
(2274,100006,2318,38.502,1,2,'Wowhead Forever 221/574 skins'),
(2274,100006,4232,5.575,1,1,'Wowhead Forever 32/574 skins'),
(2274,100006,783,2.787,1,1,'Wowhead Forever 16/574 skins'),
(11885,100003,8170,82.828,1,2,'Wowhead Forever 82/99 skins'),
(11885,100003,4304,10.101,1,2,'Wowhead Forever 10/99 skins'),
(11885,100003,8171,4.04,1,1,'Wowhead Forever 4/99 skins'),
(11885,100003,8368,3.03,1,1,'Wowhead Forever 3/99 skins'),
(5928,4015,2319,58.228,1,2,'Wowhead Forever 46/79 skins'),
(5928,4015,4234,31.646,1,2,'Wowhead Forever 25/79 skins'),
(5928,4015,4232,5.063,1,1,'Wowhead Forever 4/79 skins'),
(5928,4015,4235,3.797,1,1,'Wowhead Forever 3/79 skins'),
(10430,10430,4304,58.216,1,2,'Wowhead Forever 1527/2623 skins'),
(10430,10430,8170,34.121,1,6,'Wowhead Forever 895/2623 skins'),
(10430,10430,8171,2.897,1,2,'Wowhead Forever 76/2623 skins'),
(10430,10430,8169,2.135,1,1,'Wowhead Forever 56/2623 skins'),
(12476,12476,8170,64.009,1,2,'Wowhead Forever 297/464 skins'),
(12476,12476,15412,14.009,1,1,'Wowhead Forever 65/464 skins'),
(12476,12476,8165,13.578,1,1,'Wowhead Forever 63/464 skins'),
(12476,12476,8171,4.31,1,1,'Wowhead Forever 20/464 skins'),
(12476,12476,4304,4.095,1,2,'Wowhead Forever 19/464 skins');

-- the item each table is missing today
DROP TEMPORARY TABLE IF EXISTS `everlake_sk_ok`;
CREATE TEMPORARY TABLE `everlake_sk_ok` (`creature` INT UNSIGNED NOT NULL PRIMARY KEY, `old_loot` INT UNSIGNED NOT NULL,
  `missing` INT UNSIGNED NOT NULL);
INSERT INTO `everlake_sk_ok` (`creature`, `old_loot`, `missing`) VALUES
(5317,15412,8170), (12478,15412,8170), (12497,15412,8170), (2274,100006,2318), (11885,100003,4304), (5928,4015,4234),
(10430,10430,4304), (12476,12476,8165);
DELETE o FROM `everlake_sk_ok` o
WHERE NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = o.`creature` AND d.`DifficultyID` = 0 AND d.`SkinLootID` = o.`old_loot`)
   OR (o.`old_loot` <> o.`creature` AND (EXISTS (SELECT 1 FROM `skinning_loot_template` s WHERE s.`Entry` = o.`creature`)
       OR EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`SkinLootID` = o.`creature`)))
   OR (o.`old_loot` = o.`creature` AND (EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`SkinLootID` = o.`creature` AND d.`Entry` <> o.`creature`)
       OR EXISTS (SELECT 1 FROM `skinning_loot_template` s WHERE s.`Entry` = o.`creature` AND s.`ItemType` = 0 AND s.`Item` = o.`missing`)));

-- c) replaced tables: their old rows go
DELETE s FROM `skinning_loot_template` s JOIN `everlake_sk_ok` o ON o.`creature` = s.`Entry` AND o.`old_loot` = o.`creature`;
INSERT INTO `skinning_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT k.`creature`, 0, k.`item`, k.`chance`, 0, 1, 1, k.`mn`, k.`mx`, LEFT(k.`note`, 100)
FROM `everlake_sk` k JOIN `everlake_sk_ok` o ON o.`creature` = k.`creature`;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'skinning_loot_template', k.`creature`, 0, k.`item`, 0, @EVERLAKE_FILE, k.`note`
FROM `everlake_sk` k JOIN `everlake_sk_ok` o ON o.`creature` = k.`creature`;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_difficulty', o.`creature`, 0, 0, 107, @EVERLAKE_FILE, CONCAT('SkinLootID ', o.`old_loot`, ' -> its own table (Wowhead Forever skin counts)')
FROM `everlake_sk_ok` o WHERE o.`old_loot` <> o.`creature`;
UPDATE `creature_template_difficulty` d JOIN `everlake_sk_ok` o ON o.`creature` = d.`Entry` AND o.`old_loot` <> o.`creature`
SET d.`SkinLootID` = o.`creature` WHERE d.`DifficultyID` = 0 AND d.`SkinLootID` = o.`old_loot`;
DROP TEMPORARY TABLE `everlake_sk_ok`;
DROP TEMPORARY TABLE `everlake_sk`;

COMMIT;
