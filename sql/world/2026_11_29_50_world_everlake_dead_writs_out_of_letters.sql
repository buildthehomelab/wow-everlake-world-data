-- Craftsman's Writs nobody can hand in: out of the sealed writs.
-- 2026_11_29_50_world_everlake_dead_writs_out_of_letters.sql: written by hand.
--
-- Nine Artisan writ quests have no turn-in on the realm: 94330 Darkrune Gauntlets, 94331 Huge Thorium Battleaxe,
-- 94332 Arcanite Skeleton Key, 94339 Field Repair Bot 74A, 94342 Tranquil Mechanical Yeti, 94344 Gordok Ogre Suit,
-- 94345 Volcanic Breastplate, 94349 Heavy Scorpid Helm, 94357 Cenarion Herb Bag. No source records where they go
-- (2026_11_27_40 says the same, live included): Wowhead Forever's quest pages name no ender and no NPC page lists them,
-- EG Link's quest records hold no turn-in, and the client has no map point for any writ quest (the server sends it).
--
-- 2026_11_27_40 kept them out of the direct world-drop lists, but the sealed writs still gave them: Open Letter 1269675
-- (Sealed Artisan's Writ, 45 writs) and 1247526 (150 writs), so about one Artisan letter in five gave a writ the
-- player could accept and never finish. Their rows go from both letters; every other writ of the group keeps its equal
-- share. When a source records a writ's turn-in, add its ender and put its two rows back (Chance 0, GroupId 1, as the
-- other writs of the letter).
--
-- Only these items' rows of these two letters are removed; a run on a realm that no longer has them changes nothing.

DELETE FROM `spell_loot_template`
WHERE `Entry` IN (1247526, 1269675)
  AND `ItemType` = 0
  AND `Item` IN (264130, 264131, 264132, 264139, 264142, 264144, 264145, 264149, 264157)
  AND NOT EXISTS (SELECT 1 FROM `creature_questender` e WHERE e.`quest` = `Item` - 169800)
  AND NOT EXISTS (SELECT 1 FROM `gameobject_questender` e WHERE e.`quest` = `Item` - 169800);
