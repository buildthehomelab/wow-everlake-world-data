-- Kill reputation values and caps that differ from live.
-- 2026_11_29_107_world_everlake_kill_reputation_values.sql: written by hand, not tried in game (2026-11-29).
--
-- Checked: the 415 spawned creatures whose Wowhead Forever page records kill reputation (the tracker's crawl so far)
-- against creature_onkill_reputation, faction by faction (2026_11_29_106 adds the creatures with no row).
--   Values: 94 differ and are set to live's, among them Zul'Gurub's Zandalar Tribe mobs (3-5 a kill), Molten Core's
--   Hydraxian Waterlords trash (20, not 40), Ahn'Qiraj's Cenarion Circle and Brood of Nozdormu bosses and trash (Ossirian
--   100, Moam, Kurinnaxx, Ayamiss and Buru 50, Rajaxx 50, the Twin Emperors 33-34, C'Thun 500), Desolace's Magram and
--   Gelkis khans and Warug's Bodyguard, and Naxxramas's Argent Dawn mobs (Kel'Thuzad 500; the trash the realm gave 0).
--   Caps: where Wowhead lets a gain go higher than the realm (Booty Bay from the Bloodsail to Friendly, Gadgetzan from
--   the Wastewander to Friendly, Argent Dawn from the Scholomance and Stratholme mobs, Hydraxian Waterlords from Molten
--   Core's bosses and Zandalar Tribe to Exalted, and others), the cap is raised to Wowhead's.
-- Left as they are: 41 caps Wowhead puts lower than the realm (the Hinterlands trolls' Wildhammer Clan at Neutral to
--   Honored, mobs side by side differing for no clear reason), the caps of losses (the core does not cap those), the
--   Bloodsail Buccaneers caps Wowhead gives as 0, spillover factions Wowhead lists (Gadgetzan, Booty Bay and the
--   Cenarion Circle, which the core's spillover gives), and the realm's factions Wowhead does not list.
-- Wowhead's cap ("until") is the realm's MaxStanding; no cap is 7 (Exalted). A slot changes only while it still holds
-- the faction, value and cap this file expects. Every change is recorded in everlake_import_rows. Never edit this file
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
SET @EVERLAKE_FILE := '2026_11_29_107_world_everlake_kill_reputation_values.sql';

START TRANSACTION;

-- creature, faction, old value, old cap, new value, new cap, name
DROP TEMPORARY TABLE IF EXISTS `everlake_krv`;
CREATE TEMPORARY TABLE `everlake_krv` (`entry` INT UNSIGNED NOT NULL, `faction` SMALLINT NOT NULL, `ov` INT NOT NULL, `oc` TINYINT NOT NULL,
  `nv` INT NOT NULL, `nc` TINYINT NOT NULL, `name` VARCHAR(100) NOT NULL, `slot` TINYINT NOT NULL DEFAULT 0, PRIMARY KEY (`entry`, `faction`));
INSERT INTO `everlake_krv` (`entry`, `faction`, `ov`, `oc`, `nv`, `nc`, `name`) VALUES
(1847, 529, 15, 4, 5, 4, 'Foulmane'),
(1852, 529, 15, 7, 25, 7, 'Araj the Summoner'),
(4662, 92, 100, 4, 20, 4, 'Magram Bonepaw'),
(4662, 93, -500, 4, -100, 4, 'Magram Bonepaw'),
(4723, 21, 25, 5, 5, 5, 'Foreman Cozzle'),
(5601, 92, 100, 4, 25, 4, 'Khan Jehn'),
(5601, 93, -500, 4, -125, 4, 'Khan Jehn'),
(5602, 92, -100, 4, -125, 4, 'Khan Shaka'),
(5602, 93, 20, 4, 25, 4, 'Khan Shaka'),
(6068, 92, 100, 4, 5, 4, 'Warug''s Bodyguard'),
(6068, 93, -500, 4, -25, 4, 'Warug''s Bodyguard'),
(7442, 576, 6, 5, 5, 5, 'Winterfall Pathfinder'),
(7847, 369, 25, 5, 15, 5, 'Caliph Scorpidsting'),
(9816, 749, 50, 5, 20, 5, 'Pyroguard Emberseer'),
(10486, 529, 5, 5, 25, 7, 'Risen Warrior'),
(10558, 529, 25, 7, 5, 7, 'Hearthsinger Forresten'),
(10821, 529, 15, 4, 25, 5, 'Hed''mush the Rotting'),
(10826, 529, 15, 4, 25, 5, 'Lord Darkscythe'),
(11338, 270, 5, 5, 4, 7, 'Hakkari Shadowcaster'),
(11339, 270, 5, 5, 3, 7, 'Hakkari Shadow Hunter'),
(11340, 270, 5, 5, 4, 7, 'Hakkari Blood Priest'),
(11350, 270, 3, 5, 4, 7, 'Gurubashi Axe Thrower'),
(11351, 270, 5, 5, 3, 7, 'Gurubashi Headhunter'),
(11352, 270, 3, 5, 5, 7, 'Gurubashi Berserker'),
(11353, 270, 5, 5, 4, 7, 'Gurubashi Blood Drinker'),
(11356, 270, 5, 5, 4, 7, 'Gurubashi Champion'),
(11359, 270, 5, 5, 4, 7, 'Soulflayer'),
(11361, 270, 3, 5, 4, 7, 'Zulian Tiger'),
(11370, 270, 5, 5, 4, 7, 'Razzashi Broodwidow'),
(11371, 270, 5, 5, 4, 7, 'Razzashi Serpent'),
(11372, 270, 5, 5, 4, 7, 'Razzashi Adder'),
(11373, 270, 5, 5, 4, 7, 'Razzashi Cobra'),
(11374, 270, 3, 5, 4, 7, 'Hooktooth Frenzy'),
(11666, 749, 40, 5, 20, 5, 'Firewalker'),
(11667, 749, 40, 5, 20, 5, 'Flameguard'),
(11830, 270, 5, 5, 3, 7, 'Hakkari Priest'),
(11831, 270, 5, 5, 3, 7, 'Hakkari Witch Doctor'),
(12076, 749, 40, 5, 20, 5, 'Lava Elemental'),
(12100, 749, 40, 5, 20, 5, 'Lava Reaver'),
(12101, 749, 20, 5, 15, 5, 'Lava Surger'),
(14532, 270, 5, 5, 4, 7, 'Razzashi Venombrood'),
(14750, 270, 3, 5, 4, 7, 'Gurubashi Bat Rider'),
(14821, 270, 5, 5, 4, 7, 'Razzashi Raptor'),
(14825, 270, 5, 5, 4, 7, 'Withered Mistress'),
(14880, 270, 5, 5, 4, 7, 'Razzashi Skitterer'),
(14882, 270, 3, 5, 4, 7, 'Atal''ai Mistress'),
(14883, 270, 5, 5, 3, 7, 'Voodoo Slave'),
(15043, 270, 3, 5, 4, 7, 'Zulian Crocolisk'),
(15111, 270, 5, 5, 4, 7, 'Mad Servant'),
(15168, 609, 3, 6, 5, 7, 'Vile Scarab'),
(15275, 910, 210, 3, 33, 7, 'Emperor Vek''nilash'),
(15276, 910, 210, 3, 34, 7, 'Emperor Vek''lor'),
(15277, 609, 0, 7, 5, 7, 'Anubisath Defender'),
(15308, 609, 5, 7, 1, 7, 'Twilight Prophet'),
(15318, 609, 3, 6, 5, 7, 'Hive''Zara Drone'),
(15319, 609, 3, 6, 5, 7, 'Hive''Zara Collector'),
(15320, 609, 3, 6, 5, 7, 'Hive''Zara Soldier'),
(15323, 609, 3, 6, 5, 7, 'Hive''Zara Sandstalker'),
(15324, 609, 3, 6, 5, 7, 'Qiraji Gladiator'),
(15325, 609, 3, 6, 5, 7, 'Hive''Zara Wasp'),
(15327, 609, 3, 6, 5, 7, 'Hive''Zara Stinger'),
(15333, 609, 3, 6, 5, 7, 'Silicate Feeder'),
(15336, 609, 3, 6, 5, 7, 'Hive''Zara Tail Lasher'),
(15338, 609, 3, 6, 5, 7, 'Obsidian Destroyer'),
(15339, 609, 300, 7, 100, 7, 'Ossirian the Unscarred'),
(15340, 609, 150, 7, 50, 7, 'Moam'),
(15341, 910, 34, 7, 50, 7, 'General Rajaxx'),
(15348, 609, 150, 7, 50, 7, 'Kurinnaxx'),
(15355, 609, 3, 6, 5, 7, 'Anubisath Guardian'),
(15369, 609, 150, 7, 50, 7, 'Ayamiss the Hunter'),
(15370, 609, 150, 7, 50, 7, 'Buru the Gorger'),
(15461, 609, 3, 6, 5, 7, 'Shrieker Scarab'),
(15462, 609, 3, 6, 5, 7, 'Spitting Scarab'),
(15541, 609, 5, 5, 1, 5, 'Twilight Marauder Morna'),
(15727, 910, 2500, 7, 500, 7, 'C''Thun'),
(15744, 910, 200, 2, 375, 3, 'Imperial Qiraji Destroyer'),
(15990, 529, 100, 7, 500, 7, 'Kel''Thuzad'),
(16018, 529, 50, 7, 25, 7, 'Bile Retcher'),
(16020, 529, 0, 7, 25, 7, 'Mad Scientist'),
(16022, 529, 0, 7, 25, 7, 'Surgical Assistant'),
(16025, 529, 50, 7, 25, 7, 'Stitched Spewer'),
(16067, 529, 0, 7, 50, 7, 'Skeletal Steed'),
(16146, 529, 0, 7, 25, 7, 'Deathknight'),
(16154, 529, 0, 7, 50, 7, 'Risen Deathknight'),
(16156, 529, 0, 7, 50, 7, 'Dark Touched Warrior'),
(16157, 529, 0, 7, 50, 7, 'Doom Touched Warrior'),
(16158, 529, 0, 7, 50, 7, 'Death Touched Warrior'),
(16167, 529, 0, 7, 5, 7, 'Bony Construct'),
(16184, 529, 15, 7, 5, 7, 'Nerubian Overseer'),
(16243, 529, 0, 7, 25, 7, 'Plague Slime'),
(16244, 529, 0, 7, 25, 7, 'Infectious Ghoul'),
(16368, 529, 25, 7, 5, 7, 'Necropolis Acolyte'),
(16447, 529, 0, 7, 25, 7, 'Plagued Ghoul'),
(16452, 529, 25, 7, 50, 7, 'Necro Knight Guardian'),
(1561, 21, 5, 3, 5, 4, 'Bloodsail Raider'),
(1562, 21, 5, 3, 5, 4, 'Bloodsail Mage'),
(1563, 21, 5, 3, 5, 4, 'Bloodsail Swashbuckler'),
(1564, 21, 5, 3, 5, 4, 'Bloodsail Warlock'),
(1565, 21, 5, 3, 5, 4, 'Bloodsail Sea Dog'),
(1653, 21, 5, 3, 5, 4, 'Bloodsail Elder Magus'),
(4505, 21, 5, 3, 5, 5, 'Bloodsail Deckhand'),
(4506, 21, 5, 3, 5, 4, 'Bloodsail Swabby'),
(4638, 92, 20, 4, 20, 5, 'Magram Scout'),
(4640, 92, 20, 4, 20, 5, 'Magram Wrangler'),
(4641, 92, 20, 4, 20, 5, 'Magram Windchaser'),
(5615, 369, 5, 3, 5, 4, 'Wastewander Rogue'),
(5616, 369, 5, 3, 5, 4, 'Wastewander Thief'),
(5617, 369, 5, 3, 5, 4, 'Wastewander Shadow Mage'),
(5618, 369, 5, 3, 5, 4, 'Wastewander Bandit'),
(5623, 369, 5, 3, 5, 4, 'Wastewander Assassin'),
(7438, 576, 5, 5, 5, 7, 'Winterfall Ursa'),
(7439, 576, 5, 5, 5, 7, 'Winterfall Shaman'),
(8550, 529, 5, 4, 5, 5, 'Shadowmage'),
(9017, 749, 15, 5, 15, 7, 'Lord Incendius'),
(10382, 529, 5, 5, 5, 7, 'Mangled Cadaver'),
(10390, 529, 5, 5, 5, 7, 'Skeletal Guardian'),
(10398, 529, 5, 5, 5, 7, 'Thuzadin Shadowcaster'),
(10400, 529, 5, 5, 5, 7, 'Thuzadin Necromancer'),
(10405, 529, 5, 5, 5, 7, 'Plague Ghoul'),
(10406, 529, 5, 5, 5, 7, 'Ghoul Ravener'),
(10475, 529, 5, 5, 5, 7, 'Scholomance Student'),
(10478, 529, 5, 5, 5, 7, 'Splintered Skeleton'),
(10488, 529, 5, 5, 5, 7, 'Risen Construct'),
(10489, 529, 5, 5, 5, 7, 'Risen Guard'),
(10491, 529, 5, 5, 5, 7, 'Risen Bonewarder'),
(10495, 529, 5, 5, 5, 7, 'Diseased Ghoul'),
(11082, 529, 5, 5, 5, 7, 'Stratholme Courier'),
(11357, 270, 3, 5, 3, 7, 'Son of Hakkar'),
(11360, 270, 4, 5, 4, 7, 'Zulian Cub'),
(11365, 270, 3, 5, 3, 7, 'Zulian Panther'),
(11368, 270, 4, 5, 4, 7, 'Bloodseeker Bat'),
(11873, 529, 5, 4, 5, 5, 'Spectral Attendant'),
(11880, 609, 1, 4, 1, 5, 'Twilight Avenger'),
(11881, 609, 1, 4, 1, 5, 'Twilight Geolord'),
(11882, 609, 1, 4, 1, 5, 'Twilight Stonecaller'),
(11982, 749, 100, 6, 100, 7, 'Magmadar'),
(12056, 749, 100, 6, 100, 7, 'Baron Geddon'),
(12057, 749, 100, 6, 100, 7, 'Garr'),
(12098, 749, 100, 6, 100, 7, 'Sulfuron Harbinger'),
(12118, 749, 100, 6, 100, 7, 'Lucifron'),
(12259, 749, 100, 6, 100, 7, 'Gehennas'),
(12262, 529, 5, 4, 5, 5, 'Ziggurat Protector'),
(12263, 529, 5, 4, 5, 5, 'Slaughterhouse Protector'),
(12264, 749, 100, 6, 100, 7, 'Shazzrah'),
(15213, 609, 1, 4, 1, 5, 'Twilight Overlord'),
(15335, 609, 3, 6, 3, 7, 'Flesh Hunter');
UPDATE `everlake_krv` k JOIN `creature_onkill_reputation` o ON o.`creature_id` = k.`entry`
SET k.`slot` = CASE WHEN o.`RewOnKillRepFaction1` = k.`faction` AND o.`RewOnKillRepValue1` = k.`ov` AND o.`MaxStanding1` = k.`oc` THEN 1
                    WHEN o.`RewOnKillRepFaction2` = k.`faction` AND o.`RewOnKillRepValue2` = k.`ov` AND o.`MaxStanding2` = k.`oc` THEN 2
                    ELSE 0 END;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_onkill_reputation', k.`entry`, k.`faction`, 0, 107, @EVERLAKE_FILE,
       CONCAT('faction ', k.`faction`, ': ', k.`ov`, ' up to ', k.`oc`, ' -> ', k.`nv`, ' up to ', k.`nc`, ' (Wowhead Forever)')
FROM `everlake_krv` k WHERE k.`slot` > 0;
UPDATE `creature_onkill_reputation` o JOIN `everlake_krv` k ON k.`entry` = o.`creature_id` AND k.`slot` = 1
SET o.`RewOnKillRepValue1` = k.`nv`, o.`MaxStanding1` = k.`nc`;
UPDATE `creature_onkill_reputation` o JOIN `everlake_krv` k ON k.`entry` = o.`creature_id` AND k.`slot` = 2
SET o.`RewOnKillRepValue2` = k.`nv`, o.`MaxStanding2` = k.`nc`;
DROP TEMPORARY TABLE `everlake_krv`;

COMMIT;
