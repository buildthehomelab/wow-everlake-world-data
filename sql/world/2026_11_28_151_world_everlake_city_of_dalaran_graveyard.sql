-- WoW Forever: City of Dalaran (map 2959): where ghosts go. 2026_11_28_151_world_everlake_city_of_dalaran_graveyard.sql.
-- Safe to run again.
--
-- The dungeon had no graveyard_zone row, so a player who died inside was sent to the server's default graveyard and
-- the worldserver logged "graveyard_zone incomplete". The dungeon is entered through the Sewer Grate in the ruins of
-- old Dalaran, in Alterac Mountains, so it uses Alterac Mountains' own graveyards and team split: Horde to Tarren Mill
-- (98), Alliance to Southshore (149), with the same team conditions (67 Horde, 469 Alliance).
--
-- Zones: the client's Map row for 2959 names AreaTable 16544 as the map's area (as 16550 for The Drowned City and
-- 16554 for Blackmaw Hold, which have graveyard rows). The realm's map files for 2959 also mark areas 16558 (a child
-- of 16544), 16560 and 16562 (both without a parent in the client's AreaTable, so the core takes each as its own zone),
-- so 16560 and 16562 get the same rows. INFERRED: which graveyard live uses (no record of a death inside).

DELETE FROM `graveyard_zone` WHERE `GhostZone` IN (16544,16560,16562) AND `ID` IN (98,149);
INSERT INTO `graveyard_zone` (`ID`,`GhostZone`,`Comment`) VALUES
(98,16544,'City of Dalaran (dungeon) - Hillsbrad Foothills, Tarren Mill'),
(149,16544,'City of Dalaran (dungeon) - Hillsbrad Foothills, Southshore'),
(98,16560,'City of Dalaran (dungeon, area 16560) - Hillsbrad Foothills, Tarren Mill'),
(149,16560,'City of Dalaran (dungeon, area 16560) - Hillsbrad Foothills, Southshore'),
(98,16562,'City of Dalaran (dungeon, area 16562) - Hillsbrad Foothills, Tarren Mill'),
(149,16562,'City of Dalaran (dungeon, area 16562) - Hillsbrad Foothills, Southshore');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 27 AND `SourceGroup` IN (16544,16560,16562) AND `SourceEntry` IN (98,149);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`ConditionStringValue1`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(27,16544,98,0,0,6,0,67,0,0,'',0,0,0,'','Graveyard 98 (City of Dalaran) - Horde only'),
(27,16544,149,0,0,6,0,469,0,0,'',0,0,0,'','Graveyard 149 (City of Dalaran) - Alliance only'),
(27,16560,98,0,0,6,0,67,0,0,'',0,0,0,'','Graveyard 98 (City of Dalaran, area 16560) - Horde only'),
(27,16560,149,0,0,6,0,469,0,0,'',0,0,0,'','Graveyard 149 (City of Dalaran, area 16560) - Alliance only'),
(27,16562,98,0,0,6,0,67,0,0,'',0,0,0,'','Graveyard 98 (City of Dalaran, area 16562) - Horde only'),
(27,16562,149,0,0,6,0,469,0,0,'',0,0,0,'','Graveyard 149 (City of Dalaran, area 16562) - Alliance only');
