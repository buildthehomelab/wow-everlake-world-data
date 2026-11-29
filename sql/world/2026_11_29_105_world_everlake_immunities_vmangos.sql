-- Creatures immune to a school or a mechanic in VMaNGOS that the realm leaves open.
-- 2026_11_29_105_world_everlake_immunities_vmangos.sql: written by hand, not tried in game (2026-11-29).
--
-- The core's 2026_10_11_03 gave vanilla creatures VMaNGOS's immunities (a row of their own, ID 5000000 + entry), from an
-- older VMaNGOS dump. Checked again: every spawned creature (9,723) against VMaNGOS's world database at migration
-- 20261124213711 (patch 1.12; its creature_template mechanic_immune_mask and school_immune_mask, read by the tracker; no
-- Forever source records immunities). Its mechanic bit m-1 is the realm's bit m. 1,687 creatures are immune to something:
--   a) 87 have no immunity row on the realm at all. Among them Lieutenant Fangore, Lost Whelp and Balgaras the Foul
--      (shadow), Garneg Charskull, Scorched Guardian and Immolatus (fire), the Frostmaul Giant and Preserver and
--      Kashoch the Reaver (frost): the retail rows they had say the same, and the core's 2026_10_25_28 removed them because
--      the older dump gave them nothing. Also Hematos, the Burning Blade, Hederine and Rage Talon mobs, the Emeraldon and
--      Verdantine treants, Occulus, Tick, Grethok the Controller, the Defiler and League of Arathor Elites and others. Each gets
--      its own row (ID 5000000 + entry) with VMaNGOS's masks.
--   b) 159 have their own row but it lacks some of VMaNGOS's immunities (most often interrupt, stun, bleed, snare and
--      root; schools: nature on 20, mostly Rock Elementals and other earth elementals). Those bits are added; nothing the
--      row already has is taken away.
-- Nothing is removed where the realm has more than VMaNGOS. A row is only written while the creature has no immunity row
-- (a) or still points at its own row with the masks this file expects (b). Every change is recorded in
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
SET @EVERLAKE_FILE := '2026_11_29_105_world_everlake_immunities_vmangos.sql';

START TRANSACTION;

-- a) creatures with no immunity row: entry, school mask, mechanics mask, name
DROP TEMPORARY TABLE IF EXISTS `everlake_imm_new`;
CREATE TEMPORARY TABLE `everlake_imm_new` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `school` TINYINT NOT NULL, `mech` BIGINT NOT NULL,
  `name` VARCHAR(120) NOT NULL);
INSERT INTO `everlake_imm_new` (`entry`, `school`, `mech`, `name`) VALUES
(703, 32, 0, 'Lieutenant Fangore'),
(1043, 32, 0, 'Lost Whelp'),
(1364, 32, 0, 'Balgaras the Foul'),
(2108, 4, 0, 'Garneg Charskull'),
(2215, 0, 2, 'High Executor Darthalia'),
(2726, 4, 0, 'Scorched Guardian'),
(3197, 0, 32, 'Burning Blade Fanatic'),
(3198, 0, 32, 'Burning Blade Apprentice'),
(3727, 0, 32, 'Dark Strand Enforcer'),
(3855, 32, 0, 'Shadowfang Darksoul'),
(3982, 0, 34, 'Monika Sengutz'),
(4488, 0, 32, 'Parqual Fintallas'),
(4663, 0, 32, 'Burning Blade Augur'),
(5314, 8, 67115008, 'Phantim'),
(5718, 8, 4096, 'Rothos'),
(7011, 0, 2080, 'Earthen Rocksmasher'),
(7012, 0, 2048, 'Earthen Sculptor'),
(7044, 4, 4096, 'Black Drake'),
(7045, 4, 0, 'Scalding Drake'),
(7046, 4, 4096, 'Searscale Drake'),
(7093, 8, 0, 'Vile Ooze'),
(7137, 4, 0, 'Immolatus'),
(7396, 0, 18464, 'Earthen Stonebreaker'),
(7428, 16, 0, 'Frostmaul Giant'),
(7429, 16, 0, 'Frostmaul Preserver'),
(7461, 0, 2, 'Hederine Initiate'),
(7462, 0, 2, 'Hederine Manastalker'),
(7463, 0, 2, 'Hederine Slayer'),
(7665, 20, 20482, 'Grol the Destroyer'),
(7666, 20, 20482, 'Archmage Allistarj'),
(7667, 20, 20482, 'Lady Sevine'),
(7980, 0, 32, 'Deathguard Elite'),
(8095, 0, 26752, 'Sul''lithuz Sandcrawler'),
(8120, 0, 2176, 'Sul''lithuz Abomination'),
(8196, 64, 67115040, 'Occulus'),
(8198, 64, 67115040, 'Tick'),
(8318, 0, 34, 'Atal''ai Slave'),
(8716, 0, 2, 'Dreadlord'),
(8718, 0, 2, 'Manahound'),
(8922, 0, 32, 'Bloodhound Mastiff'),
(8976, 4, 0, 'Hematos'),
(9516, 0, 2, 'Lord Banehollow'),
(10057, 0, 34, 'Theodore Mont Claire'),
(10198, 16, 0, 'Kashoch the Reaver'),
(10201, 0, 2, 'Lady Hederine'),
(10366, 0, 10404, 'Rage Talon Dragon Guard'),
(10371, 0, 10276, 'Rage Talon Captain'),
(10372, 0, 11428, 'Rage Talon Fire Tongue'),
(11785, 8, 32768, 'Ambereye Basilisk'),
(11786, 8, 32768, 'Ambereye Reaver'),
(11832, 0, 4096, 'Keeper Remulos'),
(11885, 0, 32, 'Blighthound'),
(12206, 0, 10368, 'Primordial Behemoth'),
(12396, 0, 2, 'Doomguard Commander'),
(12474, 0, 2048, 'Emeraldon Boughguard'),
(12475, 0, 2176, 'Emeraldon Tree Warder'),
(12476, 0, 2048, 'Emeraldon Oracle'),
(12477, 0, 2176, 'Verdantine Boughguard'),
(12478, 0, 2176, 'Verdantine Oracle'),
(12479, 0, 2176, 'Verdantine Tree Warder'),
(12496, 8, 6272, 'Dreamtracker'),
(12498, 8, 6272, 'Dreamstalker'),
(12557, 0, 67246208, 'Grethok the Controller'),
(13019, 0, 32, 'Burning Blade Seer'),
(13219, 0, 2, 'Jekyll Flandring'),
(13776, 0, 2, 'Corporal Teeka Bloodsnarl'),
(13817, 0, 2, 'Voggah Deathgrip'),
(13840, 0, 2, 'Warmaster Laggrond'),
(13959, 0, 135296, 'Alterac Yeti'),
(14388, 4, 0, 'Rogue Black Drake'),
(14720, 0, 20512, 'High Overlord Saurfang'),
(15126, 0, 34, 'Rutherford Twing'),
(15128, 0, 2, 'Defiler Elite'),
(15130, 0, 2, 'League of Arathor Elite'),
(15316, 0, 2176, 'Qiraji Scarab'),
(15317, 0, 2176, 'Qiraji Scorpion'),
(15471, 0, 4128, 'Lieutenant General Andorov'),
(15473, 0, 4128, 'Kaldorei Elite'),
(15591, 0, 32, 'Minion of Weavil'),
(16115, 0, 2, 'Commander Eligor Dawnbringer'),
(16241, 0, 32, 'Argent Recruiter'),
(16255, 0, 2, 'Argent Scout'),
(16285, 0, 32, 'Argent Emissary'),
(16359, 0, 2, 'Argent Messenger'),
(16378, 0, 130, 'Argent Sentry'),
(16787, 0, 2, 'Argent Outfitter'),
(17765, 0, 34, 'Alliance Silithyst Sentinel');
DELETE n FROM `everlake_imm_new` n
WHERE NOT EXISTS (SELECT 1 FROM `creature_template` t WHERE t.`entry` = n.`entry` AND t.`CreatureImmunitiesId` = 0)
   OR EXISTS (SELECT 1 FROM `creature_immunities` i WHERE i.`ID` = 5000000 + n.`entry`);
INSERT INTO `creature_immunities` (`ID`, `SchoolMask`, `DispelTypeMask`, `MechanicsMask`, `Effects`, `Auras`, `ImmuneAoE`, `ImmuneChain`, `Comment`)
SELECT 5000000 + n.`entry`, n.`school`, 0, n.`mech`, '', '', 0, 0, CONCAT('vanilla ', n.`name`, ' (VMaNGOS 20261124)') FROM `everlake_imm_new` n;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_immunities', 5000000 + n.`entry`, 0, 0, 0, @EVERLAKE_FILE, CONCAT('school ', n.`school`, ', mechanics ', n.`mech`, ' (VMaNGOS)')
FROM `everlake_imm_new` n;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template', n.`entry`, 0, 0, 105, @EVERLAKE_FILE, 'CreatureImmunitiesId 0 -> its own row (VMaNGOS)' FROM `everlake_imm_new` n;
UPDATE `creature_template` t JOIN `everlake_imm_new` n ON n.`entry` = t.`entry`
SET t.`CreatureImmunitiesId` = 5000000 + n.`entry` WHERE t.`CreatureImmunitiesId` = 0;
DROP TEMPORARY TABLE `everlake_imm_new`;

-- b) own rows that lack some of VMaNGOS's immunities: entry, old school, old mechanics, new school, new mechanics, name
DROP TEMPORARY TABLE IF EXISTS `everlake_imm_add`;
CREATE TEMPORARY TABLE `everlake_imm_add` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `os` TINYINT NOT NULL, `om` BIGINT NOT NULL,
  `ns` TINYINT NOT NULL, `nm` BIGINT NOT NULL, `name` VARCHAR(120) NOT NULL);
INSERT INTO `everlake_imm_add` (`entry`, `os`, `om`, `ns`, `nm`, `name`) VALUES
(92, 0, 1292031550, 8, 1292031550, 'Rock Elemental'),
(114, 0, 16810016, 0, 16826400, 'Harvest Watcher'),
(1939, 0, 16777248, 0, 16778272, 'Rot Hide Brute'),
(2258, 0, 32768, 8, 32768, 'Stone Fury'),
(2359, 0, 1292033726, 8, 1292033726, 'Elemental Slave'),
(2447, 0, 16784544, 4, 16784544, 'Narillasanz'),
(2735, 0, 1292033726, 8, 1292033726, 'Lesser Rock Elemental'),
(2736, 0, 1292033726, 8, 1292033726, 'Greater Rock Elemental'),
(2748, 0, 16777248, 0, 16814112, 'Archaedas'),
(2752, 0, 32768, 8, 32768, 'Rumbler'),
(2791, 0, 1292033726, 8, 1292033726, 'Enraged Rock Elemental'),
(2851, 0, 2, 0, 34, 'Urda'),
(3305, 0, 2, 0, 34, 'Grisha'),
(3674, 0, 16777248, 8, 16777248, 'Skum'),
(3977, 0, 1234599862, 0, 1301708726, 'High Inquisitor Whitemane'),
(4275, 0, 1217817766, 0, 1217821862, 'Archmage Arugal'),
(4308, 0, 16777248, 0, 16810016, 'Unfettered Spirit'),
(4422, 0, 1217817766, 0, 1217821862, 'Agathelos the Raging'),
(4499, 0, 32768, 8, 32768, 'Rok''Alim the Pounder'),
(4543, 0, 1234599862, 0, 1234632630, 'Bloodmage Thalnos'),
(4676, 4, 0, 4, 32768, 'Lesser Infernal'),
(4860, 0, 34816, 0, 34848, 'Stone Steward'),
(5465, 0, 32768, 8, 32768, 'Land Rager'),
(5775, 0, 16810016, 0, 16814240, 'Verdan the Everliving'),
(5854, 0, 16810016, 0, 16810032, 'Heavy War Golem'),
(6232, 0, 16810016, 0, 16810032, 'Arcane Nullifier X-21'),
(6906, 0, 16777248, 0, 16908320, 'Baelog'),
(6907, 0, 16777248, 0, 16781344, 'Eric "The Swift"'),
(6908, 0, 16777248, 0, 83890336, 'Olaf'),
(6910, 0, 16777248, 0, 16779296, 'Revelosh'),
(7039, 0, 16810016, 0, 16826400, 'War Reaver'),
(7076, 0, 32768, 0, 32800, 'Earthen Guardian'),
(7291, 0, 16781344, 0, 16783392, 'Galgann Firehammer'),
(7354, 0, 16777248, 0, 16777250, 'Ragglesnout'),
(7357, 0, 16777248, 0, 16810016, 'Mordresh Fire Eye'),
(7358, 0, 16777248, 0, 16783392, 'Amnennar the Coldbringer'),
(7397, 0, 16384, 0, 18464, 'Earthen Stonecarver'),
(7728, 0, 262172, 0, 262174, 'Kirith the Damned'),
(7846, 4, 1234599606, 20, 1234632374, 'Teremus the Devourer'),
(8197, 0, 1234599350, 64, 1301708214, 'Chronalis'),
(8567, 0, 16777248, 0, 16783520, 'Glutton'),
(8905, 0, 32768, 0, 34948, 'Warbringer Construct'),
(8906, 0, 32768, 0, 34948, 'Ragereaver Golem'),
(8907, 0, 32768, 0, 16828544, 'Wrath Hammer Construct'),
(8908, 0, 32768, 0, 34960, 'Molten War Golem'),
(8983, 0, 1226211254, 0, 1293320118, 'Golem Lord Argelmach'),
(9016, 0, 1226211254, 4, 1293352886, 'Bael''Gar'),
(9017, 4, 1226244022, 4, 1293352886, 'Lord Incendius'),
(9026, 4, 50188, 4, 56364, 'Overmaster Pyron'),
(9034, 0, 1226211254, 0, 1226244022, 'Hate''rel'),
(9035, 0, 1226211254, 0, 1226244022, 'Anger''rel'),
(9036, 0, 1226211254, 0, 1226244022, 'Vile''rel'),
(9037, 0, 1226211254, 0, 1226244022, 'Gloom''rel'),
(9038, 0, 1226211254, 0, 1226244022, 'Seeth''rel'),
(9039, 0, 1226211254, 0, 1226244022, 'Doom''rel'),
(9040, 0, 1226211254, 0, 1226244022, 'Dope''rel'),
(9156, 0, 1226211254, 4, 1226244022, 'Ambassador Flamelash'),
(9938, 0, 1226211254, 4, 1226244022, 'Magmus'),
(10120, 0, 32768, 0, 67403936, 'Vault Warder'),
(10363, 0, 1226211254, 0, 1293320126, 'General Drakkisath'),
(10485, 0, 17204262, 124, 17204262, 'Risen Aberration'),
(10502, 0, 1234599862, 0, 1301708726, 'Lady Illucia Barov'),
(10811, 0, 1234599862, 0, 1301708726, 'Archivist Galford'),
(11082, 0, 16777248, 0, 25167904, 'Stratholme Courier'),
(11352, 0, 2039905974, 0, 2107014838, 'Gurubashi Berserker'),
(11380, 0, 1234599606, 0, 1301708470, 'Jin''do the Hexxer'),
(11469, 0, 16777248, 0, 16810016, 'Eldreth Seether'),
(11470, 0, 16777248, 0, 16810016, 'Eldreth Sorcerer'),
(11472, 0, 16777248, 0, 16810016, 'Eldreth Spirit'),
(11473, 0, 16777248, 0, 16810016, 'Eldreth Spectre'),
(11475, 0, 16777248, 0, 16810016, 'Eldreth Phantasm'),
(11487, 0, 1226211254, 0, 1293320118, 'Magister Kalendris'),
(11490, 0, 1226211254, 0, 1293320118, 'Zevrim Thornhoof'),
(11622, 0, 1234599862, 0, 1234632630, 'Rattlegore'),
(11777, 0, 32768, 8, 32768, 'Shadowshard Rumbler'),
(11778, 0, 32768, 8, 32768, 'Shadowshard Smasher'),
(11781, 0, 32768, 8, 32768, 'Ambershard Crusher'),
(11782, 0, 32768, 8, 32768, 'Ambershard Destroyer'),
(11783, 0, 32768, 8, 32768, 'Theradrim Shardling'),
(11784, 0, 32768, 8, 32768, 'Theradrim Guardian'),
(11983, 4, 1226211006, 4, 1293319870, 'Firemaw'),
(12056, 4, 1292303934, 4, 1292304062, 'Baron Geddon'),
(12203, 0, 1217817766, 0, 1217821862, 'Landslide'),
(12236, 0, 1217817766, 0, 1217821862, 'Lord Vyletongue'),
(12237, 0, 1217850534, 8, 1234627750, 'Meshlok the Harvester'),
(12258, 0, 1217850534, 0, 1217854630, 'Razorlash'),
(12457, 0, 1292271542, 126, 1292271542, 'Blackwing Spellbinder'),
(12459, 0, 1226211254, 0, 1293320118, 'Blackwing Warlock'),
(12460, 0, 1226211262, 0, 1293320126, 'Death Talon Wyrmguard'),
(12461, 0, 1226211254, 0, 1226211262, 'Death Talon Overseer'),
(13021, 0, 1217850534, 0, 1217854630, 'Warpwood Crusher'),
(13145, 0, 2022966272, 0, 2022966304, 'Lieutenant Grummus'),
(13282, 16, 1217850534, 16, 1217854630, 'Noxxion'),
(13596, 0, 1217817766, 0, 1217821862, 'Rotgrip'),
(13601, 0, 1217817766, 0, 1217821862, 'Tinkerer Gizlock'),
(14399, 8, 32768, 72, 32768, 'Arcane Torrent'),
(14400, 8, 32768, 72, 32768, 'Arcane Feedback'),
(14507, 0, 1234599606, 0, 1301708470, 'High Priest Venoxis'),
(14601, 4, 1226211006, 4, 1293319870, 'Ebonroc'),
(14682, 0, 16777376, 0, 25170080, 'Sever'),
(14684, 0, 16810016, 0, 16830496, 'Balzaphon'),
(14686, 0, 16810016, 0, 25202720, 'Lady Falther''ess'),
(14690, 0, 16777248, 0, 92312096, 'Revanchion'),
(14695, 0, 16777248, 0, 83925152, 'Lord Blackwood'),
(14763, 0, 2039905974, 0, 2107014838, 'Dun Baldar South Marshal'),
(14890, 8, 1300398078, 8, 1300430846, 'Taerar'),
(15246, 0, 1226211254, 0, 1293320118, 'Qiraji Mindslayer'),
(15252, 0, 1226211254, 0, 1293320118, 'Qiraji Champion'),
(15275, 0, 1234599614, 108, 1234599614, 'Emperor Vek''nilash'),
(15276, 0, 1234599614, 1, 1234599614, 'Emperor Vek''lor'),
(15335, 0, 2039905974, 0, 2107014838, 'Flesh Hunter'),
(15340, 0, 2039905974, 0, 2107047606, 'Moam'),
(15348, 0, 1234599606, 0, 1301708470, 'Kurinnaxx'),
(15511, 0, 1234599606, 0, 1301708470, 'Lord Kri'),
(15516, 0, 1234595518, 0, 1301704382, 'Battleguard Sartura'),
(15928, 0, 2039906038, 0, 2107014902, 'Thaddius'),
(15929, 0, 2039906038, 0, 2107014902, 'Stalagg'),
(15931, 0, 2039906038, 0, 2107014902, 'Grobbulus'),
(15936, 0, 2039906038, 0, 2039906046, 'Heigan the Unclean'),
(15952, 0, 2039906038, 0, 2107014902, 'Maexxna'),
(15953, 0, 2039906038, 0, 2039906046, 'Grand Widow Faerlina'),
(15974, 0, 2046782964, 0, 2046787060, 'Dread Creeper'),
(15975, 0, 2046782964, 0, 2113895924, 'Carrion Spinner'),
(15977, 0, 2046782964, 0, 2113895924, 'Infectious Skitterer'),
(15978, 0, 2046787062, 0, 2113895926, 'Crypt Reaver'),
(15980, 0, 2046782966, 0, 2046787062, 'Naxxramas Cultist'),
(15981, 0, 2046782966, 0, 2046787574, 'Naxxramas Acolyte'),
(16018, 0, 2044133348, 0, 2111242212, 'Bile Retcher'),
(16020, 0, 2031516704, 0, 2031516836, 'Mad Scientist'),
(16021, 0, 2039905446, 0, 2107014310, 'Living Monstrosity'),
(16022, 0, 2031502368, 0, 2098617508, 'Surgical Assistant'),
(16024, 0, 2031516708, 0, 2031516836, 'Embalming Slime'),
(16036, 0, 2044085282, 0, 2044091558, 'Frenzied Bat'),
(16037, 0, 2044085286, 0, 2044091558, 'Plagued Bat'),
(16056, 0, 2044085282, 0, 2044087334, 'Diseased Maggot'),
(16057, 0, 2044085282, 0, 2044087334, 'Rotting Maggot'),
(16061, 0, 2039906038, 0, 2039906046, 'Instructor Razuvious'),
(16067, 0, 2039891110, 0, 2039897254, 'Skeletal Steed'),
(16146, 0, 2039905446, 0, 2107014310, 'Deathknight'),
(16154, 0, 2013660192, 0, 2014733348, 'Risen Deathknight'),
(16156, 0, 2013660192, 0, 2014727332, 'Dark Touched Warrior'),
(16157, 0, 2013660192, 0, 2013678626, 'Doom Touched Warrior'),
(16158, 0, 2013660192, 0, 2013678758, 'Death Touched Warrior'),
(16163, 0, 2039905446, 0, 2039905454, 'Deathknight Cavalier'),
(16164, 0, 2031502372, 0, 2098650276, 'Shade of Naxxramas'),
(16165, 0, 2039905446, 0, 2107014310, 'Necro Knight'),
(16167, 0, 2031512736, 0, 2031545504, 'Bony Construct'),
(16194, 0, 2039905446, 0, 2039938222, 'Unholy Axe'),
(16215, 0, 2039905446, 0, 2039938214, 'Unholy Staff'),
(16216, 0, 2039905446, 0, 2107047086, 'Unholy Swords'),
(16297, 0, 2044085282, 0, 2044091558, 'Mutated Grub'),
(16368, 0, 2044099750, 0, 2111208614, 'Necropolis Acolyte'),
(16447, 0, 2043036704, 0, 2044087460, 'Plagued Ghoul'),
(16449, 0, 2031502372, 0, 2031535140, 'Spirit of Naxxramas'),
(16451, 0, 2039905446, 0, 2039905454, 'Deathknight Vindicator'),
(16452, 0, 2039905446, 0, 2107014310, 'Necro Knight Guardian'),
(16505, 0, 2046782964, 0, 2046782966, 'Naxxramas Follower'),
(16506, 0, 2046782964, 0, 2046787572, 'Naxxramas Worshipper'),
(16861, 0, 2039905446, 0, 2039905454, 'Death Lord');
DELETE a FROM `everlake_imm_add` a
WHERE NOT EXISTS (SELECT 1 FROM `creature_template` t WHERE t.`entry` = a.`entry` AND t.`CreatureImmunitiesId` = 5000000 + a.`entry`)
   OR NOT EXISTS (SELECT 1 FROM `creature_immunities` i WHERE i.`ID` = 5000000 + a.`entry` AND i.`SchoolMask` = a.`os` AND i.`MechanicsMask` = a.`om`)
   OR EXISTS (SELECT 1 FROM `creature_template` t WHERE t.`CreatureImmunitiesId` = 5000000 + a.`entry` AND t.`entry` <> a.`entry`);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_immunities', 5000000 + a.`entry`, 0, 0, 105, @EVERLAKE_FILE,
       CONCAT('school ', a.`os`, ' -> ', a.`ns`, ', mechanics ', a.`om`, ' -> ', a.`nm`, ' (VMaNGOS)') FROM `everlake_imm_add` a;
UPDATE `creature_immunities` i JOIN `everlake_imm_add` a ON i.`ID` = 5000000 + a.`entry`
SET i.`SchoolMask` = a.`ns`, i.`MechanicsMask` = a.`nm`;
DROP TEMPORARY TABLE `everlake_imm_add`;

COMMIT;
