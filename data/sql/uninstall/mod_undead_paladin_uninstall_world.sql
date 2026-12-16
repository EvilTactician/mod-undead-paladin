-- mod-undead-paladin: removes everything the module added to the world database.
-- Apply by hand (it is not in db-world, so the server never runs it). Existing Undead Paladin
-- characters stay in the character database but can't log in properly without the module.

DELETE FROM `playercreateinfo` WHERE `raceMask` = 16 AND `classMask` = 2;
DELETE FROM `playercreateinfo_action` WHERE `raceMask` = 16 AND `classMask` = 2;
DELETE FROM `playercreateinfo_skills` WHERE `raceMask` = 16 AND `classMask` = 2;
DELETE FROM `charstartoutfit_dbc` WHERE `ID` IN (368, 369);
DELETE FROM `skillraceclassinfo_dbc` WHERE `ID` = 886;
DELETE FROM `skilllineability_dbc` WHERE `ID` IN (14784, 18308, 18311, 18314, 15252, 15253, 20090, 20092);

DELETE FROM `creature` WHERE `guid` IN (9101001, 9101002);
DELETE FROM `creature_default_trainer` WHERE `CreatureId` IN (9101001, 9101002);
DELETE FROM `creature_equip_template` WHERE `CreatureID` IN (9101001, 9101002);
DELETE FROM `creature_template_model` WHERE `CreatureID` IN (9101001, 9101002);
DELETE FROM `creature_template` WHERE `entry` IN (9101001, 9101002);

DELETE FROM `creature_queststarter` WHERE `id` IN (9101002, 20406) AND `quest` IN (9677, 9690, 9712, 9721);
UPDATE `quest_template` SET `AllowableRaces` = `AllowableRaces` & ~16
WHERE `ID` IN (9677, 9678, 9681, 9684, 9685, 9686, 9690, 9691, 9692, 9707, 9710, 9712, 9721, 9722, 9723, 9735, 9736, 9737)
  AND `AllowableRaces` = 528;

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_undead_paladin_mount';
