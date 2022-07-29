local oct = OverclockTools;
local aGUI = OverclockTools.AceGUI;
local Utility = oct.Utility;
local LootCollectorFrame = {};
local currentDate = nil;
local currentZone = nil;
local exportFrame = nil;

function LootCollectorFrame.buildFilter(f)
  local g = aGUI:Create("InlineGroup");
  g:SetLayout("Flow");
  g:SetRelativeWidth(1.0);

  local items = aGUI:Create("InlineGroup");
  items:SetLayout("Flow");
  items:SetRelativeWidth(1.0);

  local dates = oct.LootCollector.getDates();
  local dateFilter = oct.FrameBuilder.BuildDropdown(dates, "Select Date");
  local zoneFilter = oct.FrameBuilder.BuildDropdown(nil, "Select Zone");
  zoneFilter:SetDisabled(true);

  local exportButton = aGUI:Create("Button")
  exportButton:SetText("Export");
  exportButton:SetDisabled(true);

  exportButton:SetCallback("OnClick", function()
    LootCollectorFrame.createExportFrame();
  end)

  local processDate = function(date)
    currentDate = date.value;
    local zones = oct.LootCollector.getZones(currentDate);
    zoneFilter:SetList(zones)
    zoneFilter:SetDisabled(false);
    zoneFilter:SetValue(nil);
    exportButton:SetDisabled(true);
    oct.LootCollectorFrame.wipeLoot(items);
 end

 local processZone = function(zone)
    currentZone = zone.value;
    oct.LootCollectorFrame.displayLoot(currentDate, currentZone, items);
    exportButton:SetDisabled(false);
 end

  dateFilter:SetCallback("OnValueChanged", processDate);
  zoneFilter:SetCallback("OnValueChanged", processZone);

  g:AddChild(dateFilter);
  g:AddChild(zoneFilter);
  g:AddChild(exportButton);

  f:AddChild(g);
  f:AddChild(items);

  -- local date = Utility.GetDate();
  -- if (dates[date]) then
  --   dateFilter:SetValue(date);
  --   processDate(date);

  --   local zones = oct.LootCollector.getZones(date);
  --   local key = oct.LootCollector.buildKey();

  --   if (zones[key]) then
  --     zoneFilter:SetValue(key);
  --     processZone(key);
  --   end
  -- end
end

function LootCollectorFrame.createFrame()
    if (oct.OpenLootCollector ~= true) then
      oct.OpenLootCollector = true;
      local f = aGUI:Create("Frame");
      f:SetTitle("Overclock Loot Collector");
      f:SetWidth(800);
      f:SetCallback("OnClose", function(widget) aGUI:Release(widget); oct.OpenLootCollector = false; end);
      f:SetLayout("Fill");

      local scroll = oct.FrameBuilder.ScrollContainer(f);
      LootCollectorFrame.buildFilter(scroll);      
    end 
end

function LootCollectorFrame.createExportFrame()
  local lootExport = oct.LootCollector.getLootExport(currentDate, currentZone)

  if (oct.OpenLootCollectorExport ~= true) then
    oct.OpenLootCollectorExport = true;
    local f = aGUI:Create("Frame");
      f:SetTitle("Overclock Loot Collector Export");
      f:SetWidth(800);
      f:SetCallback("OnClose", function(widget) aGUI:Release(widget); oct.OpenLootCollectorExport = false; exportFrame = nil; end);
      f:SetLayout("Fill");

      local e = aGUI:Create("MultiLineEditBox");
      e:SetText(lootExport);

      f:AddChild(e);

      exportFrame = e;
  elseif (exportFrame ~= nil) then
      exportFrame:SetText(lootExport);
  end
end

function LootCollectorFrame.displayLoot(date, zone, f)
  if (date ~= nil and zone ~= nil and f ~= nil) then
    local loot = oct.LootCollector.getLoot(date, zone)
    for k, v in ipairs(loot) do
      local label = oct.FrameBuilder.BuildLabel(v, 0.33)
      f:AddChild(label);
    end
  end
end

function LootCollectorFrame.wipeLoot(f)
  f:ReleaseChildren();
end

oct.LootCollectorFrame = LootCollectorFrame
