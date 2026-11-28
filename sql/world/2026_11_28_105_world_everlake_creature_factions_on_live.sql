-- Creatures whose faction makes them friendly where live has them hostile, or the other way round.
-- 2026_11_28_105_world_everlake_creature_factions_on_live.sql: written by hand, not tried in game (2026-11-28).
--
-- Sources: NorgannonDB's npcs.lua (the faction template live Forever gave each NPC, 10,121 NPCs), Wowhead's "React" line
-- and EG Link's reaction counts. The realm differs from NorgannonDB on 1,178 creatures, but most differences do not change
-- how the creature treats players (totems, companion pets and player summons carry their owner's faction on live), so each
-- faction was turned into its reaction to an Alliance and a Horde player with FactionTemplate.db2 and Faction.db2 (build
-- 70399). A creature changes only when the realm's reaction differs from Wowhead's and NorgannonDB's template gives
-- Wowhead's reaction; where Wowhead has no React line, EG Link's reaction counts (80% or more of sightings) stand in for it.
-- 23 creatures passed. Changed here (20):
--   the six Lunar Festival city Revelers 15694/15719/15905-15908 (city factions -> 35, friendly to both, as on live),
--   The Abominable Greench 13602 (69 -> 14, hostile), Balos Jacken 5089 (84 -> 14; his own script turns him friendly
--   when he gives up), Gazban 2624 (14 -> 35), Lathoric the Black 8391 (120 -> 54; Dorius becomes him and took his
--   friendly faction), the Urok Enforcer 10601 and Urok Ogre Magus 10602 (7 -> 40), the Theramore Skirmisher 5044,
--   Private Hallan 5045 and Lieutenant Caldwell 5046 (35 -> 151), Ward of Laze 2667 (7 -> 45), Force of Nature 4795
--   (90 -> 84), Crawler 6250 (7 -> 18), and the Elemental Protection Totem 6016 (7 -> 74) and Lava Spout Totem 6017
--   (7 -> 59), these two by EG Link alone.
-- Left alone: Anachronos 15192 (both sources show him hostile, but he gives 26 quests), the Summoned Voidwalker 5676 (the
-- warlock quest fight; Wowhead's friendly is wrong) and the Affray Challenger 6240 (its C++ script sets its faction).
-- Each row changes only while it still has the realm's old faction. Every changed creature is recorded in
-- everlake_import_rows. Never edit this file once it is deployed: a later fix is a new file. Running it again changes
-- nothing.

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
SET @EVERLAKE_FILE := '2026_11_28_105_world_everlake_creature_factions_on_live.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_faction`;
CREATE TEMPORARY TABLE `everlake_faction` (
  `entry` INT UNSIGNED NOT NULL PRIMARY KEY,
  `old_faction` INT UNSIGNED NOT NULL,
  `new_faction` INT UNSIGNED NOT NULL,
  `src` TINYINT UNSIGNED NOT NULL COMMENT '1 NorgannonDB + Wowhead, 2 NorgannonDB + EG Link'
);
INSERT INTO `everlake_faction` (`entry`, `old_faction`, `new_faction`, `src`) VALUES
(2624, 14, 35, 1),     -- Gazban
(2667, 7, 45, 1),      -- Ward of Laze
(4795, 90, 84, 1),     -- Force of Nature
(5044, 35, 151, 1),    -- Theramore Skirmisher
(5045, 35, 151, 1),    -- Private Hallan
(5046, 35, 151, 1),    -- Lieutenant Caldwell
(5089, 84, 14, 1),     -- Balos Jacken
(6016, 7, 74, 2),      -- Elemental Protection Totem
(6017, 7, 59, 2),      -- Lava Spout Totem
(6250, 7, 18, 1),      -- Crawler
(8391, 120, 54, 1),    -- Lathoric the Black
(10601, 7, 40, 1),     -- Urok Enforcer
(10602, 7, 40, 1),     -- Urok Ogre Magus
(13602, 69, 14, 1),    -- The Abominable Greench
(15694, 774, 35, 1),   -- Stormwind Reveler
(15719, 775, 35, 1),   -- Thunder Bluff Reveler
(15905, 774, 35, 1),   -- Darnassus Reveler
(15906, 774, 35, 1),   -- Ironforge Reveler
(15907, 775, 35, 1),   -- Undercity Reveler
(15908, 775, 35, 1);   -- Orgrimmar Reveler

INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template', x.`entry`, 0, 0, 105, @EVERLAKE_FILE,
       CONCAT('faction ', x.`old_faction`, ' -> ', x.`new_faction`,
              IF(x.`src` = 1, ' (NorgannonDB + Wowhead React)', ' (NorgannonDB + EG Link reactions)'))
FROM `everlake_faction` x JOIN `creature_template` t ON t.`entry` = x.`entry` AND t.`faction` = x.`old_faction`;
UPDATE `creature_template` t JOIN `everlake_faction` x ON x.`entry` = t.`entry` AND t.`faction` = x.`old_faction`
SET t.`faction` = x.`new_faction`;
DROP TEMPORARY TABLE `everlake_faction`;

COMMIT;
