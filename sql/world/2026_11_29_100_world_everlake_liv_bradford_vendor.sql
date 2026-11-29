-- Liv Bradford, the Stormwind bartender, sells nothing on the realm but sells drinks on live.
-- 2026_11_29_100_world_everlake_liv_bradford_vendor.sql: written by hand, not tried in game (2026-11-29).
--
-- Third pass on vendor items after 2026_11_28_96 and 2026_11_28_114: every spawned NPC with a Wowhead Forever "sells" tab
-- (18,031 items) against its npc_vendor rows on the PTR. 143 items are missing.
--   88 are at vendors, and all are what 2026_11_28_96 and 2026_11_28_114 left out: Season of Discovery runes and goods,
--   the Love is in the Air tokens (now at Nicholas Atwood and Innkeeper Karakul as well), Lokhtos Darkbargainer's and
--   Jang's goods with no cost to copy.
--   55 are at NPCs without the vendor flag. Most are quest givers whose rewards Wowhead lists as wares, or the hostile
--   Moonrage Tailor and Leatherworker. "Dapper" Danik Blackshaft 32333 is an Arena Battlemaster; arenas stay out.
--   Liv Bradford 203475 (Bartender) is a plain vendor on live: Icy Veins records her vendor service and the same 6 wares
--   as Wowhead, all for gold (Refreshing Spring Water, Ice Cold Milk, Melon Juice, Sweet Nectar, Moonberry Juice, Morning
--   Glory Dew). On the realm she has only the gossip flag and no gossip menu, so she does nothing.
-- Here she gets the vendor flag in place of the empty gossip flag (her live greeting has no broadcast text in the client
-- data, so she opens her wares directly) and her 6 wares, unlimited, slots 0 to 5.
-- Only while her npcflag is still 1 and she sells nothing. Every change is recorded in everlake_import_rows. Never edit
-- this file once it is deployed: a later fix is a new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_29_100_world_everlake_liv_bradford_vendor.sql';

START TRANSACTION;

SET @LIV_NEW := (SELECT IF(EXISTS (SELECT 1 FROM `creature_template` WHERE `entry` = 203475 AND `npcflag` = 1)
                   AND NOT EXISTS (SELECT 1 FROM `npc_vendor` WHERE `entry` = 203475), 1, 0));
DROP TEMPORARY TABLE IF EXISTS `everlake_liv`;
CREATE TEMPORARY TABLE `everlake_liv` (`slot` SMALLINT NOT NULL, `item` INT UNSIGNED NOT NULL PRIMARY KEY);
INSERT INTO `everlake_liv` VALUES (0,159),(1,1179),(2,1205),(3,1708),(4,1645),(5,8766);
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`, `BonusListIDs`, `PlayerConditionID`, `IgnoreFiltering`, `VerifiedBuild`)
SELECT 203475, l.`slot`, l.`item`, 0, 0, 0, 1, '', 0, 0, 0 FROM `everlake_liv` l WHERE @LIV_NEW = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'npc_vendor', 203475, l.`item`, 0, 1, @EVERLAKE_FILE, 'Wowhead Forever sells and Icy Veins sells: for gold'
FROM `everlake_liv` l WHERE @LIV_NEW = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template', 203475, 0, 0, 100, @EVERLAKE_FILE, 'npcflag 1 -> 128 (vendor; Icy Veins vendor service)' FROM DUAL WHERE @LIV_NEW = 1;
UPDATE `creature_template` SET `npcflag` = 128 WHERE `entry` = 203475 AND `npcflag` = 1 AND @LIV_NEW = 1;
DROP TEMPORARY TABLE `everlake_liv`;

COMMIT;
