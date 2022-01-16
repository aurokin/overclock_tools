local oct = OverclockTools;
local constants = oct.Constants;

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

function oct.Options.GetAutoMarkerDungeons()
  return oct.db.profile.AutoMarkerDungeons;
end

function oct.Options.SetAutoMarkerDungeons(info, value)
  oct.db.profile.AutoMarkerDungeons = value;
  oct.AutoMarker.ManipulateEvents();
end

function oct.CreateAutoMakerOptions(options)
  for k, zoneId in ipairs(oct.Data.Raids.Order) do
    local name = oct.Data.Raids.Zone[zoneId];
    local desc = string.format("Enables %s Auto Marking", name);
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

function oct.Options.GetAutoAssistAdvisors()
  return oct.db.profile.AutoAssist.Advisors;
end

function oct.Options.SetAutoAssistAdvisors(info, value)
  oct.db.profile.AutoAssist.Advisors = value;
  oct.Modules.AutoAssist.ManipulateEvents();
end


function oct.Options.GetAutoAssistHealers()
  return oct.db.profile.AutoAssist.Healers;
end

function oct.Options.SetAutoAssistHealers(info, value)
  oct.db.profile.AutoAssist.Healers = value;
  oct.Modules.AutoAssist.ManipulateEvents();
end

function oct.Options.GetAutoAssistTanks()
  return oct.db.profile.AutoAssist.Tanks;
end

function oct.Options.SetAutoAssistTanks(info, value)
  oct.db.profile.AutoAssist.Tanks = value;
  oct.Modules.AutoAssist.ManipulateEvents();
end

function oct.Options.GetAutoAssistOfficers()
  return oct.db.profile.AutoAssist.Officers;
end

function oct.Options.SetAutoAssistOfficers(info, value)
  oct.db.profile.AutoAssist.Officers = value;
  oct.Modules.AutoAssist.ManipulateEvents();
end

function oct.Options.GetAutoLoot()
  return oct.db.profile.AutoLoot.Default;
end

function oct.Options.SetAutoLoot(info, value)
  oct.db.profile.AutoLoot.Default = value;
  oct.Modules.AutoLoot.ManipulateEvents();
end

function oct.Options.GetAutoLootMisc()
  local misc = oct.db.profile.AutoLoot.Misc

  if (not misc) then
    return "nothing";
  end

  return misc;
end

function oct.Options.SetAutoLootMisc(info, value)
  oct.db.profile.AutoLoot.Misc = value;
  oct.Modules.AutoLoot.ManipulateEvents();
end

-- Move to OverclockTools.Options