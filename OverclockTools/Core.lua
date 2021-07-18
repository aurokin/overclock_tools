local oct = OverclockTools;
local utility = oct.Utility;
local debugPrint = utility.DebugPrint;

function oct:OnInitialize()
    -- Called when the addon is loaded
    -- Register Frames
    OverclockToolsFrame = CreateFrame("Frame", "OverclockToolsFrame", UIParent);
    OverclockToolsHideFrame = CreateFrame("Frame");
    OverclockToolsHideFrame:Hide();
end

function oct:OnEnable()
    -- Called when the addon is enabled
    -- Register Events
    C_ChatInfo.RegisterAddonMessagePrefix("OverclockTools");
    self:RegisterEvent("CHAT_MSG_LOOT");
    self:RegisterEvent("GOSSIP_SHOW");
    self:RegisterEvent("PLAYER_ENTERING_WORLD")
    self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    self:RegisterChatCommand("oct", "ChatCommand");
    self:RegisterChatCommand("OverclockTools", "ChatCommand");
    self:RegisterComm("OverclockTools", "ChatComm");

    -- Setup AddOn
    oct.InitOptions();
    oct.VersionCheck();

end

function oct:OnDisable()
  -- Called when the addon is disabled
end

function oct:CHAT_MSG_LOOT(e, str)
  -- CHAT MSG LOOT
  oct.LootCollector.parseLoot(str);
end

function oct:PLAYER_ENTERING_WORLD()
  -- Player Entering World
end

function oct:GOSSIP_SHOW()
  -- Gossip Code
end

function oct:ZONE_CHANGED_NEW_AREA()
  -- Zone Changed New Area
end

function oct:ChatCommand(input)
  if (string.lower(input) == "debugmode") then
    oct.SetDebugMode(nil, (not oct.GetDebugMode(nil)));
  elseif (string.lower(input) == "ce") then
    oct.CharacterExport.ShowCharacterExport();
  elseif (string.lower(input) == "changelog") then
    oct.Changelog();
  elseif (string.lower(input) == "lc") then
    oct.LootCollectorFrame.createFrame();
  else
    InterfaceOptionsFrame_OpenToCategory(oct.optionsFrame);
    InterfaceOptionsFrame_OpenToCategory(oct.optionsFrame);
  end
end

function oct:ChatComm(prefix, input, distribution, sender)
  oct.Utility.DebugPrint("History Message (From History Addon) Received");
end