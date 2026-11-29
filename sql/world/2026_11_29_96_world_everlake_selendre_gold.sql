-- Deathspeaker Selendre's money drop, far below what she drops on live.
-- 2026_11_29_96_world_everlake_selendre_gold.sql: written by hand, not tried in game (2026-11-29).
--
-- Second realm-wide pass after 2026_11_28_108, against Wowhead Forever's "Worth" (the average money per kill) and
-- Icy Veins' recorded average coin from players' loot windows.
--   a) Still at 0 with a live figure: the same 115 beasts and Tunk 259256 that 2026_11_28_108 left out. The 42 spawned
--      non-beasts with no source at all are friendly custom and quest NPCs.
--   b) Gold more than 5x off from Wowhead's Worth: 12 creatures. Deathspeaker Selendre 10827 is the one new one, and
--      Icy Veins agrees with Wowhead: realm 1s-1s 35c, Wowhead 7s 1c, Icy Veins 4s 32c. The other 11 are the ones
--      2026_11_28_108 left alone.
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
SET @EVERLAKE_FILE := '2026_11_29_96_world_everlake_selendre_gold.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_gold`;
CREATE TEMPORARY TABLE `everlake_gold` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `old_min` INT UNSIGNED NOT NULL,
  `old_max` INT UNSIGNED NOT NULL, `gmin` INT UNSIGNED NOT NULL, `gmax` INT UNSIGNED NOT NULL, `note` VARCHAR(80) NOT NULL);
INSERT INTO `everlake_gold` VALUES
(10827, 100, 135, 242, 1120, 'Wowhead Forever Worth 701, Icy Veins coin 432');
DELETE g FROM `everlake_gold` g
WHERE NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = g.`entry` AND d.`DifficultyID` = 0
                  AND d.`GoldMin` = g.`old_min` AND d.`GoldMax` = g.`old_max`);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_difficulty', g.`entry`, 96, 0, 0, @EVERLAKE_FILE,
       CONCAT('GoldMin/GoldMax ', g.`old_min`, '/', g.`old_max`, ' -> ', g.`gmin`, '/', g.`gmax`, ' (', g.`note`, ')') FROM `everlake_gold` g;
UPDATE `creature_template_difficulty` d JOIN `everlake_gold` g ON g.`entry` = d.`Entry`
SET d.`GoldMin` = g.`gmin`, d.`GoldMax` = g.`gmax` WHERE d.`DifficultyID` = 0;
DROP TEMPORARY TABLE `everlake_gold`;

COMMIT;
