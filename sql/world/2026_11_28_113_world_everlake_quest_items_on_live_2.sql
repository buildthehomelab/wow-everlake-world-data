-- Quest items creatures give on live (corpse or pickpocket) that the realm still lacks.
-- 2026_11_28_113_world_everlake_quest_items_on_live_2.sql: written by hand, not tried in game (2026-11-28).
--
-- Rechecked after 2026_11_28_90 (corpse quest drops) on the creatures that have tables or spawns since, and on
-- pickpocketing, which 2026_11_28_90 did not cover. Wowhead Forever's quest-class items in 10% or more of a creature's
-- kills or picks, missing from its table (directly or through reference tables): 68, mostly Heavy Junkboxes from small
-- pick samples (2026_11_28_112 has the ones with 50 or more picks) and the cases 2026_11_28_90 already left out
-- (Silixiz's Tower Key, Alterac Valley's Storm Crystals, the Four Horsemen's chest). Added here:
--   a) corpse loot: Imperfect Draenethyst Fragment 10593 on Mojo the Twisted 8296 (9 of 13 kills), Soft Bushy Tail 4582
--      on Coyote Prowler 259263 (290 of 483; spawned by 2026_11_28_110).
--   b) pickpocket: Compound Cage Key 216616 on Kurzen Elite 939 (31 of 301 picks), Syndicate Emblem 17124 on Syndicate
--      Smuggler 267065 (72 of 76).
--   c) Dreamspring Roguefeather 221370, Dreamspring Stormcaller 221371 and Slirena 221391 drop nothing on the realm (no
--      LootID); their whole table from Wowhead Forever's kill counts (items in 1% of kills or more), Vibrant Plume 5117
--      among them, as 2026_11_28_60 built tables.
-- Left out: the Silverwing Sentinel Charm and Warsong Outrider Mark (they start quests 79098 / 79090, which the realm does
-- not have), Tarnished Undermine Real (now a currency), Nathanos's Rotten Apples.
-- QuestRequired 0, as the realm's other rows for these items. Chance = drops / kills (or picks). Rows go only into the
-- creature's own table (used by no other creature) and only while the item is not there; new tables only while LootID is
-- 0 and the id is free. Every added row is recorded in everlake_import_rows. Never edit this file once it is deployed: a
-- later fix is a new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_28_113_world_everlake_quest_items_on_live_2.sql';

START TRANSACTION;

-- a) corpse loot into the creature's own table
DROP TEMPORARY TABLE IF EXISTS `everlake_qa`;
CREATE TEMPORARY TABLE `everlake_qa` (`creature` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL, `chance` FLOAT NOT NULL,
  `note` VARCHAR(80) NOT NULL, PRIMARY KEY (`creature`, `item`));
INSERT INTO `everlake_qa` VALUES
(8296, 10593, 69.231, 'Wowhead Forever 9/13 kills'),
(259263, 4582, 60.041, 'Wowhead Forever 290/483 kills');
DELETE q FROM `everlake_qa` q
WHERE NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = q.`creature` AND d.`DifficultyID` = 0 AND d.`LootID` = q.`creature`)
   OR EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`LootID` = q.`creature` AND d.`Entry` <> q.`creature`)
   OR EXISTS (SELECT 1 FROM `creature_loot_template` l WHERE l.`Entry` = q.`creature` AND l.`ItemType` = 0 AND l.`Item` = q.`item`);
INSERT INTO `creature_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT q.`creature`, 0, q.`item`, q.`chance`, 0, 1, 0, 1, 1, q.`note` FROM `everlake_qa` q;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_loot_template', q.`creature`, 0, q.`item`, 0, @EVERLAKE_FILE, q.`note` FROM `everlake_qa` q;
DROP TEMPORARY TABLE `everlake_qa`;

-- b) pickpocket into the creature's own table
DROP TEMPORARY TABLE IF EXISTS `everlake_qp`;
CREATE TEMPORARY TABLE `everlake_qp` (`creature` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL, `chance` FLOAT NOT NULL,
  `note` VARCHAR(80) NOT NULL, PRIMARY KEY (`creature`, `item`));
INSERT INTO `everlake_qp` VALUES
(939, 216616, 10.299, 'Wowhead Forever 31/301 picks'),
(267065, 17124, 94.737, 'Wowhead Forever 72/76 picks');
DELETE q FROM `everlake_qp` q
WHERE NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = q.`creature` AND d.`DifficultyID` = 0 AND d.`PickPocketLootID` = q.`creature`)
   OR EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`PickPocketLootID` = q.`creature` AND d.`Entry` <> q.`creature`)
   OR EXISTS (SELECT 1 FROM `pickpocketing_loot_template` l WHERE l.`Entry` = q.`creature` AND l.`ItemType` = 0 AND l.`Item` = q.`item`);
INSERT INTO `pickpocketing_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT q.`creature`, 0, q.`item`, q.`chance`, 0, 1, 0, 1, 1, q.`note` FROM `everlake_qp` q;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'pickpocketing_loot_template', q.`creature`, 0, q.`item`, 0, @EVERLAKE_FILE, q.`note` FROM `everlake_qp` q;
DROP TEMPORARY TABLE `everlake_qp`;

-- c) new tables for the Dreamspring owlkin
DROP TEMPORARY TABLE IF EXISTS `everlake_qt`;
CREATE TEMPORARY TABLE `everlake_qt` (`entry` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL, `chance` FLOAT NOT NULL,
  `mn` TINYINT UNSIGNED NOT NULL, `mx` TINYINT UNSIGNED NOT NULL, `note` VARCHAR(80) NOT NULL, PRIMARY KEY (`entry`, `item`));
INSERT INTO `everlake_qt` VALUES
(221370, 5116, 4.009, 1, 1, 'Wowhead Forever 357/8905 kills'),
(221370, 5117, 31.421, 1, 1, 'Wowhead Forever 2798/8905 kills'),
(221370, 8146, 8.804, 1, 1, 'Wowhead Forever 784/8905 kills'),
(221370, 8766, 3.953, 1, 1, 'Wowhead Forever 352/8905 kills'),
(221370, 8952, 8.49, 1, 1, 'Wowhead Forever 756/8905 kills'),
(221370, 13443, 1.168, 1, 1, 'Wowhead Forever 104/8905 kills'),
(221370, 13446, 2.628, 1, 1, 'Wowhead Forever 234/8905 kills'),
(221370, 14047, 44.458, 1, 2, 'Wowhead Forever 3959/8905 kills'),
(221371, 5116, 4.521, 1, 1, 'Wowhead Forever 231/5109 kills'),
(221371, 5117, 30.084, 1, 1, 'Wowhead Forever 1537/5109 kills'),
(221371, 8146, 8.73, 1, 1, 'Wowhead Forever 446/5109 kills'),
(221371, 8766, 3.993, 1, 1, 'Wowhead Forever 204/5109 kills'),
(221371, 8952, 8.182, 1, 1, 'Wowhead Forever 418/5109 kills'),
(221371, 13443, 1.135, 1, 1, 'Wowhead Forever 58/5109 kills'),
(221371, 13446, 2.27, 1, 1, 'Wowhead Forever 116/5109 kills'),
(221371, 14047, 42.044, 1, 2, 'Wowhead Forever 2148/5109 kills'),
(221391, 4425, 1.303, 1, 1, 'Wowhead Forever 4/307 kills'),
(221391, 5116, 1.954, 1, 1, 'Wowhead Forever 6/307 kills'),
(221391, 5117, 19.544, 1, 1, 'Wowhead Forever 60/307 kills'),
(221391, 8146, 8.795, 1, 1, 'Wowhead Forever 27/307 kills'),
(221391, 8755, 1.303, 1, 1, 'Wowhead Forever 4/307 kills'),
(221391, 8766, 1.954, 1, 1, 'Wowhead Forever 6/307 kills'),
(221391, 8952, 2.932, 1, 1, 'Wowhead Forever 9/307 kills'),
(221391, 13446, 1.629, 1, 1, 'Wowhead Forever 5/307 kills'),
(221391, 13820, 1.303, 1, 1, 'Wowhead Forever 4/307 kills'),
(221391, 13825, 1.629, 1, 1, 'Wowhead Forever 5/307 kills'),
(221391, 14047, 39.739, 1, 4, 'Wowhead Forever 122/307 kills');
DROP TEMPORARY TABLE IF EXISTS `everlake_qt_ok`;
CREATE TEMPORARY TABLE `everlake_qt_ok` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY);
INSERT INTO `everlake_qt_ok` (`entry`) SELECT DISTINCT q.`entry` FROM `everlake_qt` q
WHERE EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = q.`entry` AND d.`DifficultyID` = 0 AND d.`LootID` = 0)
  AND NOT EXISTS (SELECT 1 FROM `creature_loot_template` l WHERE l.`Entry` = q.`entry`)
  AND NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`LootID` = q.`entry`);
INSERT INTO `creature_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT q.`entry`, 0, q.`item`, q.`chance`, 0, 1, 0, q.`mn`, q.`mx`, q.`note` FROM `everlake_qt` q JOIN `everlake_qt_ok` o ON o.`entry` = q.`entry`;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_loot_template', q.`entry`, 0, q.`item`, 0, @EVERLAKE_FILE, q.`note` FROM `everlake_qt` q JOIN `everlake_qt_ok` o ON o.`entry` = q.`entry`;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_difficulty', o.`entry`, 113, 0, 0, @EVERLAKE_FILE, 'LootID 0 -> its new table (Wowhead Forever kill counts)' FROM `everlake_qt_ok` o;
UPDATE `creature_template_difficulty` d JOIN `everlake_qt_ok` o ON o.`entry` = d.`Entry` SET d.`LootID` = d.`Entry` WHERE d.`DifficultyID` = 0;
DROP TEMPORARY TABLE `everlake_qt_ok`;
DROP TEMPORARY TABLE `everlake_qt`;

COMMIT;
