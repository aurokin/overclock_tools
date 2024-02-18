local oct = OverclockTools;
local cache = oct.Cache;
local state = oct.State;
local util = oct.Utility;
local wa = oct.WeakAuras;
local CooldownTracker = {};

state.CooldownTracker = {
    abilityCDs = {
        -- Key is Spell ID, open to Table, Player Name => LastCast
    },
    rotations = {
        -- Key is Spell ID, open to Table, ipairs key => Player Name
    }
};

function CooldownTracker.GetNextForSpell(spellId, spellCD, currentPlaceInOrder)
    local rotation = state.CooldownTracker.rotations[spellId];
    if (type(rotation) == "table") then
        local total = #rotation;
        if (total <= currentPlaceInOrder) then
            currentPlaceInOrder = 1;
        end

        local rotationReady = {};
        local cds = state.CooldownTracker.abilityCDs[spellId];
        local now = GetTime();
        for k, name in ipairs(rotation) do
            if (type(cds) == "table") then
                local lastUsage = cds[name]
                if (lastUsage) then
                    local timeSinceLastUsage = now - lastUsage;
                    if (timeSinceLastUsage > spellCD) then
                        rotationReady[k] = true;    
                    else
                        rotationReady[k] = spellCD - timeSinceLastUsage;
                    end
                else
                    -- Assume Ready
                    rotationReady[k] = true;
                end
            else
                rotationReady[k] = true;
            end
        end

        if (rotationReady[currentPlaceInOrder] == true) then
            -- Name, Ready, Time Until Ready
            return cds[currentPlaceInOrder], true, 0;
        else
            return cds[currentPlaceInOrder], false, rotationReady[currentPlaceInOrder];
        end
    end

    return nil, nil, nil;
end

function CooldownTracker.Reset()
    -- PLAYER_ENTERING_WORLD (Genuine) and WHEN YOU LEAVE GROUP
    state.CooldownTracker.rotations = {};
end

function CooldownTracker.UpdateRotation(spellId, rotation)
    local updateRotation = false;
    if (type(state.CooldownTracker.rotations[spellId]) == "table") then
        -- Compare
        if (#state.CooldownTracker.rotations[spellId] ~= #rotation) then
            -- Sizes are different
            updateRotation = true;
        else
            for k, v in ipairs(rotation) do
                if (v ~= state.CooldownTracker.rotations[spellId][k]) then
                    updateRotation = true;
                    break;
                end
            end
        end
    else
        updateRotation = true;
    end

    if (updateRotation) then
        state.CooldownTracker.rotations[spellId] = rotation;
    end

    return updateRotation;
end

function CooldownTracker.SaveSpellCast(playerName, spellId)
    -- Save Player Name & Cast Time
    -- Emit WA Event
    local now = GetTime();

    if (type(state.CooldownTracker.abilityCDs[spellId]) == "table") then
        state.CooldownTracker.abilityCDs[spellId][playerName] = now;
    else
        state.CooldownTracker.abilityCDs[spellId] = {
            [playerName] = now,
        }
    end

    if (wa.isPresent()) then
        WeakAuras.ScanEvents("OCT_COOLDOWN_TRACKER_UPDATE", playerName, spellId, now);
    end
end

oct.Modules.CooldownTracker = CooldownTracker;