-- mod-undead-paladin: Undead Paladin character creation, skills and spells.
--
-- File names start with zz_ because AzerothCore applies all module SQL in file name order: this
-- way it runs after mod-individual-progression's files (which rewrite starting action bars and
-- outfits) on a fresh database.
--
-- Race and class are masks (Undead = 16, Paladin = 2), as in AzerothCore's playercreateinfo tables
-- since its 2026_12_08_04 update.
--
-- The *_dbc tables override the server's DBC files row by row (same ID = replaced), so no server
-- DBC file has to be swapped. The client gets the same rows from tools/build_client_patch.py.

-- Start in Deathknell, at the same spot as every other Undead class.
DELETE FROM `playercreateinfo` WHERE `raceMask` = 16 AND `classMask` = 2;
INSERT INTO `playercreateinfo` (`raceMask`, `classMask`, `map`, `zone`, `position_x`, `position_y`, `position_z`, `orientation`) VALUES
(16, 2, 0, 85, 1676.71, 1678.31, 121.67, 2.70526);

-- Action bar: Attack, Seal of Righteousness, Holy Light, Cannibalize; water and Forest Mushroom Cap.
DELETE FROM `playercreateinfo_action` WHERE `raceMask` = 16 AND `classMask` = 2;
INSERT INTO `playercreateinfo_action` (`raceMask`, `classMask`, `button`, `action`, `type`) VALUES
(16, 2, 0, 6603, 0),
(16, 2, 1, 21084, 0),
(16, 2, 2, 635, 0),
(16, 2, 3, 20577, 0),
(16, 2, 10, 159, 128),
(16, 2, 11, 4604, 128);

-- Starting weapon skills: Maces and Two-Handed Maces like Human and Dwarf paladins (the kit's
-- Battleworn Hammer is a two-handed mace), plus Swords for the Forsaken. mod-individual-progression
-- gives paladins' starting weapon skills by race and has no Undead entry; without it every paladin
-- already gets these, and the extra rows change nothing.
DELETE FROM `playercreateinfo_skills` WHERE `raceMask` = 16 AND `classMask` = 2;
INSERT INTO `playercreateinfo_skills` (`raceMask`, `classMask`, `skill`, `rank`, `comment`) VALUES
(16, 2, 43, 0, 'Undead Paladin - Swords'),
(16, 2, 54, 0, 'Undead Paladin - Maces'),
(16, 2, 160, 0, 'Undead Paladin - Two-Handed Maces');

-- Starting outfit (male 368, female 369; the client's own rows end at 367): the Human/Dwarf
-- paladin kit (Squire's Shirt, Pants and Boots, Battleworn Hammer, Hearthstone) plus
-- Refreshing Spring Water and the Undead's Forest Mushroom Cap.
DELETE FROM `charstartoutfit_dbc` WHERE `ID` IN (368, 369);
INSERT INTO `charstartoutfit_dbc` (`ID`, `RaceID`, `ClassID`, `SexID`, `OutfitID`, `ItemID_1`, `ItemID_2`, `ItemID_3`, `ItemID_4`, `ItemID_5`, `ItemID_6`, `ItemID_7`, `ItemID_8`, `ItemID_9`, `ItemID_10`, `ItemID_11`, `ItemID_12`, `ItemID_13`, `ItemID_14`, `ItemID_15`, `ItemID_16`, `ItemID_17`, `ItemID_18`, `ItemID_19`, `ItemID_20`, `ItemID_21`, `ItemID_22`, `ItemID_23`, `ItemID_24`, `DisplayItemID_1`, `DisplayItemID_2`, `DisplayItemID_3`, `DisplayItemID_4`, `DisplayItemID_5`, `DisplayItemID_6`, `DisplayItemID_7`, `DisplayItemID_8`, `DisplayItemID_9`, `DisplayItemID_10`, `DisplayItemID_11`, `DisplayItemID_12`, `DisplayItemID_13`, `DisplayItemID_14`, `DisplayItemID_15`, `DisplayItemID_16`, `DisplayItemID_17`, `DisplayItemID_18`, `DisplayItemID_19`, `DisplayItemID_20`, `DisplayItemID_21`, `DisplayItemID_22`, `DisplayItemID_23`, `DisplayItemID_24`, `InventoryType_1`, `InventoryType_2`, `InventoryType_3`, `InventoryType_4`, `InventoryType_5`, `InventoryType_6`, `InventoryType_7`, `InventoryType_8`, `InventoryType_9`, `InventoryType_10`, `InventoryType_11`, `InventoryType_12`, `InventoryType_13`, `InventoryType_14`, `InventoryType_15`, `InventoryType_16`, `InventoryType_17`, `InventoryType_18`, `InventoryType_19`, `InventoryType_20`, `InventoryType_21`, `InventoryType_22`, `InventoryType_23`, `InventoryType_24`) VALUES
(368, 5, 2, 0, 0, 45, 43, 44, 2361, 6948, 159, 4604, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3265, 9938, 9937, 8690, 6418, 18084, 15852, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 8, 7, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(369, 5, 2, 1, 0, 45, 43, 44, 2361, 6948, 159, 4604, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3265, 9938, 9937, 8690, 6418, 18084, 15852, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 8, 7, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

-- One-Handed Swords (skill 43): the paladin row for Blood Elves (886) also covers Undead.
-- Without it the server deletes the skill on login and hides sword training.
-- Every other paladin skill (plate, mail, shields, maces, two-handers, the talent trees) already
-- includes Undead.
DELETE FROM `skillraceclassinfo_dbc` WHERE `ID` = 886;
INSERT INTO `skillraceclassinfo_dbc` (`ID`, `SkillID`, `RaceMask`, `ClassMask`, `Flags`, `MinLevel`, `SkillTierID`, `SkillCostIndex`) VALUES
(886, 43, 528, 2, 128, 0, 0, 0);

-- Horde paladin spells limited to Blood Elves (RaceMask 512 -> 528 = Blood Elf + Undead):
-- Seal of Corruption and its judgement and damage effect, Judgement of Blood, and the
-- Thalassian Warhorse and Charger. Without this trainers don't offer Seal of Corruption.
DELETE FROM `skilllineability_dbc` WHERE `ID` IN (14784, 18308, 18311, 18314, 15252, 15253, 20090, 20092);
INSERT INTO `skilllineability_dbc` (`ID`, `SkillLine`, `Spell`, `RaceMask`, `ClassMask`, `ExcludeRace`, `ExcludeClass`, `MinSkillLineRank`, `SupercededBySpell`, `AcquireMethod`, `TrivialSkillLineRankHigh`, `TrivialSkillLineRankLow`, `CharacterPoints_1`, `CharacterPoints_2`) VALUES
(14784, 184, 31898, 528, 2, 0, 0, 1, 0, 0, 0, 0, 0, 0), -- Judgement of Blood
(18308, 184, 53733, 528, 2, 0, 0, 1, 0, 0, 0, 0, 0, 0), -- Judgement of Corruption
(18311, 184, 53736, 528, 2, 0, 0, 1, 0, 0, 0, 0, 0, 0), -- Seal of Corruption
(18314, 184, 53742, 528, 2, 0, 0, 1, 0, 0, 0, 0, 0, 0), -- Blood Corruption
(15252, 594, 34767, 528, 2, 0, 0, 1, 0, 0, 0, 0, 0, 0), -- Summon Thalassian Charger (Holy)
(15253, 594, 34769, 528, 2, 0, 0, 1, 0, 0, 0, 0, 0, 0), -- Summon Thalassian Warhorse (Holy)
(20090, 777, 34767, 528, 2, 0, 0, 1, 0, 0, 0, 0, 0, 0), -- Summon Thalassian Charger (Mounts)
(20092, 777, 34769, 528, 2, 0, 0, 1, 0, 0, 0, 0, 0, 0); -- Summon Thalassian Warhorse (Mounts)
