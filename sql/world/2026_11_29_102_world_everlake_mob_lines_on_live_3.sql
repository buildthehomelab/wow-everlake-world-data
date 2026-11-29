-- Creatures that speak a line on live but say nothing on the realm, third pass.
-- 2026_11_29_102_world_everlake_mob_lines_on_live_3.sql: written by hand, not tried in game (2026-11-29).
--
-- Rechecked after 2026_11_28_104 and 2026_11_28_116 against Wowhead Forever's Quotes, many of whose pages the tracker
-- re-crawled after those files: 356 spawned creatures with live quotes have no creature_text. 171 of their lines are said
-- by other creatures on the realm too, whose SmartAI says when. Here, the 28 whose lines the realm says on aggro, with
-- no C++ script and no Talk of their own:
--   Defias Cutpurse, Redridge Thrasher, Rot Hide Mystic and the Palemane Tanner, Skinner and Poacher ("Grrrr... fresh
--   meat!"), Rockjaw Bonesnapper, First Mate Snellig, Tunnel Rat Forager, seven Scarlet Crusade mobs (Mage, Hunter,
--   Knight, Invoker, Cavalier, Judge, Interrogator: "The Scarlet Crusade shall smite the wicked..."), the ogres Muckrake,
--   Boulderfist Lord, Kovork, Dustbelcher Wyrmhunter, Or'Kalar and Boss Tho'grun ("I'll crush you!"), and Zul'Gurub's
--   Hakkari Blood Priest, Hakkari Priest, Mad Servant and Gurubashi Axe Thrower, Headhunter and Blood Drinker.
-- Left out, as before: lines the realm says only from scripts or events (the Scourge invasion criers, the Deathguards'
-- "I will double up my efforts.", the Stormwind children, Greatfather Winter's Helper, Lady Dena Kennedy, Ahab
-- Wheathoof, Pexmit, Novice Warrior, the Scarlet Cavalier's Fordring lines), Bruegal Ironknuckle (one of his 8 lines has
-- a counterpart, said by one scripted creature), creatures with a C++ script (Marshal Windsor, Ras Frostwhisper, Gordok
-- Brute, Highlord Mograine, Saurfang, the Gurubashi Bat Rider, the Alterac warmasters), and the lines with no realm
-- counterpart.
-- As 2026_11_28_104: each line copies the realm's other creature_text row for it (text, type, broadcast text, sound,
-- emote) with Language 0; a creature's lines share group 0. The Talk copies the trigger the realm's speakers of that
-- creature's lines use most (event, chance, flags, timers, target).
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
SET @EVERLAKE_FILE := '2026_11_29_102_world_everlake_mob_lines_on_live_3.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_say`;
CREATE TEMPORARY TABLE `everlake_say` (`entry` INT UNSIGNED NOT NULL, `grp` TINYINT UNSIGNED NOT NULL, `idx` TINYINT UNSIGNED NOT NULL,
  `txt` TEXT NOT NULL, `type` TINYINT UNSIGNED NOT NULL, `lang` TINYINT UNSIGNED NOT NULL, `prob` FLOAT NOT NULL, `emote` INT UNSIGNED NOT NULL,
  `dur` INT UNSIGNED NOT NULL, `sound` INT UNSIGNED NOT NULL, `bt` INT NOT NULL, `range` TINYINT UNSIGNED NOT NULL, PRIMARY KEY (`entry`, `grp`, `idx`));
INSERT INTO `everlake_say` VALUES
(94, 0, 0, 'Ah, a chance to use this freshly sharpened blade.', 12, 0, 0, 0, 0, 0, 1865, 0),
(94, 0, 1, 'The Brotherhood will not tolerate your actions.', 12, 0, 0, 0, 0, 0, 1866, 0),
(712, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(712, 0, 1, 'More bones to gnaw on...', 12, 0, 0, 0, 0, 0, 1871, 0),
(1117, 0, 0, 'Crush!', 12, 0, 0, 0, 0, 0, 1913, 0),
(1117, 0, 1, 'Destroy!', 12, 0, 0, 0, 0, 0, 1915, 0),
(1117, 0, 2, 'Kill!', 12, 0, 0, 0, 0, 0, 1914, 0),
(1159, 0, 0, 'Brains...', 12, 0, 0, 0, 0, 0, 1940, 0),
(1176, 0, 0, 'Yip! Me kill!', 12, 0, 0, 0, 0, 0, 1920, 0),
(1773, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(1773, 0, 1, 'More bones to gnaw on...', 12, 0, 0, 0, 0, 0, 1871, 0),
(1826, 0, 0, 'The Scarlet Crusade shall smite the wicked and drive evil from these lands!', 12, 0, 0, 0, 0, 0, 2628, 0),
(1831, 0, 0, 'The Scarlet Crusade shall smite the wicked and drive evil from these lands!', 12, 0, 0, 0, 0, 0, 2628, 0),
(1833, 0, 0, 'The Scarlet Crusade shall smite the wicked and drive evil from these lands!', 12, 0, 0, 0, 0, 0, 2628, 0),
(1835, 0, 0, 'The Scarlet Crusade shall smite the wicked and drive evil from these lands!', 12, 0, 0, 0, 0, 0, 2628, 0),
(1836, 0, 0, 'The Scarlet Crusade shall smite the wicked and drive evil from these lands!', 12, 0, 0, 0, 0, 0, 2628, 0),
(1837, 0, 0, 'The Scarlet Crusade shall smite the wicked and drive evil from these lands!', 12, 0, 0, 0, 0, 0, 2628, 0),
(1838, 0, 0, 'The Scarlet Crusade shall smite the wicked and drive evil from these lands!', 12, 0, 0, 0, 0, 0, 2628, 0),
(2421, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(2421, 0, 1, 'Me smash! You die!', 12, 0, 0, 0, 0, 0, 1926, 0),
(2571, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(2571, 0, 1, 'Me smash! You die!', 12, 0, 0, 0, 0, 0, 1926, 0),
(2603, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(2716, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(2716, 0, 1, 'Me smash! You die!', 12, 0, 0, 0, 0, 0, 1926, 0),
(2773, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(2773, 0, 1, 'Me smash! You die!', 12, 0, 0, 0, 0, 0, 1926, 0),
(2944, 0, 0, 'I''ll crush you!', 12, 0, 0, 0, 0, 0, 1925, 0),
(2944, 0, 1, 'Me smash! You die!', 12, 0, 0, 0, 0, 0, 1926, 0),
(2949, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(2949, 0, 1, 'More bones to gnaw on...', 12, 0, 0, 0, 0, 0, 1871, 0),
(2950, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(2950, 0, 1, 'More bones to gnaw on...', 12, 0, 0, 0, 0, 0, 1871, 0),
(2951, 0, 0, 'Grrrr... fresh meat!', 12, 0, 0, 0, 0, 0, 1870, 0),
(2951, 0, 1, 'More bones to gnaw on...', 12, 0, 0, 0, 0, 0, 1871, 0),
(11340, 0, 0, 'Feel da big bad voodoo!', 12, 0, 0, 0, 0, 0, 10438, 0),
(11340, 0, 1, 'I gonna make you into mojo!', 12, 0, 0, 0, 0, 0, 10435, 0),
(11340, 0, 2, 'Troll mojo da strongest mojo!', 12, 0, 0, 0, 0, 0, 10437, 0),
(11340, 0, 3, 'Your skull gonna decorate our ritual altars!', 12, 0, 0, 0, 0, 0, 10436, 0),
(11350, 0, 0, 'I gonna make you into mojo!', 12, 0, 0, 0, 0, 0, 10435, 0),
(11350, 0, 1, 'Killing you be easy.', 12, 0, 0, 0, 0, 0, 1909, 0),
(11350, 0, 2, 'My weapon be thirsty!', 12, 0, 0, 0, 0, 0, 1908, 0),
(11350, 0, 3, 'You be dead soon!', 12, 0, 0, 0, 0, 0, 10434, 0),
(11351, 0, 0, 'I gonna make you into mojo!', 12, 0, 0, 0, 0, 0, 10435, 0),
(11351, 0, 1, 'Killing you be easy.', 12, 0, 0, 0, 0, 0, 1909, 0),
(11351, 0, 2, 'My weapon be thirsty!', 12, 0, 0, 0, 0, 0, 1908, 0),
(11351, 0, 3, 'You be dead soon!', 12, 0, 0, 0, 0, 0, 10434, 0),
(11353, 0, 0, 'I gonna make you into mojo!', 12, 0, 0, 0, 0, 0, 10435, 0),
(11353, 0, 1, 'Killing you be easy.', 12, 0, 0, 0, 0, 0, 1909, 0),
(11353, 0, 2, 'My weapon be thirsty!', 12, 0, 0, 0, 0, 0, 1908, 0),
(11353, 0, 3, 'You be dead soon!', 12, 0, 0, 0, 0, 0, 10434, 0),
(11830, 0, 0, 'Feel da big bad voodoo!', 12, 0, 0, 0, 0, 0, 10438, 0),
(11830, 0, 1, 'I gonna make you into mojo!', 12, 0, 0, 0, 0, 0, 10435, 0),
(11830, 0, 2, 'Troll mojo da strongest mojo!', 12, 0, 0, 0, 0, 0, 10437, 0),
(11830, 0, 3, 'Your skull gonna decorate our ritual altars!', 12, 0, 0, 0, 0, 0, 10436, 0),
(15111, 0, 0, 'Feel da big bad voodoo!', 12, 0, 0, 0, 0, 0, 10438, 0),
(15111, 0, 1, 'I gonna make you into mojo!', 12, 0, 0, 0, 0, 0, 10435, 0),
(15111, 0, 2, 'Troll mojo da strongest mojo!', 12, 0, 0, 0, 0, 0, 10437, 0),
(15111, 0, 3, 'Your skull gonna decorate our ritual altars!', 12, 0, 0, 0, 0, 0, 10436, 0);

-- the Talk: creature, event, chance, event flags, event params 1-4, target type
DROP TEMPORARY TABLE IF EXISTS `everlake_sayai`;
CREATE TEMPORARY TABLE `everlake_sayai` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `ev` TINYINT UNSIGNED NOT NULL, `chance` TINYINT UNSIGNED NOT NULL,
  `eflags` SMALLINT UNSIGNED NOT NULL, `p1` INT UNSIGNED NOT NULL, `p2` INT UNSIGNED NOT NULL, `p3` INT UNSIGNED NOT NULL, `p4` INT UNSIGNED NOT NULL,
  `tt` TINYINT UNSIGNED NOT NULL, `rid` SMALLINT UNSIGNED NOT NULL DEFAULT 0, `ok` TINYINT NOT NULL DEFAULT 0);
INSERT INTO `everlake_sayai` (`entry`, `ev`, `chance`, `eflags`, `p1`, `p2`, `p3`, `p4`, `tt`) VALUES
(94, 4, 15, 1, 0, 0, 0, 0, 2), -- Defias Cutpurse
(712, 4, 15, 1, 0, 0, 0, 0, 2), -- Redridge Thrasher
(1117, 4, 10, 1, 0, 0, 0, 0, 2), -- Rockjaw Bonesnapper
(1159, 4, 20, 1, 0, 0, 0, 0, 2), -- First Mate Snellig
(1176, 4, 10, 1, 0, 0, 0, 0, 2), -- Tunnel Rat Forager
(1773, 4, 15, 1, 0, 0, 0, 0, 2), -- Rot Hide Mystic
(1826, 4, 100, 1, 0, 0, 0, 0, 2), -- Scarlet Mage
(1831, 4, 100, 1, 0, 0, 0, 0, 2), -- Scarlet Hunter
(1833, 4, 100, 1, 0, 0, 0, 0, 2), -- Scarlet Knight
(1835, 4, 100, 1, 0, 0, 0, 0, 2), -- Scarlet Invoker
(1836, 4, 100, 1, 0, 0, 0, 0, 2), -- Scarlet Cavalier
(1837, 4, 100, 1, 0, 0, 0, 0, 2), -- Scarlet Judge
(1838, 4, 100, 1, 0, 0, 0, 0, 2), -- Scarlet Interrogator
(2421, 4, 10, 1, 0, 0, 0, 0, 2), -- Muckrake
(2571, 4, 10, 1, 0, 0, 0, 0, 2), -- Boulderfist Lord
(2603, 4, 10, 1, 0, 0, 0, 0, 2), -- Kovork
(2716, 4, 10, 1, 0, 0, 0, 0, 2), -- Dustbelcher Wyrmhunter
(2773, 4, 10, 1, 0, 0, 0, 0, 2), -- Or'Kalar
(2944, 4, 10, 1, 0, 0, 0, 0, 2), -- Boss Tho'grun
(2949, 4, 15, 1, 0, 0, 0, 0, 2), -- Palemane Tanner
(2950, 4, 15, 1, 0, 0, 0, 0, 2), -- Palemane Skinner
(2951, 4, 15, 1, 0, 0, 0, 0, 2), -- Palemane Poacher
(11340, 4, 20, 1, 0, 0, 0, 0, 2), -- Hakkari Blood Priest
(11350, 4, 10, 1, 0, 0, 0, 0, 2), -- Gurubashi Axe Thrower
(11351, 4, 10, 1, 0, 0, 0, 0, 2), -- Gurubashi Headhunter
(11353, 4, 10, 1, 0, 0, 0, 0, 2), -- Gurubashi Blood Drinker
(11830, 4, 20, 1, 0, 0, 0, 0, 2), -- Hakkari Priest
(15111, 4, 20, 1, 0, 0, 0, 0, 2); -- Mad Servant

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
SELECT 'creature_template', c.`entry`, 0, 0, 102, @EVERLAKE_FILE, 'AIName '''' -> SmartAI (line said on live)'
FROM `everlake_sayai` a JOIN `creature_template` c ON c.`entry` = a.`entry` WHERE a.`ok` = 1 AND IFNULL(c.`AIName`, '') = '';
UPDATE `creature_template` c JOIN `everlake_sayai` a ON a.`entry` = c.`entry` SET c.`AIName` = 'SmartAI'
WHERE a.`ok` = 1 AND IFNULL(c.`AIName`, '') = '';

DROP TEMPORARY TABLE `everlake_sayai`;
DROP TEMPORARY TABLE `everlake_say`;

COMMIT;
