-- Gossip NPCs that open an empty window on the realm but greet the player on live: second pass.
-- 2026_11_29_101_world_everlake_gossip_text_on_live_2.sql: written by hand, not tried in game (2026-11-29).
--
-- Rechecked after 2026_11_28_115 with its rule: every spawned creature with the gossip flag and no menu (146), against
-- Icy Veins' recorded live gossip. 84 have a greeting there, and 82 of those have no C++ script or SmartAI gossip event
-- to answer instead. A greeting needs a BroadcastText id the server knows (the hotfix table) that matches it exactly.
-- 5 NPCs' own greeting now matches exactly one such id:
--   Emissary Jacques 247264, and four of Forever's mount showcases: Swift Mistsaber 276731, Swift Olive Raptor 276800,
--   Swift Timber Wolf 276832 and Swift Brown Wolf 276833 (as 2026_11_28_115's Swift Gray Wolf and Mechanostriders).
-- Left out: lines shared by many NPCs (the Kirin Tor Guard's "What are you looking for?", the Contemplative Bandit's
-- "What do you want?"), lines that are answers or refusals rather than greetings (Thedda, the White Riding Kodo, the
-- Swift Frostsaber's and Swift Orange Raptor's riding trainer lines, which Icy Veins records from other NPCs), Alba
-- Fairmoon's inn line (one of 7 she has, not her greeting), the Iron Kingsguard (a whole directions tree), and the rest,
-- whose greetings still have no id in the hotfix table.
-- Each gets a menu of its own (2998118-2998122) with one new npc_text (same id as its menu). Only while the creature has no
-- menu and the ids are free. Every added row is recorded in everlake_import_rows. Never edit this file once it is
-- deployed: a later fix is a new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_29_101_world_everlake_gossip_text_on_live_2.sql';

START TRANSACTION;

-- creature, its new menu, the menu's text, and the BroadcastText of a new text (0 = the realm's text is used)
DROP TEMPORARY TABLE IF EXISTS `everlake_gt`;
CREATE TEMPORARY TABLE `everlake_gt` (`creature` INT UNSIGNED NOT NULL PRIMARY KEY, `menu` INT UNSIGNED NOT NULL,
  `text` INT UNSIGNED NOT NULL, `bt` INT UNSIGNED NOT NULL);
INSERT INTO `everlake_gt` (`creature`, `menu`, `text`, `bt`) VALUES
(247264, 2998118, 2998118, 299683), -- Emissary Jacques
(276731, 2998119, 2998119, 327777), -- Swift Mistsaber
(276800, 2998120, 2998120, 327796), -- Swift Olive Raptor
(276832, 2998121, 2998121, 327806), -- Swift Timber Wolf
(276833, 2998122, 2998122, 327804); -- Swift Brown Wolf
DELETE g FROM `everlake_gt` g
WHERE EXISTS (SELECT 1 FROM `creature_template_gossip` c WHERE c.`CreatureID` = g.`creature`)
   OR EXISTS (SELECT 1 FROM `gossip_menu` m WHERE m.`MenuID` = g.`menu`)
   OR NOT EXISTS (SELECT 1 FROM `creature_template` t WHERE t.`entry` = g.`creature`)
   OR (g.`bt` = 0 AND NOT EXISTS (SELECT 1 FROM `npc_text` n WHERE n.`ID` = g.`text`))
   OR (g.`bt` <> 0 AND EXISTS (SELECT 1 FROM `npc_text` n WHERE n.`ID` = g.`text`));

INSERT INTO `npc_text` (`ID`, `Probability0`, `Probability1`, `Probability2`, `Probability3`, `Probability4`, `Probability5`, `Probability6`, `Probability7`,
  `BroadcastTextID0`, `BroadcastTextID1`, `BroadcastTextID2`, `BroadcastTextID3`, `BroadcastTextID4`, `BroadcastTextID5`, `BroadcastTextID6`, `BroadcastTextID7`, `VerifiedBuild`)
SELECT g.`text`, 1, 0, 0, 0, 0, 0, 0, 0, g.`bt`, 0, 0, 0, 0, 0, 0, 0, 0 FROM `everlake_gt` g WHERE g.`bt` <> 0;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`, `VerifiedBuild`) SELECT g.`menu`, g.`text`, 0 FROM `everlake_gt` g;
INSERT INTO `creature_template_gossip` (`CreatureID`, `MenuID`, `VerifiedBuild`) SELECT g.`creature`, g.`menu`, 0 FROM `everlake_gt` g;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'npc_text', g.`text`, 0, 0, 0, @EVERLAKE_FILE, CONCAT('BroadcastText ', g.`bt`, ' (Icy Veins live gossip, EG Link broadcast text)') FROM `everlake_gt` g WHERE g.`bt` <> 0;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'gossip_menu', g.`menu`, g.`text`, 0, 0, @EVERLAKE_FILE, 'menu for a gossip NPC that had none' FROM `everlake_gt` g;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_gossip', g.`creature`, g.`menu`, 0, 0, @EVERLAKE_FILE, 'Icy Veins live gossip greeting' FROM `everlake_gt` g;
DROP TEMPORARY TABLE `everlake_gt`;

COMMIT;
