local oct = OverclockTools;
local opt = oct.Options;
local constants = oct.Constants;
local util = oct.Utility;

local format, ipairs, tostring = format, ipairs, tostring;

function oct.GetDebugMode(info)
  return oct.db.profile.DebugMode;
end

function oct.SetDebugMode(info, value)
  oct.db.profile.DebugMode = value;
  oct:Print("Debug Mode = " .. tostring(value));
end

function oct.GetVersion(info)
  return oct.db.profile.Version;
end

function oct.SetVersion(info, value)
  oct.db.profile.Version = value;
end

function oct.GetLootLogging()
  return oct.db.profile.LootLogging;
end

function oct.SetLootLogging(info, value)
  oct.db.profile.LootLogging = value;
end

function oct.GetBankItems()
  return oct.db.profile.BankItems;
end

function oct.SetBankItems(info, value)
  oct.db.profile.BankItems = value;
end

function oct.GetTradeSkillRecipes()
  return oct.db.profile.TradeSkillRecipes;
end

function oct.SetTradeSkillRecipes(info, value)
  oct.db.profile.TradeSkillRecipes = value;
end

function oct.GetWeakAurasSaved()
  return oct.db.profile.WeakAurasSaved;
end

function oct.SetWeakAurasSaved(info, value)
  oct.db.profile.WeakAurasSaved = value;
end

function oct.GetAutoMarkerZone(zoneId)
  local v = oct.db.profile.AutoMarkerZones[zoneId];
  if (v == nil) then
    return false;
  end

  return v;
end

function oct.SetAutoMarkerZone(zoneId, value)
  oct.db.profile.AutoMarkerZones[zoneId] = value;
  oct.AutoMarker.ManipulateEvents();
end

function opt.GetAutoMarkerDungeons()
  return oct.db.profile.AutoMarkerDungeons;
end

function opt.SetAutoMarkerDungeons(info, value)
  oct.db.profile.AutoMarkerDungeons = value;
  oct.AutoMarker.ManipulateEvents();
end

function oct.CreateAutoMakerOptions(options)
  for k, zoneId in ipairs(oct.Data.Raids.Order) do
    local name = oct.Data.Raids.Zone[zoneId];
    local desc = format("Enables %s Auto Marking", name);
    options.args.am.args[tostring(zoneId)] = {
      order = k + 1,
      type = "toggle",
      name = name,
      desc = desc,
      get = function() return oct.GetAutoMarkerZone(zoneId) end,
      set = function(info, value) oct.SetAutoMarkerZone(zoneId, value) end,
    }
  end
end

function opt.GetAutoAssistAdvisors()
  return oct.db.profile.AutoAssist.Advisors;
end

function opt.SetAutoAssistAdvisors(info, value)
  oct.db.profile.AutoAssist.Advisors = value;
  oct.Modules.AutoAssist.ManipulateEvents();
end


function opt.GetAutoAssistHealers()
  return oct.db.profile.AutoAssist.Healers;
end

function opt.SetAutoAssistHealers(info, value)
  oct.db.profile.AutoAssist.Healers = value;
  oct.Modules.AutoAssist.ManipulateEvents();
end

function opt.GetAutoAssistTanks()
  return oct.db.profile.AutoAssist.Tanks;
end

function opt.SetAutoAssistTanks(info, value)
  oct.db.profile.AutoAssist.Tanks = value;
  oct.Modules.AutoAssist.ManipulateEvents();
end

function opt.GetAutoAssistOfficers()
  return oct.db.profile.AutoAssist.Officers;
end

function opt.SetAutoAssistOfficers(info, value)
  oct.db.profile.AutoAssist.Officers = value;
  oct.Modules.AutoAssist.ManipulateEvents();
end

function opt.GetAutoLoot()
  return oct.db.profile.AutoLoot.Default;
end

function opt.SetAutoLoot(info, value)
  oct.db.profile.AutoLoot.Default = value;
  oct.Modules.AutoLoot.ManipulateEvents();
end

function opt.GetAutoLootMisc()
  local misc = oct.db.profile.AutoLoot.Misc

  if (not misc) then
    return "nothing";
  end

  return misc;
end

function opt.SetAutoLootMisc(info, value)
  oct.db.profile.AutoLoot.Misc = value;
  oct.Modules.AutoLoot.ManipulateEvents();
end

function opt.GetMoveLootCouncilPromptFrame()
  return oct.db.profile.LootCouncil.PromptFrame.Move;
end

function opt.SetMoveLootCouncilPromptFrame(info, value)
  oct.db.profile.LootCouncil.PromptFrame.Move = value;
  oct.LootCouncil.PromptFrame.BuildPromptContainer();
end


function opt.GetLootCouncilCurrentSessionKey()
  return oct.db.profile.LootCouncil.Logic.CurrentSession[util.GetPlayerName()];
end

function opt.SetLootCouncilCurrentSessionKey(key)
  oct.db.profile.LootCouncil.Logic.CurrentSession[util.GetPlayerName()] = key;
end

function opt.GetLootCouncilPromptFramePoint()
  return oct.db.profile.LootCouncil.PromptFrame.Point;
end

function opt.SetLootCouncilPromptFramePoint(info, value)
  oct.db.profile.LootCouncil.PromptFrame.Point = value;
  oct.LootCouncil.PromptFrame.BuildPromptContainer();
end

function opt.GetLootCouncilPromptFrameScale()
  return oct.db.profile.LootCouncil.PromptFrame.Scale;
end

function opt.SetLootCouncilPromptFrameScale(info, value)
  oct.db.profile.LootCouncil.PromptFrame.Scale = value;
  oct.LootCouncil.PromptFrame.BuildPromptContainer();
end

function opt.DeleteLootCouncilSession(key)
  oct.db.profile.LootCouncil.Logic.Sessions[key] = nil;
end

function opt.GetLootCouncilSessions()
  return oct.db.profile.LootCouncil.Logic.Sessions;
end

function opt.GetLootCouncilSessionByKey(key)
  return oct.db.profile.LootCouncil.Logic.Sessions[key];
end

function opt.SetLootCouncilSession(session)
    oct.db.profile.LootCouncil.Logic.Sessions[session.key] = session;
end

function opt.AddAdvisorLootCouncilOptions()

end

function opt.GetLootLogging()
  return oct.db.profile.LootLogging;
end

function opt.SetLootLogging(info, value)
  oct.db.profile.LootLogging = value;
end

-- Move to OverclockTools.Options