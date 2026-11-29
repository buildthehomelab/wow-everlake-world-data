-- Creatures that resist a school in Classic but have no resistances on the realm.
-- 2026_11_29_104_world_everlake_missing_resistances.sql: written by hand, not tried in game (2026-11-29).
--
-- Checked: every spawned creature (9,723) against VMaNGOS's creature resistances (its pack's resistances and
-- resists_nothing lists; no Forever source records resistances). VMaNGOS has 866 of them with resistances and 6,787 with
-- none.
--   a) 31 creatures resist on VMaNGOS but have no creature_template_resistance rows at all. They get VMaNGOS's values:
--      the Scourge cultists (Dark Adept, Death Cultist, Vile Tutor, Shadowmage, Dark
--      Summoner, Necromancer: shadow 81-91), the Cenarion Caretaker, Botanist, Druid and Mirkfallon Keeper (nature),
--      the demons (Lesser and Searing Infernal, Nether Maiden, Felhound, Jaedenar Legionnaire, Mannoroc Lasher), the
--      Shadowhide gnolls and Moonrage worgen (shadow), Vilebranch Soul Eater, the Death's Head Acolyte and Adept and
--      Servant of Ilgalar (arcane), the Mechano-Flamewalker and Frostwalker, and Deatheye.
--   b) Left alone: 6 creatures whose values differ from VMaNGOS (Argus and Wastewander Shadow Mages, the Dark Iron
--      Shadowcaster, Dragonmaw Swamprunner, Daughter of Cenarius, Devilsaur) and 163 whose realm resistances VMaNGOS does
--      not give (Kobold Miners, Dark Iron dwarves and others). Those rows come from the realm's base data, another Classic
--      source; with no live source to settle it, they stay as they are.
-- School: 1 holy, 2 fire, 3 nature, 4 frost, 5 shadow, 6 arcane. Rows go in only while the creature has no resistance
-- rows. Every added row is recorded in everlake_import_rows. Never edit this file once it is deployed: a later fix is a
-- new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_29_104_world_everlake_missing_resistances.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_res`;
CREATE TEMPORARY TABLE `everlake_res` (`entry` INT UNSIGNED NOT NULL, `school` TINYINT UNSIGNED NOT NULL, `res` SMALLINT NOT NULL,
  PRIMARY KEY (`entry`, `school`));
INSERT INTO `everlake_res` (`entry`, `school`, `res`) VALUES
(434, 5, 50),
(568, 5, 50),
(819, 6, 75),
(1892, 5, 5),
(1893, 5, 5),
(1896, 5, 5),
(2647, 5, 250),
(3529, 5, 5),
(3531, 5, 5),
(3533, 5, 5),
(4050, 3, 52),
(4051, 3, 48),
(4052, 3, 54),
(4056, 3, 80),
(4515, 6, 45),
(4516, 6, 45),
(4676, 2, 90),
(4679, 5, 90),
(6010, 2, 75),
(6010, 3, 75),
(6010, 4, 75),
(6010, 5, 75),
(6073, 2, 45),
(6073, 5, 45),
(6226, 2, 15),
(6227, 4, 75),
(8302, 2, 100),
(8546, 5, 88),
(8547, 5, 81),
(8548, 5, 85),
(8550, 5, 90),
(8551, 5, 84),
(8553, 5, 91),
(9862, 2, 50),
(9862, 5, 50),
(11697, 5, 45);
-- only creatures that exist and still have no resistance rows
DELETE r FROM `everlake_res` r
WHERE NOT EXISTS (SELECT 1 FROM `creature_template` t WHERE t.`entry` = r.`entry`)
   OR EXISTS (SELECT 1 FROM `creature_template_resistance` x WHERE x.`CreatureID` = r.`entry`);

INSERT INTO `creature_template_resistance` (`CreatureID`, `School`, `Resistance`, `VerifiedBuild`)
SELECT r.`entry`, r.`school`, r.`res`, 0 FROM `everlake_res` r;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template_resistance', r.`entry`, r.`school`, 0, 0, @EVERLAKE_FILE, CONCAT('resistance ', r.`res`, ' (VMaNGOS)')
FROM `everlake_res` r;
DROP TEMPORARY TABLE `everlake_res`;

COMMIT;
