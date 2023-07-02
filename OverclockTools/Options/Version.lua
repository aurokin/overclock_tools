local oct = OverclockTools;
local constants = oct.Constants;
local utility = oct.Utility;
local version = constants.Version;

local format = format;

function oct.VersionCheck()
  local lastVersion = oct.GetVersion(nil);
  utility.DebugPrint("Last Version: " .. lastVersion);
  utility.DebugPrint("Current Version: " .. version);
  if (lastVersion == nil or lastVersion == 0) then
    -- First Time Run
    oct.VersionFirstRun();
  elseif (lastVersion < version) then
    oct:Print("Welcome To v" .. constants.VersionName);
    oct:Print("Check The Changelog For Information About The Update!");
    oct.VersionProcessUpdate(lastVersion, version)
  end
  oct.SetVersion(nil, version);

  local loaded = oct.AddOnIsFullyLoaded();
  local loadedStr = "No";
  if (loaded) then 
    loadedStr = "Yes"; 
  end
  oct.WeakAuras.RegisterWA("OCT_ADDON", "OverclockTools", constants.Version, format("%s - %s", constants.VersionName, loadedStr));
end

function oct.VersionFirstRun()
  utility.DebugPrint("First Run");
end

function oct.AddOnIsFullyLoaded() 
  -- Update this anytime a file is added
  if (oct.LootCouncil == nil) then
    oct:Print("ERROR: This update requires restarting your client, please close all WoW Clients and start them again!");
    -- Display Error Box;
    return false;
  end

  return true;
end

function oct.VersionProcessUpdate(lastVersion, version)
  if (lastVersion <= 32) then
    oct.db.profile.LootCollector = nil;
    oct.db.profile.LootLogging = nil;
  elseif (lastVersion <= 34) then
    oct.db.profile.LootCouncil.Logic.CurrentSession = {};
  elseif (lastVersion <= 59) then
    oct.db.profile.LootCollector = {};
    oct.db.profile.LootCouncil.Logic.CurrentSession = {};
    oct.db.profile.LootCouncil.Logic.Sessions = {};
    oct.db.profile.BankItems = {};
    oct.db.profile.TradeSkillRecipes = {};
  end
end