-- mod-undead-paladin: the Horde paladin class quests, open to Undead.
--
-- All Horde paladin class quests are Blood Elf only and start in Silvermoon (one Orb of
-- Translocation jump from the Ruins of Lordaeron). Undead are added to exactly these quests;
-- the Sunstrider Isle starting quests and other races' quests are left alone.
--
--   Level 12  Redemption (the only way to learn it): 9677 -> 9678, 9681, 9684, 9685
--   Level 20  The Second Trial, Sense Undead, Blood-Tempered Ranseur: 9690 -> 9686, 9691, 9692, 9707, 9710
--   Level 40  The Thalassian Warhorse: 9712 (offered when mod-individual-progression makes the mount a quest)
--   Level 60  The Thalassian Charger: 9721 -> 9722, 9723, 9725, 9735, 9736, 9737

UPDATE `quest_template` SET `AllowableRaces` = `AllowableRaces` | 16
WHERE `ID` IN (9677, 9678, 9681, 9684, 9685, 9686, 9690, 9691, 9692, 9707, 9710, 9712, 9721, 9722, 9723, 9735, 9736, 9737)
  AND `AllowableRaces` <> 0;

-- Blood Elves are already in Silvermoon; Undead need to be told. The first quest of each step is
-- also offered by Sister Evelyn Marrow (Brill) and Champion Cyssa Dawnrose (Undercity), and sends
-- them to Silvermoon as it does Blood Elves.
SET @EVELYN := 9101002;
SET @CYSSA  := 20406;

DELETE FROM `creature_queststarter` WHERE `id` IN (@EVELYN, @CYSSA) AND `quest` IN (9677, 9690, 9712, 9721);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(@EVELYN, 9677), (@CYSSA, 9677), -- Summons from Knight-Lord Bloodvalor (12)
(@EVELYN, 9690), (@CYSSA, 9690); -- The Second Trial (20)

-- The mount quests only where the mounts are quests, as with mod-individual-progression. In
-- stock AzerothCore the trainer teaches both mounts and nobody offers The Thalassian Warhorse.
INSERT INTO `creature_queststarter` (`id`, `quest`)
SELECT `giver`.`id`, 9712 FROM (SELECT @EVELYN AS `id` UNION ALL SELECT @CYSSA) AS `giver`
WHERE EXISTS (SELECT 1 FROM `creature_queststarter` WHERE `id` = 17717 AND `quest` = 9712); -- The Thalassian Warhorse (40)

INSERT INTO `creature_queststarter` (`id`, `quest`)
SELECT `giver`.`id`, 9721 FROM (SELECT @EVELYN AS `id` UNION ALL SELECT @CYSSA) AS `giver`
WHERE NOT EXISTS (SELECT 1 FROM `trainer_spell` WHERE `TrainerId` = 4 AND `SpellId` = 34767); -- A Summons from Lord Solanar (60)
