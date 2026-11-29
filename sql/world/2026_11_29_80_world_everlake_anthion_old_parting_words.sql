-- Anthion Harmon (16016) stops offering the thirteen old "Anthion's Parting Words" (8951, 8953, 8954, 8956-8959,
-- 9016-9020, 9022) that 2026_11_28_100 gave him.
-- 2026_11_29_80_world_everlake_anthion_old_parting_words.sql: written by hand (2026-11-29).
--
-- 2026_11_28_100 read Anthion as their giver from Wowhead Forever's quest pages, but those pages inherit the Classic
-- giver: live replaced the old Mokvar (16012) and Deliana (16013), who take these quests, with its own Mokvar (230317) and
-- Deliana (230319), and they take only live's copies of the chain, 84179-84194, which Anthion already gives. The old
-- Mokvar and Deliana stand nowhere on the realm, so every one of the thirteen could be accepted and never handed in, next
-- to the working copy of the same name. Before 2026_11_28_100 nobody gave them, and the tracker counted them as not given
-- on WoW: Forever (ft.rules: only givers live replaced take them).
--
-- Only rows 2026_11_28_100 added go (each is in everlake_import_rows), with their ledger rows. Running it again changes
-- nothing. Never edit this file once it is deployed: a later fix is a new file.

START TRANSACTION;

DELETE s FROM `creature_queststarter` s
JOIN `everlake_import_rows` r ON r.`tbl` = 'creature_queststarter' AND r.`k1` = s.`id` AND r.`k2` = s.`quest` AND r.`k3` = 0 AND r.`k4` = 0
WHERE s.`id` = 16016 AND s.`quest` IN (8951, 8953, 8954, 8956, 8957, 8958, 8959, 9016, 9017, 9018, 9019, 9020, 9022)
  AND NOT EXISTS (SELECT 1 FROM `creature` c WHERE c.`id` IN (16012, 16013));

DELETE r FROM `everlake_import_rows` r
WHERE r.`tbl` = 'creature_queststarter' AND r.`k1` = 16016
  AND r.`k2` IN (8951, 8953, 8954, 8956, 8957, 8958, 8959, 9016, 9017, 9018, 9019, 9020, 9022)
  AND NOT EXISTS (SELECT 1 FROM `creature_queststarter` s WHERE s.`id` = r.`k1` AND s.`quest` = r.`k2`);

COMMIT;
