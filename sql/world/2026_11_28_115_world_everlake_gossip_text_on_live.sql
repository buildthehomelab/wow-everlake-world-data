-- Gossip NPCs that open an empty window on the realm but greet the player on live.
-- 2026_11_28_115_world_everlake_gossip_text_on_live.sql: written by hand, not tried in game (2026-11-28).
--
-- A creature with the gossip flag shows only its gossip menu; with none it opens an empty window (2026_11_28_99 fixed
-- the service NPCs among them). Checked: every spawned creature with the gossip flag (1,853): 155 have no menu, 91 of them
-- with a greeting on Icy Veins' recorded live gossip, 87 with no C++ script or SmartAI gossip event to answer instead.
-- The text needs a BroadcastText id the server knows (its BroadcastText store: the hotfix table). 9 NPCs' greeting
-- matches exactly one such id (found through EG Link's broadcast text files and the hotfix table), or a realm npc_text:
--   Dalaran's Arcanist Ginsberg, Rimblat Earthshatter (the realm's npc_text 8357 has his line), Bainham, the spellweavers
--   Spellweaver Thaldris, Fyrenz Vishonar and Mon'ye, the Swift White and Yellow Mechanostriders and Swift Gray Wolf
--   (Forever's mount showcases).
-- Left for later: 10 whose live line has a client BroadcastText id that the hotfix table lacks (King Magni Bronzebeard,
-- Archmage Celindra, Arcanist Laurain, Walton, Mazu'kon, Hadric Harlson, the Night Elf Courier, Bob McNaught, the barbers
-- Jelinek Sharpshear and Donovan Steelbeard), 59 whose lines have no id in the tracker (High Tinker Mekkatorque, Tyrande
-- Whisperwind and most riding mounts), 7 with tied lines, and lines that are conditional refusals.
-- Each gets a menu of its own (2998102-2998117) with one text: the realm's npc_text where one has the line, else a new
-- npc_text (same id as its menu). Only while the creature has no menu and the ids are free. Every added row is recorded in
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
SET @EVERLAKE_FILE := '2026_11_28_115_world_everlake_gossip_text_on_live.sql';

START TRANSACTION;

-- creature, its new menu, the menu's text, and the BroadcastText of a new text (0 = the realm's text is used)
DROP TEMPORARY TABLE IF EXISTS `everlake_gt`;
CREATE TEMPORARY TABLE `everlake_gt` (`creature` INT UNSIGNED NOT NULL PRIMARY KEY, `menu` INT UNSIGNED NOT NULL,
  `text` INT UNSIGNED NOT NULL, `bt` INT UNSIGNED NOT NULL);
INSERT INTO `everlake_gt` (`creature`, `menu`, `text`, `bt`) VALUES
(246752, 2998102, 2998102, 299703), -- Arcanist Ginsberg
(262492, 2998106, 8357, 0),         -- Rimblat Earthshatter
(267309, 2998109, 2998109, 108625), -- Bainham
(270513, 2998111, 2998111, 321055), -- Spellweaver Thaldris
(270581, 2998112, 2998112, 321055), -- Fyrenz Vishonar
(270582, 2998113, 2998113, 321055), -- Mon'ye
(276734, 2998115, 2998115, 327781), -- Swift White Mechanostrider
(276735, 2998116, 2998116, 327783), -- Swift Yellow Mechanostrider
(276805, 2998117, 2998117, 327805); -- Swift Gray Wolf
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
