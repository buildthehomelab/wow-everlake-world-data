-- Hyjal Silphium (object 654624) in Mount Hyjal: the herb that Herbs for the Bruised and Weary (96616) asks for twelve of
-- (item 274979, quest item). The realm had no template for the object, so nothing gave the item and the quest could not
-- be finished.
-- 2026_11_29_90_world_everlake_hyjal_silphium.sql: written by hand, not tried in game (2026-11-29).
--
-- What the sources give:
--   - Template: EG Link's object records of live (the client's own query data) and Icy Veins' gameobject record agree:
--     type 3 (chest), display 125683, size 0.3, Data0 lock 259 (herbalism, any skill: Wowhead "Requires Herbalism (1)"),
--     Data1 loot 141343, Data20 4097, content tuning 5841, quest item 274979. The same shape as the realm's Tomb Weed
--     694732, another Forever quest herb.
--   - Loot: EG Link's live loot windows: 274979 in all 7 windows, 13 in all (quest only). MinCount 1, MaxCount 3 are
--     INFERRED from that average of 1.9.
--   - Spawns: Wowhead Forever's object map has 15 points in Mount Hyjal (uiMap 2482), QuestieDB's traces 10, EG Link
--     6 with world X/Y; Wowhead's points converted by tools/height.py fall within 0.2 yards of EG Link's. Four of
--     Wowhead's points are the same herb recorded twice (3.5 yards apart); one of each pair is kept, so 11 spawns. Heights
--     are terrain from tools/height.py, except the spot at 37.3, 46.2, which stands on a model 1.7 yards above it.
--     Orientation 0 and a 300 s respawn (Tomb Weed's) are INFERRED.
--
-- Own guid block 920027920-920027939 (920027920-920027930 used). Each row is added only while missing and recorded in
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
SET @EVERLAKE_FILE := '2026_11_29_90_world_everlake_hyjal_silphium.sql';

START TRANSACTION;

-- 1. Template
SET @everlake_add := NOT EXISTS (SELECT 1 FROM `gameobject_template` WHERE `entry` = 654624);
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `Data0`, `Data1`, `Data2`, `Data3`, `Data4`, `Data5`, `Data6`, `Data7`, `Data8`, `Data9`, `Data10`, `Data11`, `Data12`, `Data13`, `Data14`, `Data15`, `Data16`, `Data17`, `Data18`, `Data19`, `Data20`, `Data21`, `Data22`, `Data23`, `Data24`, `Data25`, `Data26`, `Data27`, `Data28`, `Data29`, `Data30`, `Data31`, `Data32`, `Data33`, `Data34`, `ContentTuningId`, `RequiredLevel`, `AIName`, `ScriptName`, `StringId`, `VerifiedBuild`)
SELECT 654624, 3, 125683, 'Hyjal Silphium', '', '', '', 0.3, 259, 141343, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4097, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5841, 1, '', '', NULL, 0
FROM DUAL WHERE @everlake_add;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `file`, `note`)
SELECT 'gameobject_template', 654624, @EVERLAKE_FILE, 'EG Link object_details + Icy Veins gameobject=654624' FROM DUAL WHERE @everlake_add;

-- 2. Quest item and loot
INSERT INTO `gameobject_questitem` (`GameObjectEntry`, `Idx`, `ItemId`, `VerifiedBuild`)
SELECT 654624, 0, 274979, 0 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `gameobject_questitem` WHERE `GameObjectEntry` = 654624)
  AND EXISTS (SELECT 1 FROM `gameobject_template` WHERE `entry` = 654624 AND `Data1` = 141343);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `file`, `note`)
SELECT 'gameobject_questitem', 654624, 0, @EVERLAKE_FILE, 'Icy Veins gameobject_quest_item'
FROM `gameobject_questitem` WHERE `GameObjectEntry` = 654624 AND `Idx` = 0 AND `ItemId` = 274979 AND `VerifiedBuild` = 0;

SET @everlake_loot := NOT EXISTS (SELECT 1 FROM `gameobject_loot_template` WHERE `Entry` = 141343)
  AND EXISTS (SELECT 1 FROM `gameobject_template` WHERE `entry` = 654624 AND `Data1` = 141343);
INSERT INTO `gameobject_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT 141343, 0, 274979, 100, 1, 1, 0, 1, 3, 'Hyjal Silphium (EG Link: 7 of 7 loots, 13 items)' FROM DUAL WHERE @everlake_loot;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `file`, `note`)
SELECT 'gameobject_loot_template', 141343, 0, 274979, @EVERLAKE_FILE, 'EG Link loot 654624: 7 of 7, 13 items; counts INFERRED' FROM DUAL WHERE @everlake_loot;

-- 3. Spawns (map 1, Mount Hyjal)
DROP TEMPORARY TABLE IF EXISTS `everlake_silphium`;
CREATE TEMPORARY TABLE `everlake_silphium` (`guid` bigint unsigned NOT NULL PRIMARY KEY, `x` float NOT NULL, `y` float NOT NULL, `z` float NOT NULL, `point` varchar(20) NOT NULL);
INSERT INTO `everlake_silphium` (`guid`, `x`, `y`, `z`, `point`) VALUES
(920027920, 5290.38, -1874.50, 1355.15, '27.4 43.8'),
(920027921, 5288.06, -1943.95, 1330.85, '29.4 43.9'),
(920027922, 5292.69, -1954.37, 1326.41, '29.7 43.7'),
(920027923, 5313.52, -1957.85, 1321.69, '29.8 42.8'),
(920027924, 5255.66, -2013.41, 1285.55, '31.4 45.3'),
(920027925, 5352.87, -2048.14, 1290.65, '32.4 41.1'),
(920027926, 5144.56, -2082.87, 1298.42, '33.4 50.1'),
(920027927, 5278.81, -2110.65, 1265.31, '34.2 44.3'),
(920027928, 5146.87, -2128.02, 1296.04, '34.7 50.0'),
(920027929, 5234.83, -2218.31, 1264.92, '37.3 46.2'),
(920027930, 5188.54, -2266.94, 1267.99, '38.7 48.2');
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnDifficulties`, `phaseUseFlags`, `PhaseId`, `PhaseGroup`, `terrainSwapMap`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `StringId`, `VerifiedBuild`)
SELECT s.`guid`, 654624, 1, 0, 0, '0', 0, 0, 0, -1, s.`x`, s.`y`, s.`z`, 0, 0, 0, 0, 1, 300, 255, 1, '', NULL, 0
FROM `everlake_silphium` s
WHERE EXISTS (SELECT 1 FROM `gameobject_template` t WHERE t.`entry` = 654624)
  AND NOT EXISTS (SELECT 1 FROM `gameobject` g WHERE g.`guid` = s.`guid`)
  AND NOT EXISTS (SELECT 1 FROM `everlake_import_rows` r WHERE r.`tbl` = 'gameobject' AND r.`k1` = s.`guid`);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `file`, `note`)
SELECT 'gameobject', s.`guid`, @EVERLAKE_FILE, CONCAT('Wowhead Forever object map ', s.`point`, '; height.py; orientation and respawn INFERRED')
FROM `everlake_silphium` s JOIN `gameobject` g ON g.`guid` = s.`guid` AND g.`id` = 654624;
DROP TEMPORARY TABLE `everlake_silphium`;

COMMIT;
