-- mod-undead-paladin: Undead paladin mount look (see UndeadPaladin.MountLook in the .conf).
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_undead_paladin_mount';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(34769, 'spell_undead_paladin_mount'), -- Summon Thalassian Warhorse
(34767, 'spell_undead_paladin_mount'); -- Summon Thalassian Charger
