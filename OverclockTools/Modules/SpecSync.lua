-- SpecSync

-- Usage
-- WAs reach into SpecSync State
-- SpecSync uses SpecSync Cache

-- Ideas
-- Tank Tracker (CDs, Parrys, Misses, Dodge)
-- Auto Promote (Auto Promote Tanks, Auto Assist Healers & Tanks, Guild Rank Based As Well?)
-- Raid Mana (Healers Only)

local oct = OverclockTools;
local cache = oct.Cache;
local state = oct.State;
local util = oct.Utility;
local wa = oct.WeakAuras;
local SpecSync = {};

local pairs, type = pairs, type;
local IsSpellKnown = IsSpellKnown;
local UnitClass, UnitName = UnitClass, UnitName;

local DPS = "DPS";
local TANK = "TANK";
local HEALER = "HEALER";
SpecSync.roles = {
    [DPS] = DPS,
    [TANK] = TANK,
    [HEALER] = HEALER,
}
local dpsOnlyClasses = {
    ["HUNTER"] = true,
    ["ROGUE"] = true,
    ["MAGE"] = true,
    ["WARLOCK"] = true,
}
local specIds = {
    ["DRUID"] = {
        [HEALER] = {
            [17116] = true -- Nature's Swiftness
        },
        [TANK] = {
            [33987] = true -- Mangle
        }
    },
    ["PALADIN"] = {
        [HEALER] = {
            [33072] = true -- Holy Shock
        },
        [TANK] = {
            [27179] = true -- Holy Shield
        }
    },
    ["PRIEST"] = {
        [HEALER] = {
            [25312] = true, -- Divine Spirit
            [34866] = true -- Circle of HEaling
        },
    },
    ["SHAMAN"] = {
        [HEALER] = {
            [32594] = true, -- Earth Shield
            [16190] = true -- Mana Tide
        },
    },
    ["WARRIOR"] = {
        [TANK] = {
            [30022] = true -- Devastate
        },
    },
}

function SpecSync.getRole() 
    -- Returns "DPS" -> "TANK" -> "HEALER"
    local _, class = UnitClass("player");
    if (dpsOnlyClasses[class] == nil) then
        local roles = specIds[class];
        if (roles ~= nil) then
            for role, ids in pairs(roles) do
                for spellId, enabled in pairs(ids) do
                    if (enabled and IsSpellKnown(spellId)) then
                        return role;
                    end
                end
            end
        end
    end

    return SpecSync.roles[DPS];
end

function SpecSync.receiveRole(data)
    if (SpecSync.validRole(data)) then
        local storedData = SpecSync.updateCache(data);
        -- if (wa.IsPresent()) then (Idk why this isn't working)
        if (WeakAuras ~= nil) then
            -- Scan Event should only occur when the information is new
            SpecSync.SpecSyncUpdate(data["name"], storedData);
            WeakAuras.ScanEvents("OCT_SPEC_SYNC_UPDATE", data["name"], storedData);
        end
    end
end

function SpecSync.requestRoles()
    local data = {
        ["id"] = "SPEC_SYNC_REQUEST",
    };
    wa.SendData(data, "GROUP", "OverclockTools");
end

function SpecSync.sendRole(forced)
    local oldRole = cache.currentRole;
    local role = SpecSync.getRole();
    if (oldRole == nil or oldRole ~= role or forced) then
        cache.currentRole = role;
        local _, class = UnitClass("player");
        local data = {
            ["id"] = "SPEC_SYNC_ROLE",
            -- Should cache this
            ["name"] = UnitName("player"),
            ["class"] = class,
            ["role"] = role,
        }
        wa.SendData(data, "GROUP", "OverclockTools");
    end
end

function SpecSync.updateCache(data)
    local storedData = {
        ["name"] = data["name"],
        ["class"] = data["class"],
        ["role"] = data["role"],
    }

    if (state.SpecSync.roles[data["name"]] ~= nil) then
        state.SpecSync[DPS][data["name"]] = nil;
        state.SpecSync[HEALER][data["name"]] = nil;
        state.SpecSync[TANK][data["name"]] = nil;
    end

    state.SpecSync.roles[data["name"]] = storedData;

    state.SpecSync[data["role"]][data["name"]] = data["class"];

    return storedData;
end

function SpecSync.validRole(data)
    return data ~= nil 
        and type(data) == "table" 
        and data["id"] == "SPEC_SYNC_ROLE" 
        and type(data["name"]) == "string" 
        and type(data["class"]) == "string"
        and type(data["role"]) == "string"
end

function SpecSync.GROUP_JOINED(...)
    -- GROUP_JOINED -> If Joined Group -> Request Specs
    SpecSync.requestRoles();
end

function SpecSync.PLAYER_ENTERING_WORLD()
    -- PLAYER_ENTERING_WORLD -> If Login or Reload -> Calculate Spec -> Request Specs If In Group
    SpecSync.requestRoles();
end

function SpecSync.LEARNED_SPELL_IN_TAB(...)
    SpecSync.sendRole(false);
end

function SpecSync.SpecSyncUpdate(name, data)
    oct.Modules.AutoAssist.SpecSyncUpdate(name, data);
end

state.SpecSync = {
    [DPS] = {},
    [HEALER] = {},
    ["roles"] = {},
    [TANK] = {},
}
oct.SpecSync = SpecSync;