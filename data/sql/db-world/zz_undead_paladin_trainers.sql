-- mod-undead-paladin: two Forsaken paladin trainers.
--
--   Brother Aldous Greaves, Deathknell: starter list (trainer 6, up to level 6), like the
--     other Deathknell class trainers.
--   Sister Evelyn Marrow, Brill (Gallows' End Tavern): full Horde paladin list (trainer 4).
--
-- Undercity already has one: Champion Cyssa Dawnrose in the Royal Quarter (trainer 4), who
-- trains any paladin.
--
-- The templates are copies of Dannal Stern (Deathknell warrior trainer) and Austil de Mon (Brill
-- warrior trainer), so every column the core has stays valid; only what differs is changed.
-- They use the Blood Elf paladin trainers' dialogue (gossip menu 6647, paladins only).
-- Models: the Undercity warrior trainers Christoph Walker and Angela Curthas, in plate.

SET @ALDOUS := 9101001;
SET @EVELYN := 9101002;

DELETE FROM `creature_template` WHERE `entry` IN (@ALDOUS, @EVELYN);

DROP TEMPORARY TABLE IF EXISTS `tmp_undead_paladin_trainer`;
CREATE TEMPORARY TABLE `tmp_undead_paladin_trainer` SELECT * FROM `creature_template` WHERE `entry` = 2119;
UPDATE `tmp_undead_paladin_trainer` SET `entry` = @ALDOUS, `name` = 'Brother Aldous Greaves', `subname` = 'Paladin Trainer',
    `gossip_menu_id` = 6647, `minlevel` = 5, `maxlevel` = 5, `faction` = 68, `npcflag` = 51, `AIName` = '', `ScriptName` = '';
INSERT INTO `creature_template` SELECT * FROM `tmp_undead_paladin_trainer`;
DROP TEMPORARY TABLE `tmp_undead_paladin_trainer`;

CREATE TEMPORARY TABLE `tmp_undead_paladin_trainer` SELECT * FROM `creature_template` WHERE `entry` = 2131;
UPDATE `tmp_undead_paladin_trainer` SET `entry` = @EVELYN, `name` = 'Sister Evelyn Marrow', `subname` = 'Paladin Trainer',
    `gossip_menu_id` = 6647, `minlevel` = 16, `maxlevel` = 16, `faction` = 68, `npcflag` = 51, `AIName` = '', `ScriptName` = '';
INSERT INTO `creature_template` SELECT * FROM `tmp_undead_paladin_trainer`;
DROP TEMPORARY TABLE `tmp_undead_paladin_trainer`;

DELETE FROM `creature_template_model` WHERE `CreatureID` IN (@ALDOUS, @EVELYN);
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES
(@ALDOUS, 0, 2620, 1, 1, 12340),
(@EVELYN, 0, 2658, 1, 1, 12340);

-- Mace and shield: Mace + Deathguard Buckler, Mace + Kite Shield.
DELETE FROM `creature_equip_template` WHERE `CreatureID` IN (@ALDOUS, @EVELYN);
INSERT INTO `creature_equip_template` (`CreatureID`, `ID`, `ItemID1`, `ItemID2`, `ItemID3`, `VerifiedBuild`) VALUES
(@ALDOUS, 1, 852, 3276, 0, 12340),
(@EVELYN, 1, 852, 2446, 0, 12340);

DELETE FROM `creature_default_trainer` WHERE `CreatureId` IN (@ALDOUS, @EVELYN);
INSERT INTO `creature_default_trainer` (`CreatureId`, `TrainerId`) VALUES
(@ALDOUS, 6),
(@EVELYN, 4);

-- Spawns: next to Dannal Stern in Deathknell, and on the ground floor of the Gallows' End Tavern
-- in Brill, beside Austil de Mon.
DELETE FROM `creature` WHERE `guid` IN (@ALDOUS, @EVELYN);
INSERT INTO `creature` (`guid`, `id1`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) VALUES
(@ALDOUS, @ALDOUS, 0, 0, 0, 1, 1, 1, 1864.4, 1559.8, 94.7, 2.5, 300, 'mod-undead-paladin: Deathknell paladin trainer'),
(@EVELYN, @EVELYN, 0, 0, 0, 1, 1, 1, 2258.5, 241.3, 33.717, 0.5, 300, 'mod-undead-paladin: Brill paladin trainer');
