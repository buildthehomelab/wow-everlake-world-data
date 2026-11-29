-- The Wooden Figurine (object 375544) in Ashenvale: the warlock quest What Is Love? (65602, Takar the Seer 6244 to Gakin
-- the Darkbinder 6122, then The Binding 65603) asks for the Wooden Figurine item (190309). Using the object casts Create
-- Artifact (367069), which makes the item. The realm had the template but no spawn, so the quest could not be finished.
-- 2026_11_29_100_world_everlake_wooden_figurine.sql: written by hand, not tried in game (2026-11-29).
--
-- What the sources give:
--   - Live: EG Link recorded the object's template on live (type 10, spell 367069), and QuestieDB's player traces record
--     the quest given by Takar and taken by Gakin on WoW: Forever.
--   - Spot: Wowhead Forever's object map, Ashenvale (uiMap 1440) 26.5, 22.1; NorgannonDB 26.61, 22.03. The quest text:
--     "past Maestra's Post. You will see a house nestled amongst the trees." tools/height.py puts the point in that house
--     (3823.45, 171.83): terrain 7.07, a floor at 9.47, another at 17.51, the roof above 29.9.
--   - INFERRED: the floor (the ground floor, 9.47; nothing says which floor live uses), orientation 0 and a 120 s respawn.
--
-- Own guid block 920027940-920027949 (920027940 used). The spawn is added only while its guid is free and the object has
-- no spawn yet, and recorded in everlake_import_rows. Never edit this file once it is deployed: a later fix is a new file.
-- Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_29_100_world_everlake_wooden_figurine.sql';

START TRANSACTION;

SET @everlake_add := EXISTS (SELECT 1 FROM `gameobject_template` WHERE `entry` = 375544 AND `type` = 10 AND `Data10` = 367069)
  AND NOT EXISTS (SELECT 1 FROM `gameobject` WHERE `guid` = 920027940)
  AND NOT EXISTS (SELECT 1 FROM `gameobject` WHERE `id` = 375544);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnDifficulties`, `phaseUseFlags`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `StringId`, `VerifiedBuild`)
SELECT 920027940, 375544, 1, 0, 0, '0', 0, 0, 0, -1, 3823.45, 171.83, 9.47, 0, 0, 0, 0, 1, 120, 255, 1, '', NULL, 0
FROM DUAL WHERE @everlake_add;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `file`, `note`)
SELECT 'gameobject', 920027940, @EVERLAKE_FILE, 'Wowhead Forever object map 26.5 22.1 + NorgannonDB; height.py; floor, orientation and respawn INFERRED'
FROM DUAL WHERE @everlake_add;

COMMIT;
