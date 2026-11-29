-- Deadmines and Wailing Caverns: treasure chests spread over the dungeon again, as in the vanilla world.
-- 2026_11_29_95_world_everlake_dungeon_chest_pools.sql: written by hand, not tried in game (2026-11-28).
--
-- Reported in game: no chests in the back half of the Deadmines. The realm's chest spots are the VMaNGOS ones (guid +
-- 30,000,000, from the core's forever baseline), but they sit in TrinityCore's flat pools, not in VMaNGOS' pools:
--   Deadmines: pool 253 holds 6 Large Battered Chest (75293) spots and keeps 2 out, drawn from anywhere, so a run can
--     find both in the Mast Room and none on the way to the ship (1 run in 5). VMaNGOS splits the spots in three
--     pools of one chest each (Mast Room 1, Goblin Foundry 57, Ironclad Cove 105) under mother pool 253 that keeps 2 of
--     the 3 out. The Ironclad Cove pool also has a fourth spot (VMaNGOS guid 1164, under the cliff at -155 -914) that
--     the realm lacks, and the Box of Assorted Parts (19019) set lacks VMaNGOS guid 1161 at the cove's entrance.
--   Wailing Caverns: pool 254 holds 8 spots and keeps 2 out. VMaNGOS keeps 3 of its 6 southern spots (pool 254) and 1
--     of its 2 northern ones (pool 419) out: 4 chests a run.
-- Fixed here: the realm gets VMaNGOS' pool layout (pool ids 920096000 to 920096003 for the new pools, a block of their
-- own) and the two missing spots, at VMaNGOS' positions and rotations, with the realm's 7 day respawn of the
-- neighbouring spots (VMaNGOS gives the box 5 minutes; the realm's other boxes have 7 days).
--
-- Checked the same way and left alone (VMaNGOS 1.12 db 6a1409d and AzerothCore's base world against the PTR): every
-- other chest, coffer, cache, strongbox, crate and barrel spot in the 24 classic dungeons and raids is on the realm,
-- and the open-world chest pools keep as many out as VMaNGOS' (Small Lockbox 9, Troll Chest 10, Battered and Tattered
-- Chests per zone). Forever's own dungeons have no reference world and are not covered.
-- Pools are changed only while they stand as the import left them. Every row added or changed is recorded in
-- everlake_import_rows.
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

SET @EVERLAKE_FILE := '2026_11_29_95_world_everlake_dungeon_chest_pools.sql';
SET @EVERLAKE_NOTE := 'VMaNGOS 1.12 pools 1/57/105/253/254/419, guids 1161/1164 (db 6a1409d)';

START TRANSACTION;

-- The two missing spots, where their guid is free and nothing of the same object stands within 5 yards.
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnDifficulties`, `PhaseId`, `PhaseGroup`,
  `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`,
  `spawntimesecs`, `animprogress`, `state`, `ScriptName`, `StringId`, `VerifiedBuild`)
SELECT s.`guid`, s.`id`, 36, 0, 0, '1', 0, 0, s.`x`, s.`y`, s.`z`, s.`o`, 0, 0, s.`r2`, s.`r3`, 604800, 100, 1, '', NULL, 0
FROM (
  SELECT 30001164 AS `guid`, 75293 AS `id`, -155.3 AS `x`, -913.896 AS `y`, 10.2809 AS `z`, 0.90757 AS `o`,
         0.438371 AS `r2`, 0.898794 AS `r3`                                          -- Large Battered Chest, Ironclad Cove
  UNION ALL SELECT 30001161, 19019, -43.0481, -691.144, 4.21301, 2.94959, 0.995396, 0.095851  -- Box of Assorted Parts
) s
WHERE NOT EXISTS (SELECT 1 FROM `gameobject` g WHERE g.`guid` = s.`guid`)
  AND NOT EXISTS (SELECT 1 FROM `gameobject` g WHERE g.`map` = 36 AND g.`id` = s.`id`
                  AND POW(g.`position_x` - s.`x`, 2) + POW(g.`position_y` - s.`y`, 2) < 25);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'gameobject', g.`guid`, 0, 0, 0, @EVERLAKE_FILE, @EVERLAKE_NOTE FROM `gameobject` g
WHERE (g.`guid` = 30001164 AND g.`id` = 75293 AND g.`map` = 36) OR (g.`guid` = 30001161 AND g.`id` = 19019 AND g.`map` = 36);

-- Deadmines: three section pools of one chest each under pool 253 (2 of the 3 out), while 253 is still the flat pool
-- of the 6 imported spots.
SET @EVERLAKE_DM := (SELECT COUNT(*) = 1 FROM `pool_template` WHERE `entry` = 253 AND `max_limit` = 2)
  AND (SELECT COUNT(*) FROM `pool_members` WHERE `poolSpawnId` = 253 AND `type` = 1
       AND `spawnId` IN (30025445, 30026198, 30030538, 30000899, 30026210, 30030540)) = 6
  AND (SELECT COUNT(*) FROM `pool_members` WHERE `poolSpawnId` = 253 AND NOT (`type` = 1
       AND `spawnId` IN (30025445, 30026198, 30030538, 30000899, 30026210, 30030540))) = 0
  AND (SELECT COUNT(*) FROM `pool_template` WHERE `entry` BETWEEN 920096000 AND 920096002) = 0;

INSERT INTO `pool_template` (`entry`, `max_limit`, `description`)
SELECT p.`entry`, 1, p.`description` FROM (
  SELECT 920096000 AS `entry`, 'Deadmines - Large Battered Chest (Mast Room)' AS `description`
  UNION ALL SELECT 920096001, 'Deadmines - Large Battered Chest (Goblin Foundry)'
  UNION ALL SELECT 920096002, 'Deadmines - Large Battered Chest (Ironclad Cove)'
) p WHERE @EVERLAKE_DM = 1;
UPDATE `pool_members` m
SET m.`poolSpawnId` = CASE WHEN m.`spawnId` IN (30025445, 30026198) THEN 920096000
                           WHEN m.`spawnId` = 30030538 THEN 920096001 ELSE 920096002 END,
    m.`description` = 'Deadmines - Large Battered Chest'
WHERE @EVERLAKE_DM = 1 AND m.`type` = 1 AND m.`poolSpawnId` = 253;
INSERT INTO `pool_members` (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`)
SELECT 1, 30001164, 920096002, 0, 'Deadmines - Large Battered Chest' FROM DUAL
WHERE @EVERLAKE_DM = 1 AND EXISTS (SELECT 1 FROM `gameobject` WHERE `guid` = 30001164 AND `id` = 75293)
  AND NOT EXISTS (SELECT 1 FROM `pool_members` WHERE `type` = 1 AND `spawnId` = 30001164);
INSERT INTO `pool_members` (`type`, `spawnId`, `poolSpawnId`, `chance`, `description`)
SELECT 2, p.`entry`, 253, 0, p.`description` FROM `pool_template` p
WHERE @EVERLAKE_DM = 1 AND p.`entry` BETWEEN 920096000 AND 920096002;

INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'pool_template', p.`entry`, 0, 0, 0, @EVERLAKE_FILE, @EVERLAKE_NOTE FROM `pool_template` p
WHERE @EVERLAKE_DM = 1 AND p.`entry` BETWEEN 920096000 AND 920096002;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'pool_members', m.`type`, m.`spawnId`, 0, 0, @EVERLAKE_FILE,
       IF(m.`type` = 2, 'section pool under Deadmines pool 253', 'moved from pool 253 to its section pool')
FROM `pool_members` m WHERE @EVERLAKE_DM = 1 AND m.`poolSpawnId` IN (253, 920096000, 920096001, 920096002);

-- Wailing Caverns: the two northern spots get a pool of their own (1 out), the six southern ones keep pool 254 with 3
-- out, while 254 is still the flat pool of the 8 imported spots.
SET @EVERLAKE_WC := (SELECT COUNT(*) = 1 FROM `pool_template` WHERE `entry` = 254 AND `max_limit` = 2)
  AND (SELECT COUNT(*) FROM `pool_members` WHERE `poolSpawnId` = 254 AND `type` = 1) = 8
  AND (SELECT COUNT(*) FROM `pool_members` WHERE `poolSpawnId` = 254 AND `type` = 1
       AND `spawnId` IN (30000286, 30000287, 30025446, 30035621, 30035647, 30035652, 30000288, 30031999)) = 8
  AND (SELECT COUNT(*) FROM `pool_template` WHERE `entry` = 920096003) = 0;

INSERT INTO `pool_template` (`entry`, `max_limit`, `description`)
SELECT 920096003, 1, 'Wailing Caverns - Large Battered Chest (North)' FROM DUAL WHERE @EVERLAKE_WC = 1;
UPDATE `pool_members` SET `poolSpawnId` = 920096003
WHERE @EVERLAKE_WC = 1 AND `type` = 1 AND `poolSpawnId` = 254 AND `spawnId` IN (30000288, 30031999);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'pool_template', 254, 0, 0, 0, @EVERLAKE_FILE, 'max_limit 2 -> 3, the southern spots only' FROM DUAL WHERE @EVERLAKE_WC = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'pool_template', 920096003, 0, 0, 0, @EVERLAKE_FILE, @EVERLAKE_NOTE FROM DUAL WHERE @EVERLAKE_WC = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'pool_members', 1, m.`spawnId`, 0, 0, @EVERLAKE_FILE, 'moved from pool 254 to the northern pool'
FROM `pool_members` m WHERE @EVERLAKE_WC = 1 AND m.`type` = 1 AND m.`poolSpawnId` = 920096003;
UPDATE `pool_template` SET `max_limit` = 3, `description` = 'Wailing Caverns - Large Battered Chest (South)'
WHERE @EVERLAKE_WC = 1 AND `entry` = 254;

COMMIT;
