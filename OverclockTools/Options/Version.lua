local oct = OverclockTools;
local constants = oct.Constants;
local utility = oct.Utility;
local version = constants.Version;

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
  end
  oct.SetVersion(nil, version);
end

function oct.VersionFirstRun()
  utility.DebugPrint("First Run");
end
