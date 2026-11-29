-- Spawned creatures that cast spells on live but only melee on the realm, second pass.
-- 2026_11_28_117_world_everlake_mob_spells_on_live_2.sql: written by hand, not tried in game (2026-11-28).
--
-- Rechecked after 2026_11_28_102 with its rules: spawned creatures with no AIName, no ScriptName and no SmartAI rows,
-- against Wowhead Forever's abilities tab (core-applied Dazed spells, tame skills, Forever townsfolk ids and ids over
-- 1,000,000 left out; critters and companions left out; creatures with more than four spells left out). 329 cast on live:
-- 149 only spells no realm SmartAI casts, 31 with more than four spells. A spell gets the realm's most used SmartAI row for
-- it (event, timers, chance, flags, target) only when at least two creatures use that row and it needs no phase or link,
-- and a creature only gets rows when every spell it has a realm row for meets that. 25 creatures, 39 rows, most of them
-- creatures whose pages, spawns or tables came after 2026_11_28_102: the Emerald Dream's Nightmare Weaver, Deranged Ogre,
-- Nightterror and Terror Whelps, Wyrmkin Nightstalker, Shredder 9000, Ghamoo-Raja, the Dreamspring owlkin and Slirena,
-- Vengeful Son, Elrick, Ceruleos and Vengeful Spirit; the Argent Dawn's Deze Snowbane and Sir Malory Wheeler, Glordrum
-- Steelbeard, the Coldridge mountaineers, Ragged Scavenger, Servant of the Hand and Orthas, Stuart, the Warsong Raider and
-- Old Rusthowl.
-- Left out: Grimtooth (Wowhead folds several creatures' casts into his page, as 2026_11_28_102 found), spells already among a
-- creature's template auras (Zulian Stalker, Legashi Blackguard, Solstice, Whisperfur and Deelio's Sneak or buff), and the
-- 130 creatures whose spells only one realm creature's row times.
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
SET @EVERLAKE_FILE := '2026_11_28_117_world_everlake_mob_spells_on_live_2.sql';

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
(853, 0, 9, 0, 100, 0, 0, 5, 7000, 11000, 0, 11971, 0, 0, 2, 0, 0, 0),             -- Coldridge Mountaineer
(1509, 0, 0, 0, 100, 0, 3000, 3000, 4000, 4000, 0, 17253, 0, 0, 2, 0, 0, 0),       -- Ragged Scavenger
(2468, 0, 9, 0, 100, 0, 0, 5, 7000, 11000, 0, 11971, 0, 0, 2, 0, 0, 0),            -- Mountaineer Thar
(12197, 0, 0, 0, 100, 0, 5000, 5000, 5000, 5000, 0, 13736, 0, 0, 1, 0, 0, 0),      -- Glordrum Steelbeard
(15006, 0, 0, 0, 100, 0, 5000, 5000, 5000, 5000, 0, 13736, 0, 0, 1, 0, 0, 0),      -- Deze Snowbane
(15006, 1, 0, 0, 95, 0, 1000, 1000, 4000, 4000, 0, 15754, 0, 0, 2, 0, 0, 0),
(15006, 2, 0, 0, 100, 0, 5000, 8000, 9000, 13000, 0, 16856, 0, 0, 2, 0, 0, 0),
(15007, 0, 0, 0, 100, 0, 5000, 5000, 5000, 5000, 0, 13736, 0, 0, 1, 0, 0, 0),      -- Sir Malory Wheeler
(15007, 1, 0, 0, 95, 0, 1000, 1000, 4000, 4000, 0, 15754, 0, 0, 2, 0, 0, 0),
(15007, 2, 0, 0, 100, 0, 5000, 8000, 9000, 13000, 0, 16856, 0, 0, 2, 0, 0, 0),
(15080, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 17321, 0, 0, 1, 0, 0, 0),                 -- Servant of the Hand
(203478, 0, 0, 0, 100, 0, 8000, 10000, 14000, 18000, 0, 6253, 0, 0, 2, 0, 0, 0),   -- Stuart
(212728, 0, 2, 0, 100, 1, 0, 30, 0, 0, 0, 8599, 0, 0, 1, 0, 0, 0),                 -- Warsong Raider
(221172, 0, 0, 0, 100, 0, 0, 0, 2000, 2000, 0, 9613, 64, 0, 2, 0, 0, 0),           -- Nightmare Weaver
(221174, 0, 63, 0, 100, 1, 0, 0, 0, 0, 0, 7165, 0, 0, 1, 0, 0, 0),                 -- Deranged Ogre
(221174, 1, 0, 0, 100, 0, 4000, 7000, 9000, 12000, 0, 10966, 0, 0, 2, 0, 0, 0),
(221176, 0, 0, 0, 100, 0, 0, 0, 2000, 2000, 0, 20821, 64, 0, 2, 0, 0, 0),          -- Nightterror Whelp
(221259, 0, 74, 0, 100, 0, 0, 40, 18000, 30000, 40, 15981, 0, 0, 7, 0, 0, 0),      -- Wyrmkin Nightstalker
(221259, 1, 74, 0, 100, 0, 0, 40, 35000, 45000, 40, 16561, 0, 0, 7, 0, 0, 0),
(221260, 0, 0, 0, 100, 0, 0, 0, 2000, 2000, 0, 20821, 64, 0, 2, 0, 0, 0),          -- Terror Whelp
(221267, 0, 0, 0, 100, 0, 5000, 9000, 9000, 11000, 0, 15584, 1, 0, 2, 0, 0, 0),    -- Shredder 9000
(221334, 0, 9, 0, 100, 0, 0, 5, 45000, 45000, 0, 6016, 0, 0, 2, 0, 0, 0),          -- Ghamoo-Raja
(221370, 0, 0, 0, 100, 0, 8000, 12000, 15000, 20000, 0, 3391, 0, 0, 1, 0, 0, 0),   -- Dreamspring Roguefeather
(221370, 1, 74, 0, 100, 0, 0, 20, 15000, 20000, 0, 11014, 0, 0, 9, 0, 0, 30),
(221371, 0, 0, 0, 100, 0, 10000, 14000, 18000, 25000, 0, 6728, 0, 0, 6, 0, 0, 0),  -- Dreamspring Stormcaller
(221371, 1, 74, 0, 100, 0, 0, 20, 15000, 20000, 0, 11014, 0, 0, 9, 0, 0, 30),
(221371, 2, 0, 0, 100, 0, 8000, 9000, 20000, 22000, 0, 12058, 0, 0, 2, 0, 0, 0),
(221377, 0, 0, 0, 100, 0, 2000, 4000, 14000, 18000, 0, 9080, 0, 0, 2, 0, 0, 0),    -- Vengeful Son
(221377, 1, 0, 0, 100, 0, 1000, 11000, 14000, 36000, 0, 11977, 0, 0, 2, 0, 0, 0),
(221391, 0, 0, 0, 100, 0, 10000, 14000, 18000, 25000, 0, 6728, 0, 0, 6, 0, 0, 0),  -- Slirena
(221391, 1, 74, 0, 100, 0, 0, 20, 15000, 20000, 0, 11014, 0, 0, 9, 0, 0, 30),
(221391, 2, 0, 0, 100, 0, 8000, 9000, 20000, 22000, 0, 12058, 0, 0, 2, 0, 0, 0),
(221575, 0, 0, 0, 100, 0, 5000, 8000, 9000, 13000, 0, 16856, 0, 0, 2, 0, 0, 0),    -- Elrick
(221651, 0, 0, 0, 100, 0, 8000, 8000, 20000, 20000, 0, 13443, 0, 0, 2, 0, 0, 0),   -- Ceruleos
(221651, 1, 0, 0, 100, 0, 1000, 5000, 8000, 9000, 0, 15089, 0, 0, 2, 0, 0, 0),
(221828, 0, 9, 0, 100, 0, 0, 8, 12000, 21000, 0, 7713, 0, 0, 1, 0, 0, 0),          -- Vengeful Spirit
(228619, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 17321, 0, 0, 1, 0, 0, 0),                -- Orthas
(263935, 0, 9, 0, 100, 0, 0, 5, 45000, 45000, 0, 5781, 0, 0, 2, 0, 0, 0),          -- Old Rusthowl
(263935, 1, 0, 0, 100, 0, 8000, 8000, 20000, 20000, 0, 13443, 0, 0, 2, 0, 0, 0);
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
SELECT DISTINCT 'creature_template', m.`entry`, 0, 0, 117, @EVERLAKE_FILE, 'AIName '''' -> SmartAI (its live spells)'
FROM `everlake_msp` m WHERE m.`ok` = 1;
UPDATE `creature_template` c JOIN (SELECT DISTINCT `entry` FROM `everlake_msp` WHERE `ok` = 1) m ON m.`entry` = c.`entry`
SET c.`AIName` = 'SmartAI' WHERE IFNULL(c.`AIName`, '') = '' AND IFNULL(c.`ScriptName`, '') = '';
DROP TEMPORARY TABLE `everlake_msp`;

COMMIT;
