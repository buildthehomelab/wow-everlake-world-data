-- Riverglades: two previous-quest locks that cut off a chain, taken off.
-- 2026_12_06_10_world_everlake_riverglades_quest_locks.sql: written by hand from the PTR world as the tracker read it on 2026-12-06.
--
-- A player reported that the Riverglades quest flow breaks. Both locks below came in on 2026-11-29 with the core fork's
-- 2026_11_29_61 (Karrz 0.1.40 world gaps), copied from Karrz's 2026_11_25_40, which made each quest require the one
-- listed before it in the Icy Veins quest chain. A chain list shows the order players usually do the quests in.
-- It does not show which quest the server must require, so these two locks block quests that should stay open.
-- Before 11-29 neither quest had a previous quest.
--
-- Saving Marshal Ryan (94887, Demar Brant 257558 in Farholde Keep) required Field Marshal's Log (94885). Nobody gives
-- that quest. It starts only from the Field Marshal's Log item (266427), which five creatures drop at 0.03% to 1.48%.
-- A player who never loots the log cannot get Saving Marshal Ryan, so Dying Wish (94892) and Delivering Closure
-- (94893) are closed to them too. The log quest stays as it is: whoever finds the log can still hand it in.
--
-- Smuggler's Paradise (95288, Friz Frazzlespark 255897 in Powderfuse Port, open to every race) required A Few Furs for
-- Friz (94928), which only the Alliance can take. The Horde reach Friz through The Goblin Trader (93976) instead. With
-- the lock, no Horde character could start Powderfuse Port's smuggler chain: Smuggler's Paradise, Smuggler's Special
-- (95293), Smuggler's Bargain (95294), both Shipping and Handling quests (95296, 95383), Coming to Collect (95312),
-- Tazzik's Dues (95321) and Consolation Prize (95472).
--
-- The rest of the zone's 66 previous-quest locks were checked the same way: each previous quest has a giver and is open
-- to every race the next quest is open to.
-- Each change applies only while the row still holds the lock. Running it again changes nothing. Not checked in game.

UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 94887 AND `PrevQuestID` = 94885;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 95288 AND `PrevQuestID` = 94928;
