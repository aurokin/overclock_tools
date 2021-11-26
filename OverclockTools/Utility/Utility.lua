local oct = OverclockTools;
local Utility = {};

function Utility.ExplodeStr(div,str)
    if (div=='') then return {} end
    local pos,arr = 0,{}
    local count = 0;
    for st,sp in function() return string.find(str,div,pos,true) end do
        table.insert(arr,string.sub(str,pos,st-1))
        pos = sp + 1
        count = count + 1;
    end
    table.insert(arr,string.sub(str,pos))
    return arr, count + 1;
end

function Utility.TrimStr(str)
  if (str == nil) then
    return "";
  end
  return str:match("^%s*(.-)%s*$");
end

function Utility.DebugPrint(str)
  if (oct.GetDebugMode(nil)) then
    oct:Print(str);
  end
end

function Utility.ShortenStr(str, by)
  if (str and by) then
    return string.sub(str, 1, string.len(str) - by);
  else
    return str
  end
end

function Utility.GetDate()
  return date("%m/%d/%y");
end

function Utility.PrintVar(o)
  if type(o) == 'table' then
      local s = '{ '
      for k,v in pairs(o) do
        if type(k) ~= 'number' then k = '"'..k..'"' end
        s = s .. '['..k..'] = ' .. dump(v) .. ','
      end
      return s .. '} '
  else
      return tostring(o)
  end
end

function Utility.getNpcIdFromUnit(unit)
    local guid = UnitGUID(unit);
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

-------------------------------------------------------------------------------
-- Encode
-------------------------------------------------------------------------------

local encode

local escape_char_map = {
  [ "\\" ] = "\\",
  [ "\"" ] = "\"",
  [ "\b" ] = "b",
  [ "\f" ] = "f",
  [ "\n" ] = "n",
  [ "\r" ] = "r",
  [ "\t" ] = "t",
}

local escape_char_map_inv = { [ "/" ] = "/" }
for k, v in pairs(escape_char_map) do
  escape_char_map_inv[v] = k
end


local function escape_char(c)
  return "\\" .. (escape_char_map[c] or string.format("u%04x", c:byte()))
end


local function encode_nil(val)
  return "null"
end


local function encode_table(val, stack)
  local res = {}
  stack = stack or {}

  -- Circular reference?
  if stack[val] then error("circular reference") end

  stack[val] = true

  if rawget(val, 1) ~= nil or next(val) == nil then
    -- Treat as array -- check keys are valid and it is not sparse
    local n = 0
    for k in pairs(val) do
      if type(k) ~= "number" then
        error("invalid table: mixed or invalid key types")
      end
      n = n + 1
    end
    if n ~= #val then
      error("invalid table: sparse array")
    end
    -- Encode
    for i, v in ipairs(val) do
      table.insert(res, encode(v, stack))
    end
    stack[val] = nil
    return "[" .. table.concat(res, ",") .. "]"

  else
    -- Treat as an object
    for k, v in pairs(val) do
      if type(k) ~= "string" then
        tostring(k);
      end
      table.insert(res, encode(k, stack) .. ":" .. encode(v, stack))
    end
    stack[val] = nil
    return "{" .. table.concat(res, ",") .. "}"
  end
end


local function encode_string(val)
  return '"' .. val:gsub('[%z\1-\31\\"]', escape_char) .. '"'
end


local function encode_number(val)
  -- Check for NaN, -inf and inf
  if val ~= val or val <= -math.huge or val >= math.huge then
    error("unexpected number value '" .. tostring(val) .. "'")
  end
  return string.format("%.14g", val)
end


local type_func_map = {
  [ "nil"     ] = encode_nil,
  [ "table"   ] = encode_table,
  [ "string"  ] = encode_string,
  [ "number"  ] = encode_number,
  [ "boolean" ] = tostring,
}


encode = function(val, stack)
  local t = type(val)
  local f = type_func_map[t]
  if f then
    return f(val, stack)
  end
  error("unexpected type '" .. t .. "'")
end


function Utility.EncodeJson(val)
  return ( encode(val) )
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

function Utility.LoopGroup()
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
      local coloredName = ("|c%s%s|r"):format(classData.colorStr, name)
      return coloredName
    end
  else
    return "" -- ¯\_(ツ)_/¯
  end
end

function Utility.GetUnitAura(unit, spell, filter)
  -- WA_GetUnitAura
  local name, icon, count, debuffType, duration, expirationTime, source, isStealable, nameplateShowPersonal, spellId, canApplyAura, isBossDebuff, castByPlayer, nameplateShowAll, timeMod = WA_GetUnitAuraBase(unit, spell, filter)
  if spellId then
    local durationNew, expirationTimeNew = LCD:GetAuraDurationByUnit(unit, spellId, source, name)
    if duration == 0 and durationNew then
        duration = durationNew
        expirationTime = expirationTimeNew
    end
  end
  return name, icon, count, debuffType, duration, expirationTime, source, isStealable, nameplateShowPersonal, spellId, canApplyAura, isBossDebuff, castByPlayer, nameplateShowAll, timeMod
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

oct.Utility = Utility;