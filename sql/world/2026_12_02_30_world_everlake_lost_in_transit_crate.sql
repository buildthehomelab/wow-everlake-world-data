-- Lost in Transit (93663): a crate in the Swamp of Sorrows gives the Courier's Shipment (260452), which nothing gave.
-- 2026_12_02_30_world_everlake_lost_in_transit_crate.sql: written by hand, not tried in game (2026-12-02).
--
-- From live: the spot (one of the two places where ForeverDB.net's players got the objective, map 29.9, 54.4; height from
-- the server's maps), the spell (1266359 "Collect Courier's Shipment", the only one that makes the item) and the item.
-- A STAND-IN: the object itself. No source records what players use there, so its entry 9276100, name, look (the wooden
-- crate of Shipment of Iron 1736) and rotation are made up. Replace it once live's object is recorded.
-- Type 10 (goober): works only while the quest is incomplete (Data1), the player casts the spell (Data10, Data23), and it is
-- gone for that player alone (Data5, Data20) until it comes back after 60 seconds.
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

START TRANSACTION;
SET @everlake_add := (
    EXISTS (SELECT 1 FROM `quest_objectives` WHERE `QuestID` = 93663 AND `Type` = 1 AND `ObjectID` = 260452)
    AND NOT EXISTS (SELECT 1 FROM `gameobject_template` WHERE `entry` = 9276100)
    AND NOT EXISTS (SELECT 1 FROM `gameobject` WHERE `guid` = 920020500)
    AND NOT EXISTS (SELECT 1 FROM `everlake_import_rows` WHERE `tbl` = 'gameobject_template' AND `k1` = 9276100)
);
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data1`,
    `Data5`, `Data10`, `Data20`, `Data23`, `VerifiedBuild`)
SELECT 9276100, 10, 31, 'Courier''s Shipment', '', '', '', 1, 93663, 1, 1266359, 1, 1, 0 WHERE @everlake_add;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnDifficulties`, `phaseUseFlags`, `PhaseId`, `PhaseGroup`,
    `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`,
    `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `StringId`, `VerifiedBuild`)
SELECT 920020500, 9276100, 0, 8, 0, '0', 0, 0, 0, -1, -10454, -2907, 20.44, 0, 0, 0, 0, 1, 60, 100, 1, '', NULL, 0
WHERE @everlake_add;
INSERT INTO `everlake_import_rows` (`tbl`, `k1`, `file`, `note`)
SELECT x.`tbl`, x.`k1`, '2026_12_02_30_world_everlake_lost_in_transit_crate.sql', x.`note`
FROM (
    SELECT 'gameobject_template' `tbl`, 9276100 `k1`, 'stand-in object; spell 1266359 from the client' `note`
    UNION ALL SELECT 'gameobject', 920020500, 'foreverdb objective position; height from maps'
) x
WHERE @everlake_add;
COMMIT;
