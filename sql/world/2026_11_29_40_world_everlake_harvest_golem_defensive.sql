-- Harvest Golem V000-A 212252 (Westfall): spawns defensive as on live, and its second spawn leaves Sentinel Hill.
-- 2026_11_29_40_world_everlake_harvest_golem_defensive.sql: written by hand, not tried in game (2026-11-28).
--
-- Reported 11-28: the golem stood at the Sentinel Hill flight point and killed the guards, the flight master and players.
-- It is a level 60 elite (live addon levels 60-60; the kill target of quest 84213, level 62), so nothing in town lasts.
--
--   1. Live client data (EG Link creature_details, builds 70959-71139) gives it creature flags [0, 0x04000000, 0]:
--      static flags 2 = 0x04000000, Spawn Defensive. It walks its route and fights only when attacked. Our row came from
--      Karrz 0139 (core 2026_11_22_60) with no static flags, so it aggroed on everything in range. Set here; the core
--      starts creatures with that flag defensive (core Creature::InitializeReactState, same day). No other creature on
--      the realm carries the flag.
--   2. Spawn 47600001 was moved onto a pin 23 yards from the flight point (file 2026_11_28_20). The live sightings
--      (Icy Veins addon points, 40 in Westfall) trace one route leaving Sentinel Hill north-east; the town guards attack
--      any monster near them, so a spawn in town still ends in a fight. Moves onto the route sighting 188 yards from the
--      flight point (-10442.1 1064.0, terrain z 50.70 from tools/height.py). Spawn 47600000 (289 yards out) stays.
--
-- Rows change only while they are as the earlier files left them. Every change is recorded in everlake_import_rows.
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
SET @EVERLAKE_FILE := '2026_11_29_40_world_everlake_harvest_golem_defensive.sql';

START TRANSACTION;

-- 1. Spawn Defensive (static flags 2 = 0x04000000), only while the row still has no static flags 2
INSERT INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_difficulty', d.`Entry`, d.`DifficultyID`, 0, 0, @EVERLAKE_FILE,
  'Harvest Golem V000-A StaticFlags2 0x04000000 Spawn Defensive (EG Link live creature flags)'
FROM `creature_template_difficulty` d WHERE d.`Entry` = 212252 AND d.`DifficultyID` = 0 AND d.`StaticFlags2` = 0
ON DUPLICATE KEY UPDATE `file` = VALUES(`file`), `note` = VALUES(`note`);
UPDATE `creature_template_difficulty` SET `StaticFlags2` = 0x04000000
WHERE `Entry` = 212252 AND `DifficultyID` = 0 AND `StaticFlags2` = 0;

-- 2. Spawn 47600001 out of Sentinel Hill, only while it stands where file 2026_11_28_20 put it
INSERT INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature', c.`guid`, 0, 0, 0, @EVERLAKE_FILE,
  'Harvest Golem V000-A off the Sentinel Hill flight point onto its live route (188 yd out)'
FROM `creature` c WHERE c.`guid` = 47600001 AND c.`id` = 212252
  AND ABS(c.`position_x` - -10627.3) < 1 AND ABS(c.`position_y` - 1060.2) < 1
ON DUPLICATE KEY UPDATE `file` = VALUES(`file`), `note` = VALUES(`note`);
UPDATE `creature` SET `position_x` = -10442.1, `position_y` = 1064.0, `position_z` = 50.70
WHERE `guid` = 47600001 AND `id` = 212252
  AND ABS(`position_x` - -10627.3) < 1 AND ABS(`position_y` - 1060.2) < 1;

COMMIT;
