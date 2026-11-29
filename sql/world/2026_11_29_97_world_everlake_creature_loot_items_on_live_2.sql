-- Creatures whose loot table lacks an item they drop often on live: second pass.
-- 2026_11_29_97_world_everlake_creature_loot_items_on_live_2.sql: written by hand, not tried in game (2026-11-29).
--
-- Rechecked after 2026_11_28_106 with the same rule: every spawned creature (9,708) against Wowhead Forever's drop tabs.
-- An item counts as missing when live drops it in at least 10% of 50 or more kills and the realm's table cannot give it,
-- directly or through its reference tables. That leaves 182 items on 128 creatures:
--   - 107 are leather (Light, Medium, Heavy, Thick, Rugged and the like): Wowhead counts it from skinning.
--   - 15 pass Icy Veins (30 or more kills, the item at no less than 40% of Wowhead's rate). Their Wowhead pages were
--     crawled after 2026_11_28_106 ran. 12 go in, on 4 creatures: the small pouches (Small Red Pouch 805, Small Blue
--     Pouch 828, Small Black Pouch 5571, Small Green Pouch 5572) on Hammerspine 1119, Nightscreech 276101 and
--     Thornstarter Igleg 276108, and Demonic Rune 12662 on Pimgib 14349. Hammerspine's Small Black Pouch drops in 6% of
--     kills, under the 10% bar, so it stays out.
--   - 4 fail Icy Veins, where it drops them in 0% to 3% of thousands of kills: Gatekeeper Kordurus's Linen Cloth,
--     Warlord Kolkanis's and Geolord Mottle's armor, and the Redridge Prisoner's Linen Cloth.
--   - Left out as in 2026_11_28_60 and 2026_11_28_106: Dope'rel 9040 (his loot comes from the Seven's chest) and
--     Sentinel's Lamellar Legguards 22753 on Alterac Valley's officers. Also left out: the rest, which Wowhead alone shows
--     from 50 to 99 kills (Cho'Rush the Observer, Kuroma, Kamuro, Ghostfang Alpha and others) or which are quest items.
-- Rows as the realm's own: GroupId 0, chance = drops / kills, stack sizes as Wowhead shows. A row goes in only while the
-- creature still uses that loot table, no other creature uses it, and the item is not in it yet. Every added row is
-- recorded in everlake_import_rows. Never edit this file once it is deployed: a later fix is a new file. Running it again
-- changes nothing.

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
SET @EVERLAKE_FILE := '2026_11_29_97_world_everlake_creature_loot_items_on_live_2.sql';

START TRANSACTION;

DROP TEMPORARY TABLE IF EXISTS `everlake_li`;
CREATE TEMPORARY TABLE `everlake_li` (`creature` INT UNSIGNED NOT NULL, `loot` INT UNSIGNED NOT NULL, `item` INT UNSIGNED NOT NULL,
  `chance` FLOAT NOT NULL, `mn` TINYINT UNSIGNED NOT NULL, `mx` TINYINT UNSIGNED NOT NULL, `note` VARCHAR(120) NOT NULL,
  PRIMARY KEY (`creature`, `item`));
INSERT INTO `everlake_li` (`creature`, `loot`, `item`, `chance`, `mn`, `mx`, `note`) VALUES
(1119,1119,805,16.216,1,1,'Wowhead Forever 24/148, Icy Veins 11.4%'),
(1119,1119,828,13.514,1,1,'Wowhead Forever 20/148, Icy Veins 13.9%'),
(1119,1119,5572,12.838,1,1,'Wowhead Forever 19/148, Icy Veins 11.4%'),
(14349,14349,12662,22.642,1,1,'Wowhead Forever 12/53, Icy Veins 32.1%'),
(276101,276101,805,23.404,1,1,'Wowhead Forever 22/94, Icy Veins 21.1%'),
(276101,276101,828,20.213,1,1,'Wowhead Forever 19/94, Icy Veins 26.8%'),
(276101,276101,5571,19.149,1,1,'Wowhead Forever 18/94, Icy Veins 19.7%'),
(276101,276101,5572,15.957,1,1,'Wowhead Forever 15/94, Icy Veins 15.5%'),
(276108,276108,805,10.000,1,1,'Wowhead Forever 9/90, Icy Veins 15.3%'),
(276108,276108,828,24.444,1,1,'Wowhead Forever 22/90, Icy Veins 16.7%'),
(276108,276108,5571,20.000,1,1,'Wowhead Forever 18/90, Icy Veins 25%'),
(276108,276108,5572,18.889,1,1,'Wowhead Forever 17/90, Icy Veins 16.7%');

-- only while the creature still uses that table, no other creature uses it, and the item is not in it yet
DELETE l FROM `everlake_li` l
WHERE NOT EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`Entry` = l.`creature` AND d.`DifficultyID` = 0 AND d.`LootID` = l.`loot`)
   OR EXISTS (SELECT 1 FROM `creature_template_difficulty` d WHERE d.`LootID` = l.`loot` AND d.`Entry` <> l.`creature`)
   OR EXISTS (SELECT 1 FROM `creature_loot_template` c WHERE c.`Entry` = l.`loot` AND c.`ItemType` = 0 AND c.`Item` = l.`item`);

INSERT INTO `creature_loot_template` (`Entry`, `ItemType`, `Item`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`)
SELECT l.`loot`, 0, l.`item`, l.`chance`, 0, 1, 0, l.`mn`, l.`mx`, LEFT(l.`note`, 100) FROM `everlake_li` l;
INSERT IGNORE INTO `everlake_import_rows` (`tbl`, `k1`, `k2`, `k3`, `k4`, `file`, `note`)
SELECT 'creature_loot_template', l.`loot`, 0, l.`item`, 0, @EVERLAKE_FILE, l.`note` FROM `everlake_li` l;
DROP TEMPORARY TABLE `everlake_li`;

COMMIT;
