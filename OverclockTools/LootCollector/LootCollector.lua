local oct = OverclockTools;
local Utility = oct.Utility;
local LootCollector = {};

local bannedItems = {
  ["Void Crystal"] = true,
  ["Nexus Crystal"] = true,
  ["Badge of Justice"] = true,
  ["Nether Vortex"] = true,
  ["Infinity Blade"] = true,
  ["Phaseshift Bulwark"] = true,
  ["Netherstrand Longbow"] = true,
  ["Devastation"] = true,
  ["Staff of Disintegration"] = true,
  ["Cosmic Infuser"] = true,
  ["Warp Slicer"] = true,
  ["Nether Spike"] = true,
  ["Crimson Spinel"] = true,
  ["Lionseye"] = true,
  ["Empyrean Sapphire"] = true,
  ["Pyrestone"] = true,
  ["Seaspray Emerald"] = true,
  ["Shadowsong Amethyst"] = true,
}

function LootCollector.buildKey()
  local zone = GetRealZoneText();
  local player = UnitName("player");
  return format("%s - %s", zone, player);
end

function LootCollector.getItemName(itemLink)
  local lItemName = select(2, strsplit("[", itemLink));
  local itemName = select(1, strsplit("]", lItemName));
  return itemName;
end

function LootCollector.getItemId(itemLink)
  return select(2, strsplit(":", itemLink, 3))
end

function LootCollector.getItemString(itemLink)
  return string.match(itemLink, "item[%-?%d:]+");
end

function LootCollector.parseLoot(str)
  if (oct.GetLootLogging()) then
    local lootDb = oct.db.profile.LootCollector
    local itemLink = string.match(str,"|%x+|Hitem:.-|h.-|h|r")
    local itemString = LootCollector.getItemString(itemLink);
    local itemName, _, quality = GetItemInfo(itemString);

    
    local gotLoot = string.find(str, "receive loot:") or string.find(str, "received loot:") or string.find(str, "receives loot:")
    if (gotLoot and quality >= 4 and bannedItems[itemName] == nil) then
      local date = Utility.GetDate();
      local key = LootCollector.buildKey();      

      if (lootDb[date] == nil) then
          lootDb[date] = {};
      end

      if (lootDb[date][key] == nil) then
          lootDb[date][key] = {};
      end

      table.insert(lootDb[date][key], itemLink);
    end
  end
end

function LootCollector.getDates()
  local lootDb = oct.db.profile.LootCollector;
  if (type(lootDb) == "table") then
    local dates = {};
    for k, v in pairs(lootDb) do
      dates[k] = k;
    end
    return dates;
  else
    return {};
  end
end

function LootCollector.getZones(date)
  local lootDb = oct.db.profile.LootCollector;
  if (type(lootDb) == "table") then
    if (type(lootDb[date]) == "table") then
      local zones = {};
      for k, v in pairs(lootDb[date]) do
        zones[k] = k;
      end

      return zones;
    end
  end

  return {};
end

function LootCollector.getLoot(date, zone)
  local lootDb = oct.db.profile.LootCollector;
  if (type(lootDb) == "table" and type(lootDb[date]) == "table" and type(lootDb[date][zone]) == "table") then
    return lootDb[date][zone];
  end
end

function LootCollector.getLootExport(date, zone)
  local lootDb = oct.db.profile.LootCollector;
  local str = "";
  if (type(lootDb) == "table" and type(lootDb[date]) == "table" and type(lootDb[date][zone]) == "table") then
    for k,v in ipairs(lootDb[date][zone]) do
      local itemString = LootCollector.getItemString(v);
      local itemId = LootCollector.getItemId(v);
      local itemName = LootCollector.getItemName(v);
      str = string.format("%s%s\n", str, itemName);
    end
  end
  return str;
end

oct.LootCollector = LootCollector;
