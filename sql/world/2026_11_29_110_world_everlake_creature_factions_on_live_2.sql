-- Creatures whose faction makes them neutral where live has them hostile or friendly: second pass.
-- 2026_11_29_110_world_everlake_creature_factions_on_live_2.sql: written by hand, not tried in game (2026-11-29).
--
-- Rechecked after 2026_11_28_105 with its rule: a creature changes only when its realm faction template differs from
-- NorgannonDB's (the template live Forever gives it), the two templates react differently to an Alliance and a Horde
-- player (FactionTemplate.db2 and Faction.db2), and NorgannonDB's template reacts as Wowhead Forever's "React" line says.
-- Of 330 spawned creatures whose template differs, 133 react the same either way, 44 have no React line, 43 do not
-- match Wowhead either way, and 11 pass. Changed here (10):
--   the Scourge Invasion's Argent Dawn NPCs (Keeper of the Rolls, Argent Emissary, Argent Dawn Paladin, Crusader and
--   Champion, Argent Quartermaster and Outfitter, and Guard Didier): the realm gives them the Argent Dawn's own faction,
--   so a player who has not earned Argent Dawn reputation sees them neutral; live has them friendly to everyone (35).
--   Death's Head Ward Keeper 4625 (153 -> 154) and the Hive'Zora Tunneler 11726 (311 -> 310): neutral on the realm,
--   hostile on live.
-- Left alone: the Stone Keeper 4857, whose Uldaman script sets its faction when it wakes; Anachronos 15192, as before.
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
SET @EVERLAKE_FILE := '2026_11_29_110_world_everlake_creature_factions_on_live_2.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_faction`;
CREATE TEMPORARY TABLE `everlake_faction` (
  `entry` INT UNSIGNED NOT NULL PRIMARY KEY,
  `old_faction` INT UNSIGNED NOT NULL,
  `new_faction` INT UNSIGNED NOT NULL
);
INSERT INTO `everlake_faction` (`entry`, `old_faction`, `new_faction`) VALUES
(4625, 153, 154),     -- Death's Head Ward Keeper
(11726, 311, 310),    -- Hive'Zora Tunneler
(16226, 1624, 35),    -- Guard Didier
(16281, 814, 35),     -- Keeper of the Rolls
(16285, 814, 35),     -- Argent Emissary
(16395, 814, 35),     -- Argent Dawn Paladin
(16433, 814, 35),     -- Argent Dawn Crusader
(16434, 814, 35),     -- Argent Dawn Champion
(16786, 794, 35),     -- Argent Quartermaster
(16787, 814, 35);     -- Argent Outfitter

INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template', x.`entry`, 0, 0, 110, @EVERLAKE_FILE,
       CONCAT('faction ', x.`old_faction`, ' -> ', x.`new_faction`, ' (NorgannonDB + Wowhead React)')
FROM `everlake_faction` x JOIN `creature_template` t ON t.`entry` = x.`entry` AND t.`faction` = x.`old_faction`;
UPDATE `creature_template` t JOIN `everlake_faction` x ON x.`entry` = t.`entry` AND t.`faction` = x.`old_faction`
SET t.`faction` = x.`new_faction`;
DROP TEMPORARY TABLE `everlake_faction`;

COMMIT;
