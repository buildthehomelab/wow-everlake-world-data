-- Imported quest givers that nobody could talk to.
-- 2026_12_02_10_world_everlake_quest_giver_spawn_flags.sql: written by hand, not tried in game (2026-12-02).
--
-- The NPC imports wrote `npcflag` 0 and `unit_flags` 0 on their spawns. A spawn's value that is not NULL replaces the
-- template's, so 93 spawns of 63 NPCs, each with quests to give or take, were no quest givers (or vendors) in the world,
-- and five of them lost the immunity to attack their template has. NULL makes the spawn use the template's flags.
-- A spawn changes only while its value is the import's 0 and its template has the flags.
-- Never edit this file once it is deployed: a later fix is a new file. Running it again changes nothing.

UPDATE `creature` c JOIN `creature_template` t ON t.`entry` = c.`id`
SET c.`npcflag` = NULL
WHERE c.`guid` BETWEEN 920000000 AND 920999999 AND c.`npcflag` = 0 AND (t.`npcflag` & 2) <> 0 AND c.`id` IN (
  219, 205153, 214529, 217300, 217412, 218229, 218230, 221269, 221587, 222478, 222856, 222857,
  228216, 235906, 235909, 236573, 236770, 237007, 239831, 244425, 247449, 249853, 249855, 253097,
  253527, 254357, 254644, 254674, 254770, 254775, 255009, 255038, 255191, 255305, 255678, 256626,
  256627, 256629, 256646, 256650, 256660, 258048, 260271, 260383, 260390, 260391, 260661, 262024,
  262041, 262072, 262294, 262379, 263316, 265375, 266593, 266847, 268606, 268992, 270438, 270723,
  270727, 270919, 278305);

-- Captain Aransas, Nami, two Veterans of the Third War and Ugbert
UPDATE `creature` c JOIN `creature_template` t ON t.`entry` = c.`id`
SET c.`unit_flags` = NULL
WHERE c.`guid` BETWEEN 920000000 AND 920999999 AND c.`unit_flags` = 0 AND t.`unit_flags` <> 0
  AND c.`id` IN (218229, 228216, 255191, 255305, 270919);

-- Furze (235909, Timbermaw Hold): "can no longer be engaged in combat" (Blizzard's hotfixes of 1 December 2026). Immune to
-- players and NPCs (0x100 | 0x200), as friendly quest NPCs such as Ugbert are.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 768 WHERE `entry` = 235909 AND (`unit_flags` & 768) <> 768;
UPDATE `creature` SET `unit_flags` = NULL WHERE `id` = 235909 AND `guid` BETWEEN 920000000 AND 920999999 AND `unit_flags` = 0;
