/*
 * mod-undead-paladin: startup check and the Undead paladin mount look.
 *
 * Everything else (character creation, skills, trainers, class quests) is world database data
 * in data/sql/db-world/. The only code is the mount look: Undead paladins summoning the
 * Thalassian Warhorse or Charger get a skeletal horse / Deathcharger instead. The display is
 * sent by the server, so no client change is needed for it, and Blood Elf paladins keep theirs.
 */

#include <algorithm>

#include "Config.h"
#include "DBCStores.h"
#include "DatabaseEnv.h"
#include "Log.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "SpellScriptLoader.h"

namespace
{
    constexpr char const* MODULE_VERSION = "1.0.2";

    constexpr uint32 SPELL_SUMMON_THALASSIAN_WARHORSE = 34769;
    constexpr uint32 SPELL_SUMMON_THALASSIAN_CHARGER  = 34767;

    struct Config
    {
        bool   mountLook        = true;
        uint32 warhorseDisplay  = 29130; // Black Skeletal Horse
        uint32 chargerDisplay   = 25280; // Acherus Deathcharger
    } config;
}

class UndeadPaladinWorldScript : public WorldScript
{
public:
    UndeadPaladinWorldScript() : WorldScript("UndeadPaladinWorldScript", { WORLDHOOK_ON_AFTER_CONFIG_LOAD, WORLDHOOK_ON_STARTUP }) { }

    void OnAfterConfigLoad(bool /*reload*/) override
    {
        config.mountLook       = sConfigMgr->GetOption<bool>("UndeadPaladin.MountLook.Enable", true);
        config.warhorseDisplay = sConfigMgr->GetOption<uint32>("UndeadPaladin.MountLook.WarhorseDisplayId", 29130);
        config.chargerDisplay  = sConfigMgr->GetOption<uint32>("UndeadPaladin.MountLook.ChargerDisplayId", 25280);
    }

    // One line in the log saying whether the module's world data is in place. Runs after the
    // database updater, so on a first install the module's SQL has already been applied.
    void OnStartup() override
    {
        PlayerInfo const* info = sObjectMgr->GetPlayerInfo(RACE_UNDEAD_PLAYER, CLASS_PALADIN);
        if (!info)
        {
            LOG_ERROR("server.loading", "mod-undead-paladin {}: no playercreateinfo row for Undead Paladin; the module's SQL has not been applied.", MODULE_VERSION);
            return;
        }

        if (!GetSkillRaceClassInfo(SKILL_SWORDS, RACE_UNDEAD_PLAYER, CLASS_PALADIN))
        {
            LOG_ERROR("server.loading", "mod-undead-paladin {}: skillraceclassinfo_dbc override missing; Undead Paladins can't use one-handed swords.", MODULE_VERSION);
            return;
        }

        // mod-individual-progression's SQL for starting action bars and weapon skills deletes every
        // paladin's rows; if it ran again after this module's (it changed upstream), put the Undead
        // Paladin rows back. The core loaded them before this, so they apply from the next restart.
        if (info->action.empty())
        {
            WorldDatabase.Execute("INSERT IGNORE INTO `playercreateinfo_action` (`raceMask`, `classMask`, `button`, `action`, `type`) VALUES "
                "(16, 2, 0, 6603, 0), (16, 2, 1, 21084, 0), (16, 2, 2, 635, 0), (16, 2, 3, 20577, 0), (16, 2, 10, 159, 128), (16, 2, 11, 4604, 128)");
            LOG_WARN("server.loading", "mod-undead-paladin {}: the Undead Paladin starting action bar was missing and has been restored; it applies from the next restart.", MODULE_VERSION);
        }

        auto hasSkill = [info](uint16 skill)
        {
            return std::any_of(info->skills.begin(), info->skills.end(), [skill](PlayerCreateInfoSkill const& s) { return s.SkillId == skill; });
        };

        if (!hasSkill(SKILL_SWORDS) || !hasSkill(SKILL_MACES) || !hasSkill(SKILL_2H_MACES))
        {
            WorldDatabase.Execute("INSERT IGNORE INTO `playercreateinfo_skills` (`raceMask`, `classMask`, `skill`, `rank`, `comment`) VALUES "
                "(16, 2, 43, 0, 'Undead Paladin - Swords'), (16, 2, 54, 0, 'Undead Paladin - Maces'), (16, 2, 160, 0, 'Undead Paladin - Two-Handed Maces')");
            LOG_WARN("server.loading", "mod-undead-paladin {}: the Undead Paladin starting weapon skills were missing and have been restored; they apply from the next restart.", MODULE_VERSION);
        }

        LOG_INFO("server.loading", "mod-undead-paladin {}: Undead Paladins enabled (mount look {}).", MODULE_VERSION, config.mountLook ? "on" : "off");
    }
};

// Bound to Summon Thalassian Warhorse (34769) and Summon Thalassian Charger (34767) in spell_script_names.
class spell_undead_paladin_mount : public AuraScript
{
    PrepareAuraScript(spell_undead_paladin_mount);

    // Runs right after the core has mounted the player on the Thalassian horse.
    void AfterApply(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        if (!config.mountLook)
            return;

        Player* player = GetTarget()->ToPlayer();
        if (!player || player->getRace() != RACE_UNDEAD_PLAYER)
            return;

        uint32 const display = GetId() == SPELL_SUMMON_THALASSIAN_CHARGER ? config.chargerDisplay : config.warhorseDisplay;
        if (!display)
            return;

        // Only replace the Thalassian horse itself, so holiday looks (Brewfest, Winter Veil) still win.
        CreatureTemplate const* mount = sObjectMgr->GetCreatureTemplate(aurEff->GetMiscValue());
        CreatureModel const* model = mount ? ObjectMgr::ChooseDisplayId(mount) : nullptr;
        if (!model || player->GetMountID() != model->CreatureDisplayID)
            return;

        player->SetUInt32Value(UNIT_FIELD_MOUNTDISPLAYID, display);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_undead_paladin_mount::AfterApply, EFFECT_ALL, SPELL_AURA_MOUNTED, AURA_EFFECT_HANDLE_SEND_FOR_CLIENT_MASK);
    }
};

void AddUndeadPaladinScripts()
{
    new UndeadPaladinWorldScript();
    RegisterSpellScript(spell_undead_paladin_mount);
}
