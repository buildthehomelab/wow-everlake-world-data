-- Creatures whose level is missing or far from their level on live.
-- 2026_11_28_118_world_everlake_creature_levels_on_live.sql: written by hand, not tried in game (2026-11-28).
--
-- On this core a creature's level comes from creature_classic_level (or creature_classic_level_spawn for one spawn);
-- without either it scales with its ContentTuning, and with none of that it takes its area's tuning
-- (Creature::ApplyLevelScaling). Checked: every spawned creature (9,707) against Wowhead Forever's "Level" line, with
-- Icy Veins' recorded levels (from players' addons) and EG Link's sightings as second witnesses.
--   a) No level source at all: 74 creatures; 25 have a live level both Wowhead and Icy Veins (or EG Link) give, so they
--      get a creature_classic_level row: Forever NPCs such as Liv Bradford, Stuart, Elrick, Tyrisius, Deliana, Komuk,
--      Moonstrider, Talisara Valewind, the new trainers and townsfolk of 277xxx, and the barber Donovan Steelbeard.
--   b) A level more than 2 off Wowhead's range: 82 creatures; 74 where Icy Veins (or EG Link) agree with Wowhead get
--      live's range. Most came in with an inferred level: Cenarion Warden 5 -> 62, the Slumbering Druids 5 -> 60,
--      Skylord Omnuron, Kaylaena Springwhisper, Phoebe Highfeather and Highfeather Maverick 1 -> 60/61, Prowler and
--      Outcast Marauder 60 -> 41-43, the Dalaran children and pets 38/39 -> 4-7, Forever's riding mount showcases and
--      stable horses to 1-2, Peasant and Peon 58 -> 54-55, Theramore Guard 37 -> 57, Southshore Defender 32 -> 55.
-- Left out: creatures where only Wowhead gives a level (Lunar Festival Reveler, the training dummies, Terry Lawrence,
-- one Slumbering Druid, Ghost of Olgra, Performer, Hungry Patron) and the 49 without a live level.
-- A row changes only while its level is still what this file expects (a new row only while the creature has none).
-- Every change is recorded in everlake_import_rows. Never edit this file once it is deployed: a later fix is a new file.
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
SET @EVERLAKE_FILE := '2026_11_28_118_world_everlake_creature_levels_on_live.sql';

START TRANSACTION;

-- entry, the level it has now (0/0 = no row), live's level range
DROP TEMPORARY TABLE IF EXISTS `everlake_lv`;
CREATE TEMPORARY TABLE `everlake_lv` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `old_min` TINYINT UNSIGNED NOT NULL,
  `old_max` TINYINT UNSIGNED NOT NULL, `lmin` TINYINT UNSIGNED NOT NULL, `lmax` TINYINT UNSIGNED NOT NULL);
INSERT INTO `everlake_lv` (`entry`, `old_min`, `old_max`, `lmin`, `lmax`) VALUES
(219, 20, 20, 45, 45), -- [UNUSED] Logan Mar
(32669, 30, 30, 1, 1), -- Colin
(203475, 0, 0, 30, 30), -- Liv Bradford
(203478, 0, 0, 10, 10), -- Stuart
(217836, 0, 0, 35, 35), -- Needletooth
(221575, 0, 0, 45, 45), -- Elrick
(221985, 0, 0, 40, 40), -- Tyrisius
(230319, 0, 0, 60, 60), -- Deliana
(243090, 58, 58, 1, 1), -- Elfin Rabbit
(248419, 58, 58, 1, 3), -- Mirt
(249226, 0, 0, 61, 61), -- Death Wailer
(249235, 1, 1, 60, 60), -- Kaylaena Springwhisper
(250942, 20, 20, 50, 50), -- Toumani Dabati
(251320, 58, 58, 54, 55), -- Peasant
(251321, 58, 58, 54, 55), -- Peon
(252364, 30, 30, 5, 5), -- Pancakes
(252536, 30, 30, 5, 5), -- Lulu
(252537, 30, 30, 5, 5), -- Misifus
(254131, 1, 1, 60, 60), -- Skylord Omnuron
(254284, 60, 60, 42, 43), -- Outcast Marauder
(255207, 60, 60, 41, 43), -- Prowler
(255560, 35, 35, 39, 41), -- Magram Guardian
(255701, 0, 0, 60, 60), -- Maralus
(256433, 39, 39, 32, 33), -- Woodworker
(256658, 39, 39, 25, 25), -- Gur'dok
(257673, 57, 57, 60, 60), -- Ugkragg
(258139, 22, 22, 40, 40), -- Frothrik Saegrund
(259056, 0, 0, 45, 45), -- Komuk
(259096, 5, 5, 62, 62), -- Cenarion Warden
(259232, 5, 5, 60, 60), -- Slumbering Druid
(259234, 5, 5, 60, 60), -- Slumbering Druid
(260471, 43, 43, 39, 39), -- Thrash
(260825, 1, 1, 60, 61), -- Phoebe Highfeather
(260860, 1, 1, 40, 40), -- Sentry Childers
(260873, 57, 57, 40, 40), -- Dudd Fizzlescroll
(261485, 37, 37, 57, 57), -- Theramore Guard
(261529, 30, 30, 40, 40), -- Riding Striped Frostsaber
(261578, 30, 30, 40, 40), -- Riding Striped Nightsaber
(261579, 30, 30, 1, 2), -- Riding Spotted Frostsaber
(261961, 55, 55, 60, 60), -- Hekshi
(262016, 55, 55, 49, 49), -- Fallen Adventurer
(262033, 54, 54, 60, 60), -- Suspicious Adventurer
(262143, 42, 42, 45, 45), -- Scout Raroul
(263749, 41, 41, 44, 44), -- Gronok the Butcher
(264473, 1, 1, 61, 61), -- Highfeather Maverick
(264663, 63, 63, 55, 55), -- Dead Orc
(265346, 21, 21, 50, 50), -- Aurian Highgrove
(265347, 20, 20, 50, 50), -- Bhalir Firebrew
(265348, 20, 20, 50, 50), -- Agriel Firebrew
(268313, 25, 25, 1, 1), -- Black Stallion
(268314, 25, 25, 1, 1), -- Brown Horse
(268316, 25, 25, 1, 1), -- Chestnut Mare
(268318, 25, 25, 1, 1), -- Pinto
(269139, 40, 40, 1, 1), -- Grey Riding Kodo
(269140, 40, 40, 1, 1), -- Brown Riding Kodo
(269647, 52, 52, 42, 42), -- Mus'hale
(269682, 38, 38, 5, 5), -- Dakotah
(269683, 39, 39, 4, 4), -- Marcus
(269684, 38, 38, 5, 5), -- Selene
(269685, 38, 38, 7, 7), -- Matthew
(269687, 38, 38, 5, 5), -- Katrixa
(269691, 39, 39, 5, 5), -- Horse
(269697, 39, 39, 5, 5), -- Luna
(269698, 39, 39, 5, 5), -- Aedamas
(270570, 39, 39, 55, 55), -- Justine Kai
(271736, 38, 38, 4, 4), -- Josh
(272260, 20, 20, 24, 24), -- Lost Stalker
(272284, 29, 29, 24, 24), -- Lost Defender
(272391, 0, 0, 56, 57), -- Moonstrider
(272641, 37, 37, 1, 1), -- Samantha Wheeler
(272914, 20, 20, 1, 1), -- Cat
(272944, 20, 20, 1, 1), -- Dog
(272957, 55, 55, 45, 45), -- Adelbert Edmunds
(272958, 55, 55, 45, 45), -- Rickard Hardee
(273264, 0, 0, 12, 12), -- Talisara Valewind
(274905, 55, 55, 1, 1), -- Seajay the Oar-Fetcher
(274921, 0, 0, 20, 20), -- Caretaker Kalvan
(274926, 0, 0, 1, 1), -- Buddy
(274965, 58, 58, 55, 55), -- Elderwild Alliance Defender
(275023, 16, 16, 40, 40), -- Furious Auberdine Sentinel
(275086, 32, 32, 55, 55), -- Southshore Defender
(276591, 0, 0, 26, 26), -- Spoogledorf
(276734, 6, 6, 1, 2), -- Swift White Mechanostrider
(276735, 6, 6, 1, 2), -- Swift Yellow Mechanostrider
(276736, 6, 6, 1, 2), -- Swift Green Mechanostrider
(276785, 8, 8, 1, 2), -- Swift Brown Steed
(276787, 9, 9, 1, 2), -- Swift White Steed
(276802, 0, 0, 41, 41), -- Shiro Hobblespark
(276808, 20, 20, 52, 52), -- Traveling Adventurer
(277037, 0, 0, 35, 35), -- Donovan Steelbeard
(277062, 0, 0, 25, 25), -- Ancelina
(277067, 0, 0, 11, 11), -- Vela El'wyth
(277285, 0, 0, 27, 27), -- Jamis Nulink
(277402, 0, 0, 11, 11), -- Xephos Lehparsi
(277723, 0, 0, 10, 10), -- Jaekal Galeshot
(277728, 0, 0, 9, 9), -- Gelia Shardsong
(277766, 0, 0, 12, 12), -- Angie Cilas
(278105, 0, 0, 5, 5), -- Morty
(278116, 0, 0, 9, 9); -- Adem Spiresong

-- only while the level is still what this file expects
DELETE x FROM `everlake_lv` x
WHERE (x.`old_min` = 0 AND EXISTS (SELECT 1 FROM `creature_classic_level` l WHERE l.`entry` = x.`entry`))
   OR (x.`old_min` <> 0 AND NOT EXISTS (SELECT 1 FROM `creature_classic_level` l WHERE l.`entry` = x.`entry`
                                        AND l.`level_min` = x.`old_min` AND l.`level_max` = x.`old_max`))
   OR NOT EXISTS (SELECT 1 FROM `creature_template` t WHERE t.`entry` = x.`entry`);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_classic_level', x.`entry`, 0, 0, 118, @EVERLAKE_FILE,
       CONCAT(IF(x.`old_min` = 0, 'new row', CONCAT('level ', x.`old_min`, '-', x.`old_max`)), ' -> ', x.`lmin`, '-', x.`lmax`,
              ' (Wowhead Forever level, Icy Veins / EG Link recorded levels)')
FROM `everlake_lv` x;
INSERT INTO `creature_classic_level` (`entry`, `level_min`, `level_max`)
SELECT x.`entry`, x.`lmin`, x.`lmax` FROM `everlake_lv` x
ON DUPLICATE KEY UPDATE `level_min` = VALUES(`level_min`), `level_max` = VALUES(`level_max`);
DROP TEMPORARY TABLE `everlake_lv`;

COMMIT;
