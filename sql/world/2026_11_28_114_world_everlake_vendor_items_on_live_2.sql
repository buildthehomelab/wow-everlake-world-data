-- Vendors that sell an item on live but not on the realm, second pass.
-- 2026_11_28_114_world_everlake_vendor_items_on_live_2.sql: written by hand, not tried in game (2026-11-28).
--
-- Rechecked after 2026_11_28_96 and 2026_11_28_97: every spawned NPC with a Wowhead Forever "sells" tab against its
-- npc_vendor rows on the PTR. 558 items are missing, 456 of them at NPCs without the vendor flag (quest givers such as
-- the Argent Dawn and Cenarion Circle tier-set NPCs, whose rewards Wowhead lists as wares). Of the 102 at vendors, all but
-- one are what 2026_11_28_96 left out on purpose: Season of Discovery runes and goods (Rix and Pix Xizzix, Elaine Compton,
-- Jornah, Dokimi, Gishah, Tamelyn Aldridge, Marcy Baker, Mai'zin), Love is in the Air wares, Lokhtos Darkbargainer's and
-- Jang's goods with no cost to copy, and items the client does not have (Duke Hydraxis's 227915-233213, Enkles's and
-- Apothecary Quinard's 235497 and 235825).
-- Added: Recipe: Alchemist's Stone 13517 at Dala Fairmaw 256629, for 10 Deadwood Tribal Beads as on live: ExtendedCost
-- 11562, which she already uses for her other 10-bead wares; unlimited stock, the slot after her last.
-- Only while she does not sell it. The row is recorded in everlake_import_rows. Never edit this file once it is deployed:
-- a later fix is a new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_28_114_world_everlake_vendor_items_on_live_2.sql';

START TRANSACTION;

SET @DALA_SLOT := (SELECT COALESCE(MAX(`slot`), -1) + 1 FROM `npc_vendor` WHERE `entry` = 256629);
SET @DALA_NEW := (SELECT IF(EXISTS (SELECT 1 FROM `npc_vendor` WHERE `entry` = 256629 AND `item` = 13517), 0, 1));
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `type`, `BonusListIDs`, `PlayerConditionID`, `IgnoreFiltering`, `VerifiedBuild`)
SELECT 256629, @DALA_SLOT, 13517, 0, 0, 11562, 1, '', 0, 0, 0 FROM DUAL WHERE @DALA_NEW = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'npc_vendor', 256629, 13517, 11562, 1, @EVERLAKE_FILE, 'Wowhead Forever sells: 10 Deadwood Tribal Beads' FROM DUAL WHERE @DALA_NEW = 1;

COMMIT;
