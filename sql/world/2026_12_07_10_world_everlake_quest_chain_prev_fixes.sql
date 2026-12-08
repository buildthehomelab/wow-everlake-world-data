-- Six previous-quest gates that differ from live Forever, set as Wowhead's quest pages state them.
-- 2026_12_07_10_world_everlake_quest_chain_prev_fixes.sql: written by hand from the tracker's quest chain check
-- (ft_quest_chain_checks) of 2026-12-07, each value checked against its Wowhead page and the players' comments on it.
--
-- The Night Elf class letters (Simple Sigil 3116, Etched Sigil 3117, Encrypted Sigil 3118, Hallowed Sigil 3119) come from
-- Conservator Ilthalaine (2079). Live Forever offers them after the second The Balance of Nature (457), which the same
-- NPC gives, not after the first (456). No comment says otherwise.
--
-- Testing for Impurities - Un'Goro Crater (4561) and Testing for Corruption - Felwood (4661) are the repeatable quests
-- of Chemist Fuely's testing equipment. Live Forever offers each only while its Fuely quest is in the log: ... and a
-- Batch of Ooze (4294) and A Sample of Slime... (4293), whose pages say they unlock them on accept. Below 0: the
-- quest must be in the log, not done. The server had no gate, so anyone could test samples.
--
-- Two other fixes the tracker's Wowhead card wrote on the PTR are put back. Wowhead says Hallowed Scroll (3097)
-- requires A New Plague (369), but a comment says it does not, and 369 is a level 6 quest from another NPC: back to
-- The Mindless Ones (364). Milly Osworth (3903) is already gated through Wolves Across the Border (33) and Brotherhood
-- of Thieves (18), whose NextQuestID opens it once both are done (ExclusiveGroup -18): a PrevQuestID of 33 alone would
-- add nothing, back to none. On a world built from these files they already hold those values.
--
-- Each change applies only while the row still holds the old value. Running it again changes nothing. Not checked in game.

UPDATE `quest_template_addon` SET `PrevQuestID` = 457 WHERE `ID` IN (3116, 3117, 3118, 3119) AND `PrevQuestID` = 456;
UPDATE `quest_template_addon` SET `PrevQuestID` = -4294 WHERE `ID` = 4561 AND `PrevQuestID` = 0;
UPDATE `quest_template_addon` SET `PrevQuestID` = -4293 WHERE `ID` = 4661 AND `PrevQuestID` = 0;
UPDATE `quest_template_addon` SET `PrevQuestID` = 364 WHERE `ID` = 3097 AND `PrevQuestID` = 369;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 3903 AND `PrevQuestID` = 33;
