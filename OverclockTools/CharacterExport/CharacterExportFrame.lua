local oct = OverclockTools;
local aGUI = OverclockTools.AceGUI;

local InterfaceOptionsFrameCancel = InterfaceOptionsFrameCancel;
local UnitName = UnitName;

oct.OpenCharacterExport = false;

function oct.CharacterExport.ShowCharacterExport()
    if (InterfaceOptionsFrameCancel ~= nil and InterfaceOptionsFrameCancel:IsVisible()) then
      InterfaceOptionsFrameCancel:Click();
    end
    
    if (oct.OpenCharacterExport ~= true) then
      oct.OpenCharacterExport = true;
      local f = aGUI:Create("Frame");
      f:SetTitle("Character Export");
      f:SetStatusText(UnitName("player"));
      f:SetCallback("OnClose", function(widget) aGUI:Release(widget); oct.OpenCharacterExport = false; end);
      f:SetLayout("Flow");
  
      local export = oct.CharacterExport.exportCharacter();
      local text = oct.Utility.Json.EncodeJson(export)
      local b64 = oct.Utility.EncodeBase64(text);
      local finalExport = "!OCT!" .. b64
      local t = aGUI:Create("MultiLineEditBox");
      t:SetRelativeWidth(1.0);
      t:SetFullHeight(true);
      t:SetDisabled(false);
      t:DisableButton(true);
      t:SetLabel("");
      t:SetText(finalExport);
      t:HighlightText();
      t:SetFocus();
      f:AddChild(t);
    end
  end