-- Spawned creatures that cast spells on live but only melee on the realm, third pass.
-- 2026_11_29_103_world_everlake_mob_spells_on_live_3.sql: written by hand, not tried in game (2026-11-29).
--
-- Rechecked after 2026_11_28_102 and 2026_11_28_117 with their rules: spawned creatures with no AIName, no ScriptName
-- and no SmartAI rows (4,013), against Wowhead Forever's abilities tab (core-applied Dazed spells, tame skills, Forever
-- townsfolk ids and ids over 1,000,000 left out; critters and companions left out; creatures with more than four spells
-- left out). 262 cast on live: 142 only spells no realm SmartAI casts, 10 with more than four spells, 108 with a spell
-- whose timing only one realm creature's row gives. A spell gets the realm's most used SmartAI row for it (event, timers,
-- chance, flags, target) only when at least two creatures use that row and it needs no phase or link.
-- 2 creatures, 4 rows:
--   Booty Bay Elite 15088: Hamstring 9080, Mortal Strike 16856 and Shoot 23337 (2026_11_28_102 left it out because its
--   page then listed more than four spells; since it was re-crawled it lists these three).
--   Bear 263681 (spawned by 2026_11_28_110): Maul 15793 in melee range.
-- Rows only go in for a creature that still has no AIName, no ScriptName and no SmartAI rows of its own; a spell already
-- among its template auras is left out. The creature's AIName becomes SmartAI. Every added row and every changed
-- creature is recorded in everlake_import_rows. Never edit this file once it is deployed: a later fix is a new file.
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
SET @EVERLAKE_FILE := '2026_11_29_103_world_everlake_mob_spells_on_live_3.sql';

START TRANSACTION;

-- entry, row id, event type, phase mask, chance, event flags, event params 1-5, spell, cast flags, triggered flags,
-- target type, target params 1-3 (copied from the realm's most used SmartAI row for that spell)
DROP TEMPORARY TABLE IF EXISTS `everlake_msp`;
CREATE TEMPORARY TABLE `everlake_msp` (`entry` INT UNSIGNED NOT NULL, `rid` SMALLINT UNSIGNED NOT NULL, `ev` TINYINT UNSIGNED NOT NULL,
  `phase` SMALLINT UNSIGNED NOT NULL, `chance` TINYINT UNSIGNED NOT NULL, `eflags` SMALLINT UNSIGNED NOT NULL, `e1` INT UNSIGNED NOT NULL,
  `e2` INT UNSIGNED NOT NULL, `e3` INT UNSIGNED NOT NULL, `e4` INT UNSIGNED NOT NULL, `e5` INT UNSIGNED NOT NULL, `spell` INT UNSIGNED NOT NULL,
  `a2` INT UNSIGNED NOT NULL, `a3` INT UNSIGNED NOT NULL, `tt` TINYINT UNSIGNED NOT NULL, `t1` INT UNSIGNED NOT NULL, `t2` INT UNSIGNED NOT NULL,
  `t3` INT UNSIGNED NOT NULL, `ok` TINYINT NOT NULL DEFAULT 0, PRIMARY KEY (`entry`, `rid`));
INSERT INTO `everlake_msp` (`entry`, `rid`, `ev`, `phase`, `chance`, `eflags`, `e1`, `e2`, `e3`, `e4`, `e5`, `spell`, `a2`, `a3`, `tt`, `t1`, `t2`, `t3`) VALUES
(15088, 0, 0, 0, 100, 0, 2000, 4000, 14000, 18000, 0, 9080, 0, 0, 2, 0, 0, 0),   -- Booty Bay Elite: Hamstring
(15088, 1, 0, 0, 100, 0, 5000, 8000, 9000, 13000, 0, 16856, 0, 0, 2, 0, 0, 0),   -- Booty Bay Elite: Mortal Strike
(15088, 2, 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 23337, 64, 0, 2, 0, 0, 0),         -- Booty Bay Elite: Shoot
(263681, 0, 9, 0, 100, 0, 0, 5, 5000, 8000, 0, 15793, 0, 0, 2, 0, 0, 0);         -- Bear: Maul

UPDATE `everlake_msp` m JOIN `creature_template` c ON c.`entry` = m.`entry` SET m.`ok` = 1
WHERE IFNULL(c.`AIName`, '') = '' AND IFNULL(c.`ScriptName`, '') = ''
  AND NOT EXISTS (SELECT 1 FROM `smart_scripts` s WHERE s.`entryorguid` = m.`entry` AND s.`source_type` = 0)
  AND NOT EXISTS (SELECT 1 FROM `creature_template_addon` a WHERE a.`entry` = m.`entry`
                    AND FIND_IN_SET(m.`spell`, REPLACE(TRIM(IFNULL(a.`auras`, '')), ' ', ',')) > 0);

INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`,
    `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `event_param_string`, `action_type`,
    `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `action_param7`,
    `action_param_string`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_param_string`,
    `target_x`, `target_y`, `target_z`, `target_o`, `comment`)
SELECT m.`entry`, 0, m.`rid`, 0, '', m.`ev`, m.`phase`, m.`chance`, m.`eflags`, m.`e1`, m.`e2`, m.`e3`, m.`e4`, m.`e5`, '', 11,
       m.`spell`, m.`a2`, m.`a3`, 0, 0, 0, 0, '', m.`tt`, m.`t1`, m.`t2`, m.`t3`, 0, '', 0, 0, 0, 0,
       CONCAT('Everlake: cast ', m.`spell`, ' (Wowhead Forever abilities; timing as the realm''s other casters)')
FROM `everlake_msp` m WHERE m.`ok` = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'smart_scripts', m.`entry`, 0, m.`rid`, 0, @EVERLAKE_FILE, CONCAT('cast ', m.`spell`, ' (Wowhead Forever abilities)')
FROM `everlake_msp` m WHERE m.`ok` = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT DISTINCT 'creature_template', m.`entry`, 0, 0, 103, @EVERLAKE_FILE, 'AIName '''' -> SmartAI (its live spells)'
FROM `everlake_msp` m WHERE m.`ok` = 1;
UPDATE `creature_template` c JOIN (SELECT DISTINCT `entry` FROM `everlake_msp` WHERE `ok` = 1) m ON m.`entry` = c.`entry`
SET c.`AIName` = 'SmartAI' WHERE IFNULL(c.`AIName`, '') = '' AND IFNULL(c.`ScriptName`, '') = '';
DROP TEMPORARY TABLE `everlake_msp`;

COMMIT;
