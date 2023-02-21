local oct = OverclockTools;
local state = oct.State;

local date, pairs, tinsert, tonumber, type = date, pairs, tinsert, tonumber, type;
local format, tostring, strfind, strlen, strmatch, strsplit, strsub = format, tostring, strfind, strlen, strmatch, strsplit, strsub;
local GetNumGroupMembers, GetNumSubgroupMembers, IsInRaid = GetNumGroupMembers, GetNumSubgroupMembers, IsInRaid;
local UnitAura, UnitClass, UnitExists, UnitGUID, UnitIsGroupAssistant, UnitIsGroupLeader, UnitName = UnitAura, UnitClass, UnitExists, UnitGUID, UnitIsGroupAssistant, UnitIsGroupLeader, UnitName;

local utilState = {
  playerName = nil,
};
state.utilState = utilState;

local Utility = {};

function Utility.ExplodeStr(div,str)
    if (div=='') then return {} end
    local pos,arr = 0,{}
    local count = 0;
    for st,sp in function() return strfind(str,div,pos,true) end do
        tinsert(arr,strsub(str,pos,st-1))
        pos = sp + 1
        count = count + 1;
    end
    tinsert(arr,strsub(str,pos))
    return arr, count + 1;
end

function Utility.TrimStr(str)
  if (str == nil) then
    return "";
  end
  return strmatch(str, "^%s*(.-)%s*$");
end

function Utility.DebugPrint(str)
  if (oct.GetDebugMode(nil)) then
    oct:Print(str);
  end
end

function Utility.ShortenStr(str, by)
  if (str and by) then
    return strsub(str, 1, strlen(str) - by);
  else
    return str
  end
end

function Utility.ShortenName(str)
  if (str) then
    return str:gsub('(%S+) ',function(t) return t:sub(1,1)..'.' end);
  end

  return "?";
end

function Utility.GetDate()
  return date("%m/%d/%y");
end

function Utility.PrintVar(o)
  if type(o) == 'table' then
      local s = '{ '
      for k,v in pairs(o) do
        if type(k) ~= 'number' then k = '"'..k..'"' end
        s = s .. '['..k..'] = ' .. Utility.PrintVar(v) .. ','
      end
      return s .. '} '
  else
      return tostring(o)
  end
end

function Utility.getNpcIdFromUnit(unit, guid)
    if (unit ~= nil and guid == nil) then
      guid = UnitGUID(unit);
    end
    if (type(guid) == "string") then
        local guidTbl = { strsplit("-", guid) }
        if (guidTbl[6] ~= nil) then
            local npcId = tonumber(guidTbl[6]);
            if (npcId ~= nil) then
                return npcId;
            end
        end
    end

    return 0;
end

-- character table string
local b='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

-- encoding
function Utility.EncodeBase64(data)
    return ((data:gsub('.', function(x) 
        local r,b='',x:byte()
        for i=8,1,-1 do r=r..(b%2^i-b%2^(i-1)>0 and '1' or '0') end
        return r;
    end)..'0000'):gsub('%d%d%d?%d?%d?%d?', function(x)
        if (#x < 6) then return '' end
        local c=0
        for i=1,6 do c=c+(x:sub(i,i)=='1' and 2^(6-i) or 0) end
        return b:sub(c+1,c+1)
    end)..({ '', '==', '=' })[#data%3+1])
end

function Utility.FindUnitByName(name)
  for unit in Utility.LoopGroup() do
    if (name == UnitName(unit)) then
      return unit;
    end
  end

  return nil;
end

function Utility.FindUnitByGUID(guid)
  for unit in Utility.LoopGroup() do
    if (guid == UnitGUID(unit)) then
      return unit;
    end
  end

  return nil;
end

function Utility.FindEnemyById(id, cachedUnit)
  if (cachedUnit ~= nil and Utility.getNpcIdFromUnit(cachedUnit) == id) then
    return cachedUnit;
  end

  if (id == Utility.getNpcIdFromUnit("target")) then
    return "target";
  end

  if (id == Utility.getNpcIdFromUnit("focus")) then
    return "focus";
  end

  if (id == Utility.getNpcIdFromUnit("mouseover")) then
    return "mouseover";
  end

  for unit in Utility.LoopGroup() do
    local enemyUnit = format("%starget", unit);
    if (id == Utility.getNpcIdFromUnit(enemyUnit)) then
      return enemyUnit;
    end
  end

  for k, v in pairs(C_NamePlate.GetNamePlates()) do
    local tempUnit = v["namePlateUnitToken"];
    if (id == Utility.getNpcIdFromUnit(tempUnit)) then
      return tempUnit;
    end
  end

  return nil;
end

function Utility.FindEnemyByGUID(guid, cachedUnit)
  if (cachedUnit ~= nil and UnitGUID(cachedUnit) == guid) then
    return cachedUnit;
  end

  if (guid == UnitGUID("target")) then
    return "target";
  end

  if (guid == UnitGUID("focus")) then
    return "focus";
  end

  if (guid == UnitGUID("mouseover")) then
    return "mouseover";
  end

  for unit in Utility.LoopGroup() do
    local enemyUnit = format("%starget", unit);
    if (guid == UnitGUID(enemyUnit)) then
      return enemyUnit;
    end
  end

  for k, v in pairs(C_NamePlate.GetNamePlates()) do
    local tempUnit = v["namePlateUnitToken"];
    if (guid == UnitGUID(tempUnit)) then
      return tempUnit;
    end
  end

  return nil;
end

function Utility.ShortenNumber(x)
  if (type(x) == "number") then
    local marker = "";
    if (x <= 999) then
      return format("%d", x);
    elseif (x > 999 and x < 1000000) then
      marker = "k";
      x = x / 1000;
    elseif (x > 999999) then
      marker = "m";
      x = x / 1000000
    end
    
    return format("%.1f%s", x, marker);
  end

  return "?";
end

function Utility.LoopGroup(reversed, forceParty)
  -- WA_IterateGroupMembers
  local unit = (not forceParty and IsInRaid()) and 'raid' or 'party'
  local numGroupMembers = unit == 'party' and GetNumSubgroupMembers() or GetNumGroupMembers()
  local i = reversed and numGroupMembers or (unit == 'party' and 0 or 1)
  return function()
    local ret
    if i == 0 and unit == 'party' then
      ret = 'player'
    elseif i <= numGroupMembers and i > 0 then
      ret = unit .. i
    end
    i = i + (reversed and -1 or 1)
    return ret
  end
end

function Utility.ColorName(unit)
  -- WA_ClassColorName
  if unit and UnitExists(unit) then
    local name = UnitName(unit)
    local _, class = UnitClass(unit)
    if not class then
      return name
    else
      local classData = (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS)[class]
      local coloredName = format("|c%s%s|r", classData.colorStr, name)
      return coloredName;
    end
  else
    return "" -- ¯\_(ツ)_/¯
  end
end

function Utility.GetUnitAura(unit, spell, filter)
  -- WA_GetUnitAura
  if filter and not filter:upper():find("FUL") then
      filter = filter.."|HELPFUL"
  end
  for i = 1, 255 do
    local name, _, _, _, _, _, _, _, _, spellId = UnitAura(unit, i, filter)
    if not name then return end
    if spell == spellId or spell == name then
      return UnitAura(unit, i, filter)
    end
  end
end

function Utility.GetUnitBuff(unit, spell, filter)
  -- WA_GetUnitBuff
  filter = filter and filter.."|HELPFUL" or "HELPFUL"
  return Utility.GetUnitAura(unit, spell, filter)
end

function Utility.GetUnitDebuff(unit, spell, filter)
  -- WA_GetUnitDebuff
  filter = filter and filter.."|HARMFUL" or "HARMFUL"
  return Utility.GetUnitAura(unit, spell, filter)
end

function Utility.Utf8Sub(input, size)
  -- WA_Utf8Sub
  local output = ""
  if type(input) ~= "string" then
    return output
  end
  local i = 1
  while (size > 0) do
    local byte = input:byte(i)
    if not byte then
      return output
    end
    if byte < 128 then
      -- ASCII byte
      output = output .. input:sub(i, i)
      size = size - 1
    elseif byte < 192 then
      -- Continuation bytes
      output = output .. input:sub(i, i)
    elseif byte < 244 then
      -- Start bytes
      output = output .. input:sub(i, i)
      size = size - 1
    end
    i = i + 1
  end

  -- Add any bytes that are part of the sequence
  while (true) do
    local byte = input:byte(i)
    if byte and byte >= 128 and byte < 192 then
      output = output .. input:sub(i, i)
    else
      break
    end
    i = i + 1
  end

  return output
end

function Utility.IsGroupAssist(unit)
  if (unit == nil) then
    unit = "player";
  end

  return UnitIsGroupAssistant(unit);
end

function Utility.IsGroupLead(unit)
  if (unit == nil) then
    unit = "player";
  end

  return UnitIsGroupLeader(unit);
end

function Utility.IsGroupPromoted(unit)
  if (unit == nil) then
    unit = "player";
  end

  return Utility.IsGroupLead(unit) or Utility.IsGroupAssist(unit);
end

function Utility.GetPlayerName()
  if (utilState.playerName == nil) then
    utilState.playerName = UnitName("player");
  end

  return utilState.playerName;
end

function Utility.ParseItemString(itemLink)
  return strmatch(itemLink, "item[%-?%d:]+");
end

function Utility.ParseItemId(itemLink)
  local strId = select(2, strsplit(":", itemLink, 3));
  if (strId ~= nil) then
    local id = tonumber(strId);
    if (id ~= nil) then
      return id;
    end
  end
  return nil;
end

oct.Utility = Utility;