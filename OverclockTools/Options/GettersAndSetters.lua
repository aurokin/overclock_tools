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

