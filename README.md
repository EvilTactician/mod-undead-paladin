# Undead Paladin 1.0

<div align="center">

![WoW Version](https://img.shields.io/badge/WoW-3.3.5a-orange)
[![Version](https://img.shields.io/badge/Version-1.0.2-green)](https://github.com/EvilTactician/mod-undead-paladin)
[![License](https://img.shields.io/badge/License-MIT-yellow)](LICENSE)

**AzerothCore module (WotLK 3.3.5a) that opens the Paladin class to the Undead, and nothing else. Needs a small client patch, built with the included script.**

</div>

Other "all races, all classes" modules change every race and class and replace the server's DBC files. I only
wanted Forsaken paladins, so this changes only what that needs, through the world database's DBC override
tables. Built for AzerothCore with mod-playerbots and
[mod-individual-progression](https://github.com/Grimfeather/mod-individual-progression), and works without them.

## What you get

- **Character creation**: Undead Paladin on the character screen. Start in Deathknell like every other Undead,
  with the Human/Dwarf paladin kit (two-handed mace), water and a Forest Mushroom Cap; the action bar has
  Seal of Righteousness, Holy Light and Cannibalize.
- **Gear and skills**: all paladin gear already allows Undead. The one paladin skill that didn't, One-Handed
  Swords, now does. Undead paladins start with Maces, Two-Handed Maces and Swords. Seal of Corruption (the Horde seal) is trainable by Undead paladins.
- **Trainers**:
  - **Brother Aldous Greaves**, Deathknell, next to the other class trainers (levels 1–6).
  - **Sister Evelyn Marrow**, Brill, ground floor of the Gallows' End Tavern (everything).
  - **Champion Cyssa Dawnrose**, Undercity Royal Quarter, was already there and trains any paladin.
- **Class quests**: the Blood Elf paladin quests in Silvermoon are open to Undead: Redemption (level 12, the only
  way to learn it), the Second Trial (20), and the Thalassian Warhorse (40) and Charger (60) where mounts are
  quests (mod-individual-progression). Sister Evelyn and Champion Cyssa hand out the first quest of each, so
  Undead are sent to Silvermoon (an Orb of Translocation jump from the Ruins of Lordaeron) the way Blood Elves are.
- **Mounts**: Undead paladins ride a Black Skeletal Horse instead of the Thalassian Warhorse, and the
  Acherus Deathcharger instead of the Thalassian Charger. Blood Elves keep theirs; holiday mount looks still
  apply. Configurable, or off, in `mod_undead_paladin.conf`.

Random playerbots are created from whatever race/class pairs the server allows, so new random bots can be
Undead paladins too. Existing bots don't change.

## Install

Needs an AzerothCore with the `2026_12_08_04` world database update (December 2026), which made the
`playercreateinfo` tables use race and class masks.

1. Put the `mod-undead-paladin` folder in `azerothcore/modules/` (the folder name must stay `mod-undead-paladin`).
2. Rebuild the worldserver. The module's SQL (`data/sql/db-world/`) is applied automatically on startup.
3. Copy `conf/mod_undead_paladin.conf.dist` to your config folder as `mod_undead_paladin.conf`.
4. Build the client patch (below) and put it in every client's `Data/enUS` folder. Without it the Paladin
   button stays greyed out for Undead.

The worldserver log shows on startup:

```
mod-undead-paladin 1.0.2: Undead Paladins enabled (mount look on).
```

## Client patch

`tools/build_client_patch.py` makes `patch-enUS-6.MPQ` with four DBCs: CharBaseInfo, CharStartOutfit,
SkillRaceClassInfo and SkillLineAbility. A patch replaces whole files, so start from the copies your client
uses now: for each file, the highest-numbered patch that has it. In a client with no other patches that is

| File | From |
|---|---|
| `CharBaseInfo.dbc` | `locale-enUS.MPQ` |
| `CharStartOutfit.dbc`, `SkillRaceClassInfo.dbc` | `patch-enUS-2.MPQ` |
| `SkillLineAbility.dbc` | `patch-enUS-3.MPQ`, or your own patch that already changes it |

If another of your patches already changes `SkillLineAbility.dbc` (my
[mod-retail-professions](https://github.com/EvilTactician/wow-mod-retail-professions) patch does), take that
copy, and rebuild this patch whenever that one is rebuilt, or its changes are hidden.

Put the four files in one folder and run, in WSL or Linux with [StormLib](https://github.com/ladislav-zezula/StormLib):

```
STORMLIB=~/StormLib/build/libstorm.so python3 build_client_patch.py --dbc-dir FOLDER --out patch-enUS-6.MPQ
```

Or write the four changed files with `--dbc-out OTHER_FOLDER` and pack them yourself as `DBFilesClient\<name>`
(MPQ Editor: Wrath of the Lich King, Neutral locale). The script checks every row it changes and refuses a file
that doesn't look right; running it again on its own output changes nothing.

**Client mods with their own DBCs.** A patch only wins if it loads last, and patches in `Data/`
load after those in `Data/enUS`. Project Reforged's `patch-P` changes none of these four files, so it
doesn't clash, but a mod in `Data/` that did would hide this patch. If you combine all your modules'
patches into one `Data/` patch that sorts last (`patch-Z`, say), include these four files in it.

## Notes

- All SQL files start with `zz_` so they run after mod-individual-progression's on a fresh database (AzerothCore
  applies module SQL in file name order). If mod-individual-progression later changes its
  `player_starting_skillbars.sql` or `player_starting_weapon_skills.sql`, it runs again and clears every
  paladin's starting action bar or weapon skills, including this module's. The module notices at startup, puts
  the Undead Paladin rows back and logs a warning; they apply from the next restart.
- Server IDs used: creatures and spawns 9101001–9101002, CharStartOutfit rows 368–369.
- `data/sql/uninstall/mod_undead_paladin_uninstall_world.sql` removes everything again (apply it by hand).

## Files

- `src/UndeadPaladin.cpp` — config, startup check, mount look
- `data/sql/db-world/zz_undead_paladin_character.sql` — creation, outfit, skill and spell rows
- `data/sql/db-world/zz_undead_paladin_trainers.sql` — the two trainers
- `data/sql/db-world/zz_undead_paladin_quests.sql` — class quests
- `data/sql/db-world/zz_undead_paladin_spell_scripts.sql` — binds the mount script
- `tools/build_client_patch.py` — the client patch

## Credits

My original work. The StormLib packing in the patch builder is the same as in
[mod-retail-professions](https://github.com/EvilTactician/wow-mod-retail-professions)' gear patch builder.
