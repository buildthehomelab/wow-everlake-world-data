-- Tameable beasts that swing at 2.0 seconds on the realm but faster or slower on live.
-- 2026_11_28_121_world_everlake_beast_attack_speed_on_live.sql: written by hand, not tried in game (2026-11-28).
--
-- Wowhead Forever shows "Attack Speed" for tameable beasts. Checked: every spawned creature that has one (575) against its
-- BaseAttackTime: 549 match. The 26 that do not are mostly Forever's own beasts left at the default 2000 ms. The realm's
-- other beasts keep their live speed in both places: BaseAttackTime (the wild beast's swing) and a Faster or Slower
-- Attack passive in classic_pet_tame_spell (what a tamed one keeps, Pet::SyncTameAttackSpeed): 31 of the 36 Faster Attack
-- III beasts swing at 1500 ms, 23 of the 26 Faster Attack V ones at 1300.
--   a) BaseAttackTime to live's speed, 26 beasts: 1.3 (Gorefang, Ghostfang Alpha, Ornery Galestrider, Fernfeather, the
--      Wildplains Patriarch and Huntress, Old Rusthowl, Shal'ma), 1.4 (Prideclaw), 1.5 (Giggler, Nightsaber Guardian, the
--      Galestriders, Vulgara the Insatiable, Slydris, Broodmother Valraxx, Coldrasp), 1.6 (Mystmane, Ombassa), 2.2 (Hyjal
--      Bear), 2.5 (the Urserae, Urs'anah, Matriarch Bristlefur), and Gharrik 1.3 -> 2.0.
--   b) The passive for a tamed one, for the 8 that lack it: Faster Attack V (1263107, 1.3 s) for Gorefang, Ghostfang Alpha,
--      the Wildplains Patriarch and Huntress and Old Rusthowl; Faster Attack III (1263102, 1.5 s) for the Nightsaber
--      Guardian and Broodmother Valraxx; Faster Attack II (1263100, 1.6 s) for Ombassa. The Hyjal Bear's 2.2 s has no rank.
-- Rows change only while BaseAttackTime is still what this file expects; a passive goes in only while the beast has no
-- attack-speed passive. Every change is recorded in everlake_import_rows. Never edit this file once it is deployed: a later
-- fix is a new file. Running it again changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_28_121_world_everlake_beast_attack_speed_on_live.sql';

START TRANSACTION;

-- a) creature, BaseAttackTime now, live's
DROP TEMPORARY TABLE IF EXISTS `everlake_bat`;
CREATE TEMPORARY TABLE `everlake_bat` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `old` INT UNSIGNED NOT NULL, `new` INT UNSIGNED NOT NULL);
INSERT INTO `everlake_bat` (`entry`, `old`, `new`) VALUES
(12431, 2000, 1300), (14228, 2000, 1500), (213795, 1300, 2000), (244525, 2000, 2200), (249225, 2000, 1300),
(249493, 2000, 1500), (250926, 2000, 2500), (250928, 2000, 2500), (250937, 2000, 2500), (251115, 2000, 2500),
(251245, 2000, 1400), (251661, 2000, 1500), (251707, 2000, 1300), (254589, 2000, 1500), (255887, 2000, 1500),
(256492, 2000, 1300), (259054, 2000, 1300), (259055, 2000, 1300), (259388, 2000, 1600), (262523, 2000, 1500),
(263315, 2000, 1600), (263935, 2000, 1300), (264082, 2000, 1500), (274300, 2000, 1500), (276189, 2000, 2500),
(276198, 2000, 1300);
DELETE b FROM `everlake_bat` b
WHERE NOT EXISTS (SELECT 1 FROM `creature_template` t WHERE t.`entry` = b.`entry` AND t.`BaseAttackTime` = b.`old`);
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_template', b.`entry`, 0, 0, 121, @EVERLAKE_FILE, CONCAT('BaseAttackTime ', b.`old`, ' -> ', b.`new`, ' (Wowhead Forever attack speed)')
FROM `everlake_bat` b;
UPDATE `creature_template` t JOIN `everlake_bat` b ON b.`entry` = t.`entry` SET t.`BaseAttackTime` = b.`new`;
DROP TEMPORARY TABLE `everlake_bat`;

-- b) the attack-speed passive a tamed one keeps
DROP TEMPORARY TABLE IF EXISTS `everlake_bap`;
CREATE TEMPORARY TABLE `everlake_bap` (`creature` INT UNSIGNED NOT NULL PRIMARY KEY, `spell` INT UNSIGNED NOT NULL);
INSERT INTO `everlake_bap` (`creature`, `spell`) VALUES
(12431, 1263107), (249225, 1263107), (249493, 1263102), (259054, 1263107), (259055, 1263107), (263315, 1263100),
(263935, 1263107), (264082, 1263102);
DELETE p FROM `everlake_bap` p
WHERE NOT EXISTS (SELECT 1 FROM `creature_template` t WHERE t.`entry` = p.`creature`)
   OR EXISTS (SELECT 1 FROM `classic_pet_tame_spell` s WHERE s.`CreatureEntry` = p.`creature`
              AND s.`SpellId` IN (1263099, 1263100, 1263102, 1263104, 1263107, 1263109, 1263110, 1263111, 1263113, 1263114));
INSERT INTO `classic_pet_tame_spell` (`CreatureEntry`, `SpellId`) SELECT p.`creature`, p.`spell` FROM `everlake_bap` p;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'classic_pet_tame_spell', p.`creature`, p.`spell`, 0, 0, @EVERLAKE_FILE, 'attack-speed passive for live''s attack speed (Wowhead Forever)'
FROM `everlake_bap` p;
DROP TEMPORARY TABLE `everlake_bap`;

COMMIT;
