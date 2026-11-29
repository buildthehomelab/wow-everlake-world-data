-- Loot chances far from live where both live sources agree: fourth pass.
-- 2026_11_29_109_world_everlake_loot_rates_on_live_4.sql: written by hand, not tried in game (2026-11-29).
--
-- Rechecked after 2026_11_28_122 with its rule: every spawned creature's own loot rows (GroupId 0, not QuestRequired, on a
-- table no other creature uses) against Wowhead Forever's drop counts, where the item dropped 20 or more times in 200 or
-- more kills: 29,203 rows compared, 25,984 within half to twice live. Of the rest, 1,670 are at least half a percentage
-- point off, and 23 of those are confirmed by Icy Veins' recorded chance (within 0.6 to 1.6 of Wowhead's); most of them
-- on pages the tracker crawled after 2026_11_28_122. Here 19 rows on 14 creatures: the Outcast Marauder's two drops at
-- 100% (live 22% and 25%); Forever's undead camp mobs (Skeleton, Shrieking Banshee, Mangled Cadaver, Stone Watcher,
-- Plague Ghoul, Fallen Berserker, Living Monstrosity, Flesh Golem, Fallen Necromancer), 12 of whose 13 rows live gives
-- less often; the Angerclaw Bear, Mangled Cadaver 10382 and Grimmaw; and the Son of Arugal (1% where live gives 0.24%).
-- Left out: the Blackmaw Hold items (249695, 273050), whose rates come from its own loot design, and rows Icy Veins
-- does not confirm.
-- A row changes only while its chance is still what this file expects. Every change is recorded in everlake_import_rows.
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
SET @EVERLAKE_FILE := '2026_11_29_109_world_everlake_loot_rates_on_live_4.sql';

START TRANSACTION;

-- loot table, item, chance now, live's, drops, kills
DROP TEMPORARY TABLE IF EXISTS `everlake_lr`;
CREATE TEMPORARY TABLE `everlake_lr` (`loot` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL, `old` FLOAT NOT NULL, `new` FLOAT NOT NULL,
  `drops` INT UNSIGNED NOT NULL, `kills` INT UNSIGNED NOT NULL, PRIMARY KEY (`loot`, `item`));
INSERT INTO `everlake_lr` (`loot`, `item`, `old`, `new`, `drops`, `kills`) VALUES
(2529, 248705, 1.01, 0.241, 31, 12863),
(8956, 11515, 10.43, 5.205, 85, 1633),
(10382, 8948, 6.67, 2.961, 151, 5100),
(14429, 818, 7.11, 1.299, 23, 1771),
(250618, 4567, 0.764, 0.250, 71, 28451),
(250620, 1812, 2, 0.955, 23, 2409),
(250620, 1814, 3, 0.913, 22, 2409),
(250623, 858, 0.455, 1.119, 39, 3485),
(250629, 1206, 5.882, 1.143, 21, 1838),
(250629, 1812, 2.353, 1.088, 20, 1838),
(250630, 1766, 1.188, 0.453, 29, 6405),
(250630, 6558, 0.95, 0.359, 23, 6405),
(250656, 2974, 1.695, 0.646, 21, 3252),
(250689, 286978, 2.174, 1.060, 25, 2358),
(254284, 1645, 100, 21.971, 243, 1106),
(254284, 4338, 100, 24.593, 272, 1106),
(255109, 955, 1.211, 0.557, 33, 5927),
(255109, 9786, 1.211, 0.388, 23, 5927),
(255964, 1510, 1.202, 0.221, 20, 9043);
DELETE x FROM `everlake_lr` x
WHERE NOT EXISTS (SELECT 1 FROM `creature_loot_template` l WHERE l.`Entry` = x.`loot` AND l.`ItemType` = 0 AND l.`Item` = x.`item`
                  AND l.`GroupId` = 0 AND l.`QuestRequired` = 0 AND ABS(l.`Chance` - x.`old`) < 0.001)
   OR EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`LootID` = x.`loot` AND d.`Entry` <> x.`loot`);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_loot_template', x.`loot`, 0, x.`item`, 109, @EVERLAKE_FILE,
       CONCAT('Chance ', x.`old`, ' -> ', x.`new`, ' (Wowhead Forever ', x.`drops`, '/', x.`kills`, ', Icy Veins agrees)')
FROM `everlake_lr` x;
UPDATE `creature_loot_template` l JOIN `everlake_lr` x ON x.`loot` = l.`Entry` AND x.`item` = l.`Item`
SET l.`Chance` = x.`new`
WHERE l.`ItemType` = 0 AND l.`GroupId` = 0 AND l.`QuestRequired` = 0 AND ABS(l.`Chance` - x.`old`) < 0.001;
DROP TEMPORARY TABLE `everlake_lr`;

COMMIT;
