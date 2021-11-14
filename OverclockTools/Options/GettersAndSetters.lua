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