-- Forever creatures whose mana multiplier is the import default (1.0) where live has another.
-- 2026_11_28_120_world_everlake_creature_mana_on_live.sql: written by hand, not tried in game (2026-11-28).
--
-- Vanilla creatures (creature_classic_stats) take their mana from the class-and-level base times their own multiplier;
-- checked against Wowhead Forever's "Mana" line, 1,216 of 1,224 are within 10%. The creatures Forever added take it from
-- the client's expected stats times creature_template_difficulty.ManaModifier. Checked against Icy Veins' live power
-- multiplier (2,010 compared): 1,919 equal the realm's. 91 differ, 89 of them with the realm at exactly 1.0, the default
-- their import gave; 78 get live's multiplier here, among them the Emerald Dream rares (Ylanthrius, Larsera, Florius,
-- Tyrannikus and Amokarok at 10, Vvarc' Zul and The Giant at 15), the Wyrmkin Nightstalker and Starhunter, the Silverwing
-- Dryad and Warsong Shaman, the Legashi casters, and Forever's other caster mobs and rares.
-- Left out: the Odd Totems (100) and Barkskin Matriarch (701), whose live values look like a data slip, and the
-- creatures whose realm value is not 1.0, set on purpose (the Archmages of Dalaran).
-- Rows change only while ManaModifier is still 1. Every change is recorded in everlake_import_rows. Never edit this file
-- once it is deployed: a later fix is a new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_28_120_world_everlake_creature_mana_on_live.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_mm`;
CREATE TEMPORARY TABLE `everlake_mm` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `mm` FLOAT NOT NULL);
INSERT INTO `everlake_mm` (`entry`, `mm`) VALUES
(212703, 2),
(212729, 2),
(221172, 3),
(221204, 10),
(221206, 15),
(221207, 10),
(221259, 3),
(221265, 10),
(221325, 5),
(221331, 10),
(221393, 10),
(222789, 15),
(235892, 3),
(247015, 3),
(247195, 2),
(247209, 3),
(247235, 3),
(247248, 3),
(247972, 2),
(248278, 1.5),
(249230, 2),
(249235, 6),
(249236, 5),
(250621, 2),
(250942, 2),
(251488, 5),
(253201, 2),
(255262, 2.5),
(255271, 2.5),
(255276, 2.5),
(255309, 2.5),
(255364, 2.5),
(255373, 3),
(255377, 2.5),
(255702, 5),
(255849, 1.15),
(255850, 1.1),
(255993, 3),
(255995, 2.5),
(255997, 4),
(256222, 1.5),
(256236, 3),
(257016, 10),
(257087, 3),
(257753, 5),
(258668, 2.5),
(260148, 1.3),
(260626, 2),
(261812, 2),
(261813, 2),
(261968, 3),
(262127, 2),
(262684, 1.5),
(263071, 1.15),
(264306, 2),
(267113, 5),
(267182, 1.2),
(267307, 1.33),
(267439, 5),
(268044, 7),
(268605, 3),
(268864, 3),
(269695, 2),
(269756, 5),
(270451, 5),
(270571, 2.5),
(270892, 2),
(271338, 2),
(271373, 2),
(271458, 2),
(271460, 2),
(271462, 2),
(271742, 2),
(271780, 2.5),
(271784, 2.5),
(272307, 3),
(275174, 2),
(276246, 2);
DELETE x FROM `everlake_mm` x
WHERE NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = x.`entry` AND d.`DifficultyID` = 0 AND d.`ManaModifier` = 1)
   OR EXISTS (SELECT 1 FROM `creature_classic_stats` s WHERE s.`entry` = x.`entry`);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_difficulty', x.`entry`, 120, 0, 0, @EVERLAKE_FILE, CONCAT('ManaModifier 1 -> ', x.`mm`, ' (Icy Veins live power multiplier)')
FROM `everlake_mm` x;
UPDATE `creature_template_difficulty` d JOIN `everlake_mm` x ON x.`entry` = d.`Entry`
SET d.`ManaModifier` = x.`mm` WHERE d.`DifficultyID` = 0;
DROP TEMPORARY TABLE `everlake_mm`;

COMMIT;
