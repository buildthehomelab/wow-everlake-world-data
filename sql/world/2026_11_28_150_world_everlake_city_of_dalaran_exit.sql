-- WoW Forever: City of Dalaran (map 2959, levels 28-33): the way out. 2026_11_28_150_world_everlake_city_of_dalaran_exit.sql.
-- Safe to run again.
--
-- A player reported that the dungeon has no working exit. The way in is the core fork's Sewer Grate script (656283 on
-- map 0, classic_go_cod_sewer_grate), which teleports into the sewers; nothing on map 2959 leads back out: no area
-- trigger (server or client: the client's AreaTrigger table has no row on map 2959), no world_safe_locs row and no
-- exit portal. Every other new Forever dungeon (Drowned City, Excavation Site, Ruins of Lordaeron, Krol'dok, Hall of
-- Thanes, Blackmaw Hold, Alcaz Prison, Shaper's Terrace) has a server area trigger for its exit; this one is built the
-- same way as Blackmaw Hold's (2026_11_18_960).
--
-- What is real data and what is a guess:
--  * real: the Sewer Grate's spot and facing on map 0 (388.85, 537.44, 45.85, facing 0.76: open ground lies in front
--    of it, the sewer model behind it), the landing spot inside (the core's CodSewerLanding, 309.8, 384.0, 67.5,
--    facing 3.90), heights from Everlake's own maps and vmaps (ForeverTracker tools/height.py).
--  * INFERRED: the exit trigger 7 yards behind the landing, on the same sewer floor (67.8), so a player who turns
--    round where they arrived walks into it; the spot outside, 5 yards in front of the grate on the terrain (38.27),
--    facing away from it. Replace them when someone records a live run.
--
-- Ids: world_safe_locs 1104148 (after Shaper's Terrace's 1104147); custom area trigger template, properties and spawn
-- 2959 (free: the others are 2974-2977, 2994-2995, 3001-3002 and the fork's).

DELETE FROM `world_safe_locs` WHERE `ID` = 1104148;
INSERT INTO `world_safe_locs` (`ID`,`MapID`,`LocX`,`LocY`,`LocZ`,`Facing`,`Comment`) VALUES
(1104148,0,392.5,540.9,38.27,0.759,'City of Dalaran (dungeon) - exit outside, in front of the Sewer Grate (INFERRED spot)');

-- a server area trigger, a sphere of 2.5 yards, behind the landing spot in the sewers; difficulties 1 and 201, as the
-- dungeon's creatures
DELETE FROM `areatrigger_template` WHERE `IsCustom` = 1 AND `Id` = 2959;
INSERT INTO `areatrigger_template` (`Id`,`IsCustom`,`Flags`,`ActionSetId`,`ActionSetFlags`,`VerifiedBuild`) VALUES
(2959,1,0,0,0,0);
DELETE FROM `areatrigger_template_actions` WHERE `IsCustom` = 1 AND `AreaTriggerId` = 2959;
INSERT INTO `areatrigger_template_actions` (`AreaTriggerId`,`IsCustom`,`ActionType`,`ActionParam`,`TargetType`) VALUES
(2959,1,2,1104148,5);
DELETE FROM `areatrigger_create_properties` WHERE `IsCustom` = 1 AND `Id` = 2959;
INSERT INTO `areatrigger_create_properties` (`Id`,`IsCustom`,`AreaTriggerId`,`IsAreatriggerCustom`,`Shape`,`ShapeData0`,`ShapeData1`) VALUES
(2959,1,2959,1,0,2.5,2.5);
DELETE FROM `areatrigger` WHERE `SpawnId` = 2959;
INSERT INTO `areatrigger` (`SpawnId`,`AreaTriggerCreatePropertiesId`,`IsCustom`,`MapId`,`SpawnDifficulties`,`PosX`,`PosY`,`PosZ`,`Orientation`,`PhaseUseFlags`,`PhaseId`,`PhaseGroup`,`ScriptName`,`Comment`,`VerifiedBuild`) VALUES
(2959,2959,1,2959,'1,201',315.0,388.9,67.81,0,1,0,0,'','City of Dalaran (dungeon) - exit (the sewers, behind the landing spot)',0);
