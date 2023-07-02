local oct = OverclockTools;
local utility = oct.Utility;
local wa = oct.WeakAuras;
local debugPrint = utility.DebugPrint;

local strlower, strsplit = strlower, strsplit;
local LibStub = LibStub;
local CreateFrame = CreateFrame;
local RegisterAddonMessagePrefix = C_ChatInfo.RegisterAddonMessagePrefix;
local InterfaceOptionsFrame_OpenToCategory = InterfaceOptionsFrame_OpenToCategory;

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
    RegisterAddonMessagePrefix("OverclockTools");
    RegisterAddonMessagePrefix("OVERCLOCK_WA");

    -- Disable Bank Scanning
    -- self:RegisterEvent("BAG_UPDATE");
    -- self:RegisterEvent("BANKFRAME_OPENED");
    -- self:RegisterEvent("BANKFRAME_CLOSED");
    self:RegisterEvent("CHAT_MSG_LOOT");
    -- self:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED");
    self:RegisterEvent("CRAFT_SHOW");
    self:RegisterEvent("GROUP_JOINED");
    self:RegisterEvent("LEARNED_SPELL_IN_TAB");
    self:RegisterEvent("PLAYER_ENTERING_WORLD");
    self:RegisterEvent("PLAYER_REGEN_DISABLED");
    self:RegisterEvent("PLAYER_REGEN_ENABLED");
    
    -- Disable TradeSkill Scan
    -- self:RegisterEvent("TRADE_SKILL_SHOW");
    -- self:RegisterEvent("UPDATE_MOUSEOVER_UNIT");
    self:RegisterEvent("UPDATE_INSTANCE_INFO");
    self:RegisterEvent("ZONE_CHANGED_NEW_AREA");
    
    self:RegisterChatCommand("oct", "ChatCommand");
    self:RegisterChatCommand("OverclockTools", "ChatCommand");

    self:RegisterComm("OverclockTools", "ChatComm");
    self:RegisterComm("OVERCLOCK_WA", "ChatComm");

    -- Setup AddOn
    oct.InitOptions();
    oct.VersionCheck();
    oct.Modules.AutoAssist.ManipulateEvents()
    oct.AutoMarker.ManipulateEvents();
    oct.Modules.AutoLoot.ManipulateEvents()

end

function oct:OnDisable()
  -- Called when the addon is disabled
end

function oct:BAG_UPDATE()
  if (oct.State.BankOpen) then
    oct.Bank.ScanBank();
  end
end

function oct:BANKFRAME_OPENED()
  oct.State.BankOpen = true;
  oct.Bank.ScanBank();
end

function oct:BANKFRAME_CLOSED()
  oct.State.BankOpen = false;
end

function oct:CHAT_MSG_LOOT(e, str)
  -- CHAT MSG LOOT
  oct.LootCollector.parseLoot(str);
end

function oct:COMBAT_LOG_EVENT_UNFILTERED(e)
  oct.AutoMarker.COMBAT_LOG_EVENT_UNFILTERED(e);
end

function oct:CRAFT_SCAN()
  oct.TradeSkill.ScanCrafts();
end

function oct:CRAFT_SHOW()
  self:ScheduleTimer("CRAFT_SCAN", 0.5)
end

function oct:GROUP_JOINED()
  -- Player Entering World
  oct.SpecSync.GROUP_JOINED();
end

function oct:PLAYER_REGEN_DISABLED()
  oct.LootCouncil.Logic.Combat(true);
end

function oct:PLAYER_REGEN_ENABLED()
  oct.LootCouncil.Logic.Combat(false);
end

function oct:PLAYER_ENTERING_WORLD()
  -- Player Entering World
  oct.Modules.AutoLoot.PLAYER_ENTERING_WORLD();
  oct.AutoMarker.PLAYER_ENTERING_WORLD();
  oct.SpecSync.PLAYER_ENTERING_WORLD();
  oct.LootCouncil.Logic.LoadLastSession();
end

function oct:PARTY_LEADER_CHANGED()
  oct.Modules.AutoAssist.PARTY_LEADER_CHANGED();
end

function oct:LEARNED_SPELL_IN_TAB()
  -- Player Entering World
  oct.SpecSync.LEARNED_SPELL_IN_TAB();
end

function oct:START_LOOT_ROLL(e, id)
  oct.Modules.AutoLoot.START_LOOT_ROLL(id)
end

function oct:TRADE_SKILL_SCAN()
  oct.TradeSkill.ScanSkills();
end

function oct:TRADE_SKILL_SHOW()
  self:ScheduleTimer("TRADE_SKILL_SCAN", 0.5)
end

function oct:UPDATE_INSTANCE_INFO()
  oct.Modules.AutoLoot.UPDATE_INSTANCE_INFO();
end

function oct:UPDATE_MOUSEOVER_UNIT()
  oct.AutoMarker.UPDATE_MOUSEOVER_UNIT();
end

function oct:ZONE_CHANGED_NEW_AREA()
  oct.AutoMarker.ZONE_CHANGED_NEW_AREA();
  oct.Modules.AutoLoot.ZONE_CHANGED_NEW_AREA();
end

function oct:ChatCommand(input)
  local inputSplit = { strsplit(" ", input, 2) };
  local firstParam = strlower(inputSplit[1]);
  if (firstParam == "cam") then
    oct.AutoMarker.resetMarkersInUse();
  elseif (firstParam == "am") then
    oct.AutoMarker.markNameplates(false);
  elseif (strlower(input) == "am reset") then
    oct.AutoMarker.markNameplates(true);
  elseif (firstParam == "debugmode") then
    oct.SetDebugMode(nil, (not oct.GetDebugMode(nil)));
  elseif (firstParam == "ce") then
    oct.CharacterExport.ShowCharacterExport();
  elseif (firstParam == "changelog") then
    oct.Changelog();
  elseif (firstParam == "lc") then
    oct.LootCouncil.Logic.DispatchChat(inputSplit);
  elseif (firstParam == "assist") then
    oct.Modules.AutoAssist.Assist();
  elseif (firstParam == "raidreset") then
    wa.ResetRaid();
  elseif (firstParam == "locate") then
    oct.Modules.LocationHelper.askForLocation();
  else
    InterfaceOptionsFrame_OpenToCategory(oct.optionsFrame);
    InterfaceOptionsFrame_OpenToCategory(oct.optionsFrame);
  end
end

function oct:ChatComm(prefix, input, distribution, sender)
  if (prefix == "OverclockTools" or prefix == "OVERCLOCK_WA") then
    local LibDeflate = LibStub:GetLibrary("LibDeflate")
    local LibSerialize = LibStub("LibSerialize")
    
    local decoded = LibDeflate:DecodeForWoWAddonChannel(input)
    if not decoded then return nil end
    local decompressed = LibDeflate:DecompressDeflate(decoded)
    if not decompressed then return nil end
    local success, data = LibSerialize:Deserialize(decompressed)
    if not success then return nil end

    if (prefix == "OverclockTools") then
      if (data ~= nil and data["id"] ~= nil) then
          if (data["id"] == "GET_OCT_INFO" and data["targetId"] ~= nil) then
            -- Gather Data To Be Sent
            oct.WeakAuras.SendInfoForWA(data["targetId"]);
          elseif (data["id"] == "GET_OCT_SETTING" and data["targetId"] ~= nil) then
            oct.Modules.SettingSync.SendInfoForSetting(data["targetId"]);
          elseif (data["id"] == "SPEC_SYNC_REQUEST") then
              oct.SpecSync.sendRole(true);
          elseif (data["id"] == "SPEC_SYNC_ROLE") then
            oct.SpecSync.receiveRole(data)
          elseif (data["id"] == "LOCATION_HELPER") then
            oct.Modules.LocationHelper.emitLocation();
          elseif (data["module"] == "LC") then
            oct.LootCouncil.Logic.Dispatch(data, sender);
          end
      end
    elseif (prefix == "OVERCLOCK_WA") then
      -- Use WeakAuras is Present Fn
      if (data ~= nil and data["id"] ~= nil and WeakAuras ~= nil) then
        WeakAuras.ScanEvents(data["id"], data);  
      end
    end
  end
end