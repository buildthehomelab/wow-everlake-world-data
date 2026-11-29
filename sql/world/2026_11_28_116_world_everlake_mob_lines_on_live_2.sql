-- Creatures that speak a line on live but say nothing on the realm, second pass.
-- 2026_11_28_116_world_everlake_mob_lines_on_live_2.sql: written by hand, not tried in game (2026-11-28).
--
-- Rechecked after 2026_11_28_104 against Wowhead Forever's Quotes: 333 spawned creatures with live quotes have no
-- creature_text. 49 of their lines are said by other creatures on the realm too, whose SmartAI says when. Here, the 25
-- whose line the realm says on aggro, or on an out-of-combat timer, and that have no C++ script and no Talk of their own:
--   on aggro: Zzarc' Vul, Mosh'Ogg Witch Doctor, Splinter Fist Enslaver, Hamhock, Mug'thol, Ohk'zi and the Dreadmaul
--   Ogre Mage and Warlock ("I'll crush you!" / "Me smash! You die!"), the Shadowhide gnolls, Yowler, Lieutenant Fangore
--   and Rot Hide Plague Weaver ("Grrrr... fresh meat!"), Defias Renegade Mage, Fedfennel, Morgan the Collector, Frostmane
--   Novice, the Dragonmaw Shadowwarder and Bonewarder, the Grom'gol Grunt, Stonesplinter Bonesnapper, Dro'zem the
--   Blasphemous, and Dockmaster Baren ("Guards! Help me!");
--   out of combat: the Venture Co. Surveyor and Tinkerer ("Work you dogs! Put your back into it!", every 30-45 seconds).
-- Left out: lines the realm says only from scripts or events (the Scourge invasion criers, Greatfather Winter's Helper,
-- Lady Dena Kennedy's emote reply, Ahab Wheathoof, Novice Warrior), creatures with a C++ script (Ras Frostwhisper,
-- Gordok Brute, Highlord Mograine, the Alterac warmasters), and the other lines with no realm counterpart.
-- As 2026_11_28_104: each line copies the realm's other creature_text row for it (text, type, broadcast text, sound,
-- emote) with Language 0; a creature's lines share group 0. The Talk copies the trigger the realm's speakers of that
-- line use most (event, chance, flags, timers, target).
-- Rows only go in while the creature has no creature_text rows, no ScriptName, an AIName of '' or SmartAI and no Talk in
-- its SmartAI; the new row takes the creature's next free SmartAI id. Every added row is recorded in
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
SET @EVERLAKE_FILE := '2026_11_28_116_world_everlake_mob_lines_on_live_2.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_say`;
CREATE TEMPORARY TABLE `everlake_say` (`entry` INT UNSIGNED NOT NULL, `grp` TINYINT UNSIGNED NOT NULL, `idx` TINYINT UNSIGNED NOT NULL,
  `txt` TEXT NOT NULL, `type` TINYINT UNSIGNED NOT NULL, `lang` TINYINT UNSIGNED NOT NULL, `prob` FLOAT NOT NULL, `emote` INT UNSIGNED NOT NULL,
  `dur` INT UNSIGNED NOT NULL, `sound` INT UNSIGNED NOT NULL, `bt` INT NOT NULL, `range` TINYINT UNSIGNED NOT NULL, PRIMARY KEY (`entry`, `grp`, `idx`));
INSERT INTO `everlake_say` VALUES
(300, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(381, 0, 0, 'Guards! Help me!', 12, 0, 100, 0, 0, 0, 4566, 0),
(431, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(450, 0, 0, 'Feel the power of the Brotherhood!', 12, 0, 0, 0, 0, 0, 1867, 0),
(472, 0, 0, 'More bones to gnaw on...', 12, 0, 0, 0, 0, 0, 1871, 0),
(473, 0, 0, 'Ah, a chance to use this freshly sharpened blade.', 12, 0, 0, 0, 0, 0, 1865, 0),
(518, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(579, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(676, 0, 0, 'Work you dogs! Put your back into it!', 12, 0, 0, 0, 0, 0, 306, 0),
(677, 0, 0, 'Work you dogs! Put your back into it!', 12, 0, 0, 0, 0, 0, 306, 0),
(703, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(946, 0, 0, 'Killing you be easy.', 12, 0, 0, 0, 0, 0, 1909, 0),
(1038, 0, 0, 'For the Dragonmaw!', 12, 0, 0, 0, 0, 0, 1937, 0),
(1057, 0, 0, 'For the Dragonmaw!', 12, 0, 0, 0, 0, 0, 1937, 0),
(1064, 0, 0, 'For the Warchief!', 12, 0, 0, 0, 0, 0, 8891, 0),
(1144, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(1164, 0, 0, 'Crush!', 12, 0, 100, 0, 0, 0, 1913, 0),
(1487, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(1717, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(1940, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(2257, 0, 0, 'Me smash! You die!', 12, 0, 0, 0, 0, 0, 1926, 0),
(5975, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(5978, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(214456, 0, 0, 'You are no match for the Blackrock Orcs!', 12, 0, 0, 0, 0, 0, 1875, 0),
(222233, 0, 0, 'Me smash! You die!', 12, 0, 0, 0, 0, 0, 1926, 0);

-- the Talk: creature, event, chance, event flags, event params 1-4, target type
DROP TEMPORARY TABLE IF EXISTS `everlake_sayai`;
CREATE TEMPORARY TABLE `everlake_sayai` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `ev` TINYINT UNSIGNED NOT NULL, `chance` TINYINT UNSIGNED NOT NULL,
  `eflags` SMALLINT UNSIGNED NOT NULL, `p1` INT UNSIGNED NOT NULL, `p2` INT UNSIGNED NOT NULL, `p3` INT UNSIGNED NOT NULL, `p4` INT UNSIGNED NOT NULL,
  `tt` TINYINT UNSIGNED NOT NULL, `rid` SMALLINT UNSIGNED NOT NULL DEFAULT 0, `ok` TINYINT NOT NULL DEFAULT 0);
INSERT INTO `everlake_sayai` (`entry`, `ev`, `chance`, `eflags`, `p1`, `p2`, `p3`, `p4`, `tt`) VALUES
(300, 4, 10, 1, 0, 0, 0, 0, 2),
(381, 4, 100, 1, 0, 0, 0, 0, 1),
(431, 4, 15, 1, 0, 0, 0, 0, 2),
(450, 4, 15, 1, 0, 0, 0, 0, 2),
(472, 4, 15, 1, 0, 0, 0, 0, 2),
(473, 4, 5, 1, 0, 0, 0, 0, 2),
(518, 4, 15, 1, 0, 0, 0, 0, 2),
(579, 4, 15, 1, 0, 0, 0, 0, 2),
(676, 1, 100, 0, 10000, 30000, 30000, 45000, 1),
(677, 1, 100, 0, 10000, 30000, 30000, 45000, 1),
(703, 4, 15, 1, 0, 0, 0, 0, 2),
(946, 4, 10, 1, 0, 0, 0, 0, 2),
(1038, 4, 15, 1, 0, 0, 0, 0, 2),
(1057, 4, 15, 1, 0, 0, 0, 0, 2),
(1064, 4, 10, 1, 0, 0, 0, 0, 2),
(1144, 4, 10, 1, 0, 0, 0, 0, 2),
(1164, 4, 10, 1, 0, 0, 0, 0, 2),
(1487, 4, 10, 1, 0, 0, 0, 0, 2),
(1717, 4, 10, 1, 0, 0, 0, 0, 2),
(1940, 4, 15, 1, 0, 0, 0, 0, 2),
(2257, 4, 10, 1, 0, 0, 0, 0, 2),
(5975, 4, 10, 1, 0, 0, 0, 0, 2),
(5978, 4, 10, 1, 0, 0, 0, 0, 2),
(214456, 4, 10, 1, 0, 0, 0, 0, 2),
(222233, 4, 10, 1, 0, 0, 0, 0, 2);

UPDATE `everlake_sayai` a JOIN `creature_template` c ON c.`entry` = a.`entry`
SET a.`ok` = 1,
    a.`rid` = IFNULL((SELECT MAX(s.`id`) + 1 FROM `smart_scripts` s WHERE s.`entryorguid` = a.`entry` AND s.`source_type` = 0), 0)
WHERE IFNULL(c.`ScriptName`, '') = '' AND IFNULL(c.`AIName`, '') IN ('', 'SmartAI')
  AND NOT EXISTS (SELECT 1 FROM `creature_text` t WHERE t.`CreatureID` = a.`entry`)
  AND NOT EXISTS (SELECT 1 FROM `smart_scripts` s WHERE s.`entryorguid` = a.`entry` AND s.`source_type` = 0 AND s.`action_type` = 1);

INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`,
    `SoundPlayType`, `BroadcastTextId`, `TextRange`, `comment`)
SELECT x.`entry`, x.`grp`, x.`idx`, x.`txt`, x.`type`, x.`lang`, x.`prob`, x.`emote`, x.`dur`, x.`sound`, 0, x.`bt`, x.`range`,
       'Everlake: line said on live (Wowhead Forever quotes)'
FROM `everlake_say` x JOIN `everlake_sayai` a ON a.`entry` = x.`entry` WHERE a.`ok` = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_text', x.`entry`, x.`grp`, x.`idx`, 0, @EVERLAKE_FILE, CONCAT('line said on live, broadcast text ', x.`bt`)
FROM `everlake_say` x JOIN `everlake_sayai` a ON a.`entry` = x.`entry` WHERE a.`ok` = 1;

INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`,
    `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `event_param_string`, `action_type`,
    `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `action_param7`,
    `action_param_string`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_param_string`,
    `target_x`, `target_y`, `target_z`, `target_o`, `comment`)
SELECT a.`entry`, 0, a.`rid`, 0, '', a.`ev`, 0, a.`chance`, a.`eflags`, a.`p1`, a.`p2`, a.`p3`, a.`p4`, 0, '', 1, 0, 0, 0, 0, 0, 0, 0, '', a.`tt`, 0, 0, 0, 0, '',
       0, 0, 0, 0, IF(a.`ev` = 4, 'Everlake: on aggro - say line (Wowhead Forever quotes)', 'Everlake: out of combat - say line (Wowhead Forever quotes)')
FROM `everlake_sayai` a WHERE a.`ok` = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'smart_scripts', a.`entry`, 0, a.`rid`, 0, @EVERLAKE_FILE, CONCAT('event ', a.`ev`, ': say group 0') FROM `everlake_sayai` a WHERE a.`ok` = 1;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template', c.`entry`, 0, 0, 116, @EVERLAKE_FILE, 'AIName '''' -> SmartAI (line said on live)'
FROM `everlake_sayai` a JOIN `creature_template` c ON c.`entry` = a.`entry` WHERE a.`ok` = 1 AND IFNULL(c.`AIName`, '') = '';
UPDATE `creature_template` c JOIN `everlake_sayai` a ON a.`entry` = c.`entry` SET c.`AIName` = 'SmartAI'
WHERE a.`ok` = 1 AND IFNULL(c.`AIName`, '') = '';

DROP TEMPORARY TABLE `everlake_sayai`;
DROP TEMPORARY TABLE `everlake_say`;

COMMIT;
