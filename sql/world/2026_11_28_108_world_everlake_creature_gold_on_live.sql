-- Creatures whose money drop is missing or far from what they drop on live.
-- 2026_11_28_108_world_everlake_creature_gold_on_live.sql: written by hand, not tried in game (2026-11-28).
--
-- Rechecked after 2026_11_28_70 (which gave money to 211 creatures with none) against Wowhead Forever's "Worth" (the
-- average money per kill) and Icy Veins' recorded average coin from players' loot windows.
--   a) Still at 0 with a live figure: 117 spawned creatures. 115 are beasts with only Wowhead's Worth, left out as in
--      2026_11_28_70 (Icy Veins records no coin for beasts). Tunk 259256 is left out too: Icy Veins records his loot
--      with no coin. Chieftain Deeproar 259875 (Wowhead 2s 44c, no Icy Veins record) gets money here.
--   b) Gold more than 5x off from Wowhead's Worth: 18 creatures. 7 of them have Icy Veins' coin too, and it agrees with
--      Wowhead: Corrosive Lurker 6219 (realm 1s 64c-2s 19c, live about 30c), Ragglesnout 7354 (25g-127g, live 1g-4s),
--      Necromancer 8553 (1s-1s 36c, live 6s-7s), Croaky 248278 (24c-64c, live 6c-8c), and the Blackmaw Hold Swarming
--      Imp 255247, Blackmaw Champion 255394 and Blackmaw Devotee 277474 (gold inferred when imported, 40c-4s 50c; live
--      9s-15s).
--      Left alone: Warchief Rend Blackhand 10429 and Sewer Fiend 255071, where Icy Veins disagrees with Wowhead, and the
--      9 with Wowhead alone (Lumberjack, Westfall Woodworker, Teremus the Devourer, Flamekin Torcher, Witherbark Speaker,
--      Frostwolf Warrior, Blackwing Technician, Lord Kri, Plagued Gargoyle).
-- Range as 2026_11_28_70: GoldMin 0.345x and GoldMax 1.598x Wowhead's Worth, the realm's own median ratios.
-- Rows change only while their gold is still what this file expects. Every change is recorded in everlake_import_rows.
-- Never edit this file once it is deployed: a later fix is a new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_28_108_world_everlake_creature_gold_on_live.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_gold`;
CREATE TEMPORARY TABLE `everlake_gold` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `old_min` INT UNSIGNED NOT NULL,
  `old_max` INT UNSIGNED NOT NULL, `gmin` INT UNSIGNED NOT NULL, `gmax` INT UNSIGNED NOT NULL, `note` VARCHAR(80) NOT NULL);
INSERT INTO `everlake_gold` VALUES
(259875, 0, 0, 84, 390, 'Wowhead Forever Worth 244'),
(6219, 164, 219, 12, 54, 'Wowhead Forever Worth 34, Icy Veins coin 26'),
(7354, 2544, 12720, 148, 687, 'Wowhead Forever Worth 430, Icy Veins coin 102'),
(8553, 100, 136, 237, 1098, 'Wowhead Forever Worth 687, Icy Veins coin 620'),
(248278, 24, 64, 3, 13, 'Wowhead Forever Worth 8, Icy Veins coin 6'),
(255247, 40, 120, 347, 1606, 'Wowhead Forever Worth 1005, Icy Veins coin 850'),
(255394, 150, 450, 524, 2426, 'Wowhead Forever Worth 1518, Icy Veins coin 910'),
(277474, 40, 120, 491, 2274, 'Wowhead Forever Worth 1423, Icy Veins coin 950');
DELETE g FROM `everlake_gold` g
WHERE NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = g.`entry` AND d.`DifficultyID` = 0
                  AND d.`GoldMin` = g.`old_min` AND d.`GoldMax` = g.`old_max`);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_difficulty', g.`entry`, 108, 0, 0, @EVERLAKE_FILE,
       CONCAT('GoldMin/GoldMax ', g.`old_min`, '/', g.`old_max`, ' -> ', g.`gmin`, '/', g.`gmax`, ' (', g.`note`, ')') FROM `everlake_gold` g;
UPDATE `creature_template_difficulty` d JOIN `everlake_gold` g ON g.`entry` = d.`Entry`
SET d.`GoldMin` = g.`gmin`, d.`GoldMax` = g.`gmax` WHERE d.`DifficultyID` = 0;
DROP TEMPORARY TABLE `everlake_gold`;

COMMIT;
