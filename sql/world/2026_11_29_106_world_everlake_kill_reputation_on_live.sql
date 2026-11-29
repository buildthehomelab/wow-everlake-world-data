-- Creatures that give reputation when killed on live but nothing on the realm.
-- 2026_11_29_106_world_everlake_kill_reputation_on_live.sql: written by hand, not tried in game (2026-11-29).
--
-- Checked: the 415 spawned creatures whose Wowhead Forever page records kill reputation (the tracker's crawl so far)
-- against creature_onkill_reputation. 16 have no row on the realm and get Wowhead's first faction, value and cap:
--   Argent Dawn: Scarlet Hunter (5, up to Neutral), Lord Maldazzar (25, Honored), Putridius (15, Neutral), Naxxramas's
--   Patchwork Golem and Embalming Slime (25, Honored), Thane Korth'azz and Lady Blaumeux (25).
--   Wildhammer Clan: Zalas Witherbark, Retherokk the Berserker, Mith'rethis the Enchanter, Witherheart the Stalker and
--   Zul'arek Hatefowler (25, Neutral), Vilebranch Wolf Pup and Witherbark Goliath (5, Neutral).
--   Booty Bay: Compact Harvest Reaper (5, Friendly). Zandalar Tribe: Zulian Stalker (4).
-- Wowhead's cap ("until") is the realm's MaxStanding (they agree on 93 Honored, 70 Friendly and 104 uncapped rows of the
-- creatures both have); no cap is 7 (Exalted).
-- Left out: Broken Tooth (Wowhead gives Frostwolf Clan 1, which looks wrong), Wowhead's second entries for other
-- difficulties, and the 145 creatures whose realm values differ from Wowhead's (a separate pass).
-- Rows only go in while the creature has no creature_onkill_reputation row. Every added row is recorded in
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
SET @EVERLAKE_FILE := '2026_11_29_106_world_everlake_kill_reputation_on_live.sql';

START TRANSACTION;

-- creature, faction, value per kill, standing cap, name
DROP TEMPORARY TABLE IF EXISTS `everlake_krep`;
CREATE TEMPORARY TABLE `everlake_krep` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `faction` SMALLINT NOT NULL, `val` INT NOT NULL,
  `cap` TINYINT NOT NULL, `name` VARCHAR(100) NOT NULL);
INSERT INTO `everlake_krep` (`entry`, `faction`, `val`, `cap`, `name`) VALUES
(1831, 529, 5, 3, 'Scarlet Hunter'),
(1848, 529, 25, 5, 'Lord Maldazzar'),
(1850, 529, 15, 3, 'Putridius'),
(2605, 471, 25, 3, 'Zalas Witherbark'),
(2676, 21, 5, 4, 'Compact Harvest Reaper'),
(2680, 471, 5, 3, 'Vilebranch Wolf Pup'),
(8216, 471, 25, 3, 'Retherokk the Berserker'),
(8217, 471, 25, 3, 'Mith''rethis the Enchanter'),
(8218, 471, 25, 3, 'Witherheart the Stalker'),
(8219, 471, 25, 3, 'Zul''arek Hatefowler'),
(15067, 270, 4, 7, 'Zulian Stalker'),
(16017, 529, 25, 5, 'Patchwork Golem'),
(16024, 529, 25, 5, 'Embalming Slime'),
(16064, 529, 25, 7, 'Thane Korth''azz'),
(16065, 529, 25, 7, 'Lady Blaumeux'),
(218032, 471, 5, 3, 'Witherbark Goliath');
DELETE k FROM `everlake_krep` k
WHERE NOT EXISTS (SELECT 1 FROM `creature_template` t WHERE t.`entry` = k.`entry`)
   OR EXISTS (SELECT 1 FROM `creature_onkill_reputation` o WHERE o.`creature_id` = k.`entry`);
INSERT INTO `creature_onkill_reputation` (`creature_id`, `RewOnKillRepFaction1`, `RewOnKillRepFaction2`, `MaxStanding1`, `IsTeamAward1`,
    `RewOnKillRepValue1`, `MaxStanding2`, `IsTeamAward2`, `RewOnKillRepValue2`, `TeamDependent`)
SELECT k.`entry`, k.`faction`, 0, k.`cap`, 0, k.`val`, 0, 0, 0, 0 FROM `everlake_krep` k;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_onkill_reputation', k.`entry`, 0, 0, 0, @EVERLAKE_FILE,
       CONCAT('faction ', k.`faction`, ' +', k.`val`, ' up to standing ', k.`cap`, ' (Wowhead Forever)') FROM `everlake_krep` k;
DROP TEMPORARY TABLE `everlake_krep`;

COMMIT;
