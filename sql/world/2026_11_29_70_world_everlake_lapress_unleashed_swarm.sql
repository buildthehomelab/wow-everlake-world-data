-- The toy Unleashed Swarm (286573), new in WoW Forever, drops from Lapress (14473), the Silithus rare elite.
-- 2026_11_29_70_world_everlake_lapress_unleashed_swarm.sql: written by hand from the tracker's kept facts (2026-11-29).
--
-- Wowhead Forever's item page names one dropper, Lapress, with 1 drop in 5 recorded kills (the item came in build
-- 70888, so few kills are counted since). No other source places it (Icy Veins and ForeverChanges list no source).
-- Lapress is spawned on the realm, has its own loot table (no other creature uses loot id 14473), and that table lacks
-- the toy. Rate: Wowhead's drops over kills, 20%, the rule the realm owner chose for rares under the 10-kill bar
-- (2026_11_19_944, decided 2026-11-19).
--
-- Every row is recorded in everlake_import_rows. Never edit this file once it is deployed: a later fix is a new file.
-- Running it again changes nothing. Not checked in game.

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Rows the Everlake world import added (docs/forever-import.md)';

SET @EVERLAKE_FILE := '2026_11_29_70_world_everlake_lapress_unleashed_swarm.sql';
START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_rare_drops`;
CREATE TEMPORARY TABLE `everlake_rare_drops` (`entry` int unsigned NOT NULL, `item` int unsigned NOT NULL, `chance` float NOT NULL, `comment` varchar(100) NOT NULL, `note` varchar(255) NOT NULL, `lid` int unsigned NOT NULL DEFAULT 0, `missing` tinyint NOT NULL DEFAULT 0, PRIMARY KEY (`entry`, `item`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO `everlake_rare_drops` (`entry`, `item`, `chance`, `comment`, `note`) VALUES
(14473, 286573, 20, 'Lapress: Unleashed Swarm', 'Wowhead Forever item page: 14473 drops 286573, 1 of 5 kills; rate as 2026_11_19_944');

-- the creature's own loot id, while the creature stands somewhere and its table lacks the item
UPDATE `everlake_rare_drops` s SET s.`lid` = COALESCE((SELECT d.`LootID` FROM `creature_template_difficulty` d WHERE d.`Entry` = s.`entry` AND d.`DifficultyID` = 0 AND d.`LootID` > 0), 0);
UPDATE `everlake_rare_drops` s SET s.`missing` = 1 WHERE s.`lid` > 0
  AND EXISTS (SELECT 1 FROM `creature` c WHERE c.`id` = s.`entry`)
  AND NOT EXISTS (SELECT 1 FROM `creature_loot_template` l WHERE l.`Entry` = s.`lid` AND l.`ItemType` = 0 AND l.`Item` = s.`item`)
  AND NOT EXISTS (SELECT 1 FROM `everlake_import_rows` r WHERE r.`tbl` = 'creature_loot_template' AND r.`k1` = s.`lid` AND r.`k2` = 0 AND r.`k3` = s.`item`);
INSERT INTO `creature_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT s.`lid`, 0, s.`item`, s.`chance`, 0, 1, 0, 1, 1, s.`comment` FROM `everlake_rare_drops` s WHERE s.`missing` = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_loot_template', s.`lid`, 0, s.`item`, 0, @EVERLAKE_FILE, s.`note` FROM `everlake_rare_drops` s WHERE s.`missing` = 1;
DROP TEMPORARY TABLE `everlake_rare_drops`;

COMMIT;
