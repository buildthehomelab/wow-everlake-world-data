-- Tameable beasts that teach a pet ability on live but not on the realm.
-- 2026_11_28_109_world_everlake_tame_abilities_on_live.sql: written by hand, not tried in game (2026-11-28).
--
-- A tamed beast keeps the abilities its classic_pet_tame_spell rows list (Pet::LearnTameSpells), and the hunter learns
-- them from it. Checked: every spawned beast Wowhead Forever marks Tameable and whose "teaches-ability" tab lists pet
-- abilities (pet trainers, which list every rank, left out). 311 match the realm already; 35 lack 41 abilities, added here:
--   Forever's own ranks: Savage Rend (Young Jungle Stalker, Young Lashtail Raptor, the Bloodfen raptors, Venomhide
--   Ravasaur), Web (Carrion Recluse, Carrion Lurker, Venom Mist Lurker, Darkfang Venomspitter, Searing Lava Spider,
--   Highland Lurker), Tendon Rip (Galak Packhound, Blisterpaw Hyena), Dismember (Young Sawtooth Crocolisk), Sonic Blast
--   (Plaguebat, Blind Screecher), Swipe (Ursius, the Hyjal bears, Head Scratcher), Mine! (Carrodin, Hyjal Owl, Marsh
--   Owl), Dust Cloud (Moonstrider) and Trickster's Dance (Rustleaf Fox);
--   Classic ranks: Claw 8 (Ursius), Bite 4/5/7/8, Furious Howl 1 and 4 (Gorefang, Ghostfang Alpha, Old Rusthowl), Shell
--   Shield (Child of Tortolla), Demoralizing Screech 2 (Gharrik), Dash 2 and Prowl 2 (Nightsaber Guardian, Ombassa),
--   Cower 4 (the Wildplains striders).
-- Every spell is in the client's SpellName.db2. Rows the realm already has are kept; every added row is recorded in
-- everlake_import_rows. Never edit this file once it is deployed: a later fix is a new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_28_109_world_everlake_tame_abilities_on_live.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_tame`;
CREATE TEMPORARY TABLE `everlake_tame` (`creature` INT UNSIGNED NOT NULL, `spell` INT UNSIGNED NOT NULL, PRIMARY KEY (`creature`, `spell`));
INSERT INTO `everlake_tame` (`creature`, `spell`) VALUES
(854, 1265067),
(856, 1265066),
(949, 1265878),
(1084, 1264927),
(1821, 1265881),
(1822, 1265881),
(4250, 1265039),
(4352, 1265067),
(4355, 1265067),
(4414, 1265880),
(5426, 1265040),
(5858, 1265881),
(6508, 1265069),
(8600, 1264481),
(10806, 3009),
(10806, 1264502),
(12431, 24604),
(211965, 1265055),
(213795, 24577),
(244525, 1264501),
(244530, 1264501),
(249053, 1265058),
(249224, 17260),
(249224, 26064),
(249225, 17261),
(249225, 24597),
(249474, 1310612),
(249493, 23109),
(249493, 24452),
(251199, 1264502),
(255174, 1264481),
(258522, 17258),
(259054, 1755),
(259055, 1755),
(260804, 17257),
(260804, 1265878),
(263315, 23109),
(263935, 17261),
(263935, 24597),
(272389, 1265056),
(272391, 1265903);
DELETE x FROM `everlake_tame` x
WHERE EXISTS (SELECT 1 FROM `classic_pet_tame_spell` s WHERE s.`CreatureEntry` = x.`creature` AND s.`SpellId` = x.`spell`);

INSERT INTO `classic_pet_tame_spell` (`CreatureEntry`, `SpellId`) SELECT x.`creature`, x.`spell` FROM `everlake_tame` x;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'classic_pet_tame_spell', x.`creature`, x.`spell`, 0, 0, @EVERLAKE_FILE, 'Wowhead Forever teaches-ability tab' FROM `everlake_tame` x;
DROP TEMPORARY TABLE `everlake_tame`;

COMMIT;
