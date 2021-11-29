local oct = OverclockTools;
local wa = oct.WeakAuras;
local util = oct.Utility;

local logicId = "OCT_SpeedrunTimer";
local logicName = "OCT Speedrun Timer";
local logicVersion = 2;

local speedrunTimer = {
    ["id"] = logicId,
    ["name"] = logicName,
    ["version"] = logicVersion,
}

local zonesDb = {
    -- SSC
    [332] = {
        ["zoneName"] = "SSC",
        ["zoneIcon"] = 17751,
        ["special"] = {
            ["console"] = {
                ["displayId"] = 17751,
                ["name"] = "Consoles",
                ["amount"] = 5,
                ["order"] = 1,
                ["emote"] = "You hear the sound of giant gears churning to life below the depths..."
            }
        },
        ["bosses"] = {
            ["lurker"] = {
                ["id"] = 21217,
                ["displayId"] = 20216,
                ["name"] = "The Lurker Below",
                ["order"] = 1,
            },
            ["hydross"] = {
                ["id"] = 21216,
                ["displayId"] = 20162,                
                ["name"] = "Hydross the Unstable",
                ["order"] = 2,
            },
            ["leo"] = {
                ["id"] = 21215,
                ["displayId"] = 20514,                
                ["name"] = "Leotheras the Blind",
                ["order"] = 3,
            },
            ["flk"] = {
                ["id"] = 21214,
                ["displayId"] = 20662,
                ["name"] = "Fathom-Lord Karathress",
                ["order"] = 4,
            },
            ["tide"] = {
                ["id"] = 21213,
                ["displayId"] = 20739,
                ["name"] = "Morogrim Tidewalker",
                ["order"] = 5,
            },
            ["vashj"] = {
                ["id"] = 21212,
                ["displayId"] = 20748,
                ["name"] = "Lady Vashj",
                ["order"] = 6,
            }
        },
        ["trash"] = {
            ["colossus"] = {
                ["ids"] = {
                    [21251] = true,
                },
                ["name"] = "Underbog Colossus",
                ["amount"] = 6,
                ["order"] = 1,
                ["displayId"] = 20812,
            },
            ["shatterer"] = {
                ["ids"] = {
                    [21301] = true,
                },
                ["name"] = "Coilfang Shatterers",
                ["amount"] = 14,
                ["order"] = 2,
                ["displayId"] = 20205,
            },
            ["tidecaller"] = {
                ["ids"] = {
                    [21229] = true,
                },
                ["name"] = "Greyheart Tidecallers",
                ["amount"] = 16,
                ["order"] = 3,
                ["displayId"] = 20640,
            },
            ["witch"] = {
                ["ids"] = {
                    [21299] = true,
                },
                ["name"] = "Coilfang Fathom-Witches",
                ["amount"] = 6,
                ["order"] = 4,
                ["displayId"] = 20641,
            },
            ["murloc"] = {
                ["ids"] = {
                    [21224] = true,
                    [21225] = true,
                    [21226] = true,
                    [21227] = true,
                    [21228] = true,
                },
                ["name"] = "Murlocs",
                ["amount"] = 20,
                ["order"] = 5,
                ["displayId"] = 5293,
            },
            ["honor"] = {
                ["ids"] = {
                    [21218] = true,
                },
                ["name"] = "Vashj'ir Honor Guards",
                ["amount"] = 6,
                ["order"] = 6,  
                ["displayId"] = 20200,              
            }
        },
        ["starters"] = {
            [21217] = true, -- Lurker
            [21216] = true, -- Hydross
            -- Need Stuff from Shatter Pack
            -- Need Stuff from Tide Pack
        },
        ["version"] = 1,
    },
    -- TK
    [334] = {
        ["zoneName"] = "TK",
        ["zoneIcon"] = 135739,
        ["special"] = {},
        ["bosses"] = {
            ["solarian"] = {
                ["id"] = 18805,
                ["displayId"] = 18239,
                ["name"] = "High Astromancer Solarion",
                ["order"] = 1,
            },
            ["alar"] = {
                ["id"] = 19514,
                ["displayId"] = 18945,
                ["name"] = "Al'ar",
                ["order"] = 2,
            },
            ["void"] = {
                ["id"] = 19516,
                ["displayId"] = 18951,
                ["name"] = "Void Reaver",
                ["order"] = 3,
            },
            ["kael"] = {
                ["id"] = 19622,
                ["displayId"] = 20023,
                ["name"] = "Kael'thas Sunstrider",
                ["order"] = 4,
            },
        },
        ["trash"] = {
            ["legionnaire"] = {
                ["ids"] = {
                    [20031] = true,
                },
                ["name"] = "Bloodwarder Legionnaire",
                ["amount"] = 11,
                ["order"] = 1,
                ["displayId"] = 19386,
            },
            ["vindicator"] = {
                ["ids"] = {
                    [20032] = true,
                },
                ["name"] = "Bloodwarder Vindicator",
                ["amount"] = 3,
                ["order"] = 2,
                ["displayId"] = 19388,
            },
            ["squire"] = {
                ["ids"] = {
                    [20036] = true,
                },
                ["name"] = "Bloodwarder Squire",
                ["amount"] = 12,
                ["order"] = 3,
                ["displayId"] = 19394,
            },
            ["falconer"] = {
                ["ids"] = {
                    [20037] = true,
                },
                ["name"] = "Tempest Falconer",
                ["amount"] = 4,
                ["order"] = 4,
                ["displayId"] = 19398,
            },
            ["hawk"] = {
                ["ids"] = {
                    [20039] = true,
                },
                ["name"] = "Phoenix-Hawk",
                ["amount"] = 4,
                ["order"] = 5,
                ["displayId"] = 19299,
            },
            ["devastator"] = {
                ["ids"] = {
                    [20040] = true,
                },
                ["name"] = "Crystalcore Devastator",
                ["amount"] = 4,
                ["order"] = 6,
                ["displayId"] = 19410,
            },
            ["sentinel"] = {
                ["ids"] = {
                    [20041] = true,
                },
                ["name"] = "Crystalcore Sentinel",
                ["amount"] = 10,
                ["order"] = 7,
                ["displayId"] = 19300,
            },
            ["lord"] = {
                ["ids"] = {
                    [20046] = true,
                },
                ["name"] = "Astromancer Lord",
                ["amount"] = 1,
                ["order"] = 8,
                ["displayId"] = 19423,
            },
            ["scryer"] = {
                ["ids"] = {
                    [20045] = true,
                },
                ["name"] = "Nether Scryer",
                ["amount"] = 2,
                ["order"] = 9,
                ["displayId"] = 19474,
            },
            ["mage"] = {
                ["ids"] = {
                    [20047] = true,
                },
                ["name"] = "Crimson Hand Battle Mage",
                ["amount"] = 4,
                ["order"] = 10,
                ["displayId"] = 19499,
            },
        },
        ["starters"] = {
            [20034] = true, -- Star Scryer
            [20032] = true, -- Bloodwarder Vindicator
            [20031] = true, -- Bloodwarder Legionnaire
            [20033] = true, -- Astromancer
            [20036] = true, -- Bloodwarder Squire
            [20035] = true, -- Bloodwarder Marshal
        },
        ["version"] = 1,
    }
}

local bannedSpells = {
    [35915] = true, -- Molten Armor
    [14325] = true, -- Hunter's Mark
    [25596] = true, -- Mind Soothe
    [26995] = true, -- Soothe Animal
    [10909] = true, -- Mind Vision
    [37935] = true, -- Cleaning Field
}

local baseKey = "ocSplits";
local currentRunKey = string.format("%s-curRun", baseKey);
local currentZoneKey = string.format("%s-curZone", baseKey);
local splitsKey = string.format("%s-splits", baseKey);

speedrunTimer.resetState = function(env, octReset, wagoVersion)
    if (not env.loaded) then
        env.loaded = wa.RegisterWA(logicId, logicName, logicVersion, wagoVersion);
        env.logic = speedrunTimer;
        speedrunTimer.enhanceZones(env, zonesDb);
    end

    env.runStarted = false;    
    env.runLoaded = false;
    env.currentRun = {};
    env.zoneTbl = {};
    env.splits = {};
    
    if (octReset) then
        wa.SaveData(currentRunKey, nil);
        wa.SaveData(currentZoneKey, nil);
    end
end

function speedrunTimer.trigger(env, s, e, ...)
    -- CLEU:UNIT_DIED, CLEU:SPELL_AURA_APPLIED, CLEU:SPELL_DAMAGE, CLEU:SWING_DAMAGE, PLAYER_ENTERING_WORLD, OC_SPLITS_UPDATE, OC_SPLITS_FORCE_RESET, OC_SPLITS_FORCE_RESET_RAID, OC_SPLITS_NEW_AREA, CHAT_MSG_MONSTER_EMOTE
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        if (subEvent == "UNIT_DIED" and env.runLoaded and env.runStarted) then
            -- Update State
            local destGUID = select(8, ...);
            local destId = speedrunTimer.getNpcIdFromGUID(destGUID)
            local key = env.zoneTbl["interactables"][destId]
            
            if (key ~= nil) then
                if (env.currentRun["bossIds"][destId]) then
                    env.currentRun["bosses"][key]["current"] = 1;
                    env.currentRun["bosses"][key]["completeTime"] = GetTime();
                elseif (env.currentRun["trashIds"][destId]) then
                    env.currentRun["trash"][key]["current"] = env.currentRun["trash"][key]["current"] + 1;
                end
                speedrunTimer.backupCurrentRun(env.currentRun);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        elseif (env.runLoaded and not env.runStarted) then
            -- Get SourceGUID and DestGUID, Check if it Qualifies, If it is -> Start Timer
            local sourceGUID = select(4, ...);
            local sourceId = speedrunTimer.getNpcIdFromGUID(sourceGUID)
            
            local destGUID = select(8, ...);
            local destId = speedrunTimer.getNpcIdFromGUID(destGUID)
            
            if (env.zoneTbl["starters"][sourceId] ~= nil or env.zoneTbl["starters"][destId] ~= nil) then
                local validStart = true;
                if (subEvent == "SPELL_AURA_APPLIED") then
                    local spellId = select(12, ...);
                    if (bannedSpells[spellId] ~= nil) then
                        validStart = false;
                    else
                        print(spellId);
                    end
                end
                if (validStart) then
                    print(e);
                    print(sourceId);
                    print(destId);
                    env.runStarted = true;
                    env.currentRun["startTime"] = GetTime();
                    WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
                end
            end
        end
    elseif (e == "PLAYER_ENTERING_WORLD") then
        local isInitialLogin = select(1, ...);
        local isReloadingUi = select(2, ...);
        local genuine = isInitialLogin ~= nil;
        local zoneId = C_Map.GetBestMapForUnit("player");
        if (genuine) then
            local freshZone = not isInitialLogin and not isReloadingUi;
            if (freshZone and not UnitIsGhost("player")) then
                -- Setup Fresh State
                -- Ask For Current Run From Others
                speedrunTimer.setupRunState(env, zoneId, false);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            else
                -- Login / Reload
                -- Check Saved Cache for CurrentRun If Valid Zone
                -- Wipe Saved Cache for CurrentRun If Invalid Zone
                -- Ask For Current Run From Others
                speedrunTimer.setupRunState(env, zoneId, false);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        else
            -- Closing WA's
            -- Load from Saved Cache
            if (speedrunTimer.loadZone(zoneId) ~= nil) then
                speedrunTimer.setupRunState(env, zoneId, false);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        end
    elseif (e == "CHAT_MSG_MONSTER_EMOTE") then
        local text = select(1, ...);
        if (text ~= nil and env.runLoaded and env.runStarted) then
            if (env.zoneTbl["zoneId"] == 332 and env.currentRun["special"]["console"] ~= nil and text == env.zoneTbl["special"]["console"]["emote"]) then -- Is SSC
                env.currentRun["special"]["console"]["current"] = env.currentRun["special"]["console"]["current"] + 1;
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        end
    elseif (e == "OC_SPLITS_NEW_AREA") then
        local run = select(1, ...);
        if (run ~= nil and not UnitIsGhost("player")) then
            local zoneId = C_Map.GetBestMapForUnit("player");
            speedrunTimer.setupRunState(env, zoneId, false);
            WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
        end
    elseif (e == "OC_SPLITS_FORCE_RESET") then
        local run = select(1, ...);
        if (run ~= nil) then
            local zoneId = C_Map.GetBestMapForUnit("player");
            speedrunTimer.setupRunState(env, zoneId, true);
            WeakAuras.ScanEvents("OC_SPLITS_UPDATE", true);
        end
    elseif (e == "OC_SPLITS_FORCE_RESET_RAID") then
        -- Send Data Event To Raid for OC_SPLITS_FORCE_RESET
        local data = {
            ["id"] = "OC_SPLITS_FORCE_RESET",
            ["forced"] = true,
        }
        -- Send Data
        wa.SendData(data, "RAID");
    elseif (e == "OC_SPLITS_UPDATE") then
        local forced = select(1, ...);
        if (forced ~= nil) then
            if (forced) then
                for k, v in pairs(s) do
                    s[k] = { ["show"] = true, ["changed"] = true };
                end
            end
            if (env.runLoaded) then
                -- Make sure this isn't from WA's Closing
                local curRun = env.currentRun;
                local complete = true;
                
                for key, info in pairs(curRun["special"]) do
                    if (s[key] == nil or info["current"] ~= s[key]["value"]) then
                        local specialTbl = env.zoneTbl["special"][key];
                        s[key] = {
                            ["show"] = true,
                            ["changed"] = true,
                            ["progressType"] = "static",
                            ["name"] = info["name"],
                            ["index"] = info["order"] + 1,
                            ["value"] = info["current"],
                            ["total"] = info["total"],
                            ["displayId"] = specialTbl["displayId"],
                            ["displayTime"] = bTime,
                            ["isPositive"] = false,
                            ["isNegative"] = false,
                            ["isTimer"] = false,
                            ["isBoss"] = false,
                            ["isTrash"] = false,
                            ["isSpecial"] = true,
                        } 
                    end
                end
                
                for key, info in pairs(curRun["bosses"]) do
                    if (s[key] == nil or info["current"] ~= s[key]["value"]) then
                        local bossTbl = env.zoneTbl["bosses"][key];
                        local bTime = "?"
                        s[key] = {
                            ["show"] = true,
                            ["changed"] = true,
                            ["progressType"] = "static",
                            ["name"] = info["name"],
                            ["index"] = info["order"] + 1 + curRun["totalSpecials"],
                            ["value"] = info["current"],
                            ["total"] = info["total"],
                            ["displayId"] = bossTbl["displayId"],
                            ["isTimer"] = false,
                            ["isBoss"] = true,
                            ["isTrash"] = false,
                            ["isSpecial"] = false,
                        } 
                        
                        if (info["current"] == 1) then
                            local duration = info["completeTime"] - curRun["startTime"];
                            bTime = string.format("%s", speedrunTimer.timeToString(duration));
                            s[key]["isPositive"] = true;
                            
                            if (env.splits["bosses"] ~= nil) then
                                local completeTime = env.splits["bosses"][key]
                                if (duration > completeTime) then
                                    s[key]["isPositive"] = false;
                                    s[key]["isNegative"] = true;
                                    bTime = string.format("%s (-%s)", bTime, speedrunTimer.timeToString(duration - completeTime));
                                else
                                    bTime = string.format("%s (+%s)", bTime, speedrunTimer.timeToString(completeTime - duration));
                                end
                            end
                            
                            s[key]["displayTime"] = bTime;
                        end
                    end
                    
                    if (info["current"] < 1) then
                        complete = false;
                    end
                end
                
                for key, info in pairs(curRun["trash"]) do
                    local trashTbl = env.zoneTbl["trash"][key];
                    -- env.config.hideCompleteTrash
                    -- if (info["current"] >= info["total"]) then
                    -- Will need to handle any problems with order (does it matter if we skip, ex) 1 -> 2 -> 4
                    if (env.config.hideCompleteTrash and info["current"] >= info["total"]) then
                        s[key] = {
                            ["show"] = false,
                            ["changed"] = true,
                        } 
                    else
                        complete = false;
                        s[key] = {
                            ["show"] = true,
                            ["changed"] = true,
                            ["progressType"] = "static",
                            ["name"] = info["name"],
                            ["index"] = info["order"] + 1 + curRun["totalBosses"] + curRun["totalSpecials"],
                            ["value"] = info["current"],
                            ["total"] = info["total"],
                            ["displayId"] = trashTbl["displayId"],
                            ["isTimer"] = false,
                            ["isBoss"] = false,
                            ["isTrash"] = true,
                            ["isSpecial"] = false,
                        } 
                    end
                end
                
                if (complete and curRun["endTime"] == nil) then
                    speedrunTimer.endRun(env);
                end
                
                if (s["timer"] == nil or s["timer"]["progressType"] == nil
                    or (s["timer"]["value"] == 0 and curRun["startTime"] ~= nil) 
                    or (s["timer"]["progressType"] == "timed" and curRun["endTime"] ~= nil)
                ) then
                    s["timer"] = {
                        ["show"] = true,
                        ["changed"] = true,
                        ["index"] = 1,
                        ["name"] = env.zoneTbl["zoneName"],
                        ["displayId"] = env.zoneTbl["zoneIcon"],
                        ["icon"] = "Interface\\AddOns\\OverclockTools\\Assets\\logo.tga",
                        ["isTimer"] = true,
                        ["isBoss"] = false,
                        ["isTrash"] = false,
                        ["isSpecial"] = false,
                    }
                    
                    if (curRun["startTime"] == nil or curRun["endTime"] ~= nil) then
                        s["timer"]["progressType"] = "static";
                        if (curRun["startTime"] == nil) then
                            s["timer"]["value"] = 0;
                            s["timer"]["total"] = 60*60;
                            -- Get End Time From Splits
                            s["timer"]["startFormatted"] = "00:00";
                            -- Calculate From End Time
                            s["timer"]["endFormatted"] = "60:00";
                        else
                            local runTime = curRun["endTime"] - curRun["startTime"];
                            local runTimeFormatted = speedrunTimer.timeToString(runTime);
                            -- If Splits are available, total and endFormatted should be based on splits
                            s["timer"]["value"] = runTime;
                            s["timer"]["total"] = runTime;
                            s["timer"]["startFormatted"] = runTimeFormatted;
                            s["timer"]["endFormatted"] = runTimeFormatted;
                        end
                    else
                        local endTime = 60 * 60;
                        if (env.splits["runTime"] ~= nil) then
                            endTime = env.splits["runTime"];
                        end
                        
                        s["timer"]["progressType"] = "timed";
                        s["timer"]["autoHide"] = false;
                        s["timer"]["startTime"] = curRun["startTime"];
                        s["timer"]["lastUpdate"] = nil;
                        s["timer"]["formatted"] = speedrunTimer.timeToString(GetTime() - curRun["startTime"]);
                        s["timer"]["expirationTime"] = curRun["startTime"] + endTime;
                        s["timer"]["duration"] = endTime;
                        -- Render End Time in Formatted if Available from Splits
                        -- additionalProgress when it goes over?
                    end
                end
            else
                for k, info in pairs(s) do
                    s[k] = { ["show"] = false, ["updated"] = true };
                end
            end    
            
            return true;
        end
    end
end

speedrunTimer.enhanceZones = function(env, zones)
    for zoneId, info in pairs(zones) do
        info["zoneId"] = zoneId;
        info["interactables"] = {};
        
        if (zoneId == 334 and env.config.tk.bossesOnly) then
            info["trash"] = {};
        end
        
        for key, bossInfo in pairs(info["bosses"]) do
            info["interactables"][bossInfo["id"]] = key;
        end
        
        for key, trashInfo in pairs(info["trash"]) do
            for trashId, _ in pairs(trashInfo["ids"]) do
                info["interactables"][trashId] = key;
            end
        end
        
        if (zoneId == 332 and env.config.ssc.bossStart) then
            local bossIds = {};
            for key, bossInfo in pairs(info["bosses"]) do
                bossIds[bossInfo["id"]] = true;
            end
            info["starters"] = bossIds;
        end
    end
end

speedrunTimer.timeToString = function(t)
    local tFloor = math.floor(t/60);
    local mins = string.format("%d", tFloor);
    if (tFloor < 10) then
        mins = string.format("0%d", tFloor);
    end
    local seconds = t - (tFloor * 60);
    if (seconds < 10) then
        seconds = string.format("0%d", seconds);
    else
        seconds = string.format("%d", seconds);
    end
    return string.format("%s:%s", mins, seconds); 
end

speedrunTimer.loadZone = function(zoneId)
    return zonesDb[zoneId];    
end

speedrunTimer.setupRunState = function(env, zoneId, forced)
    local zoneTbl = speedrunTimer.loadZone(zoneId);
    if (zoneTbl ~= nil) then
        local backupLoaded = false;
        speedrunTimer.resetState(env, false, nil);
        
        if (not forced) then
            local run = wa.GetData(currentRunKey);
            local zone = wa.GetData(currentZoneKey);
            
            if (run ~= nil and zone ~= nil and zone["zoneId"] == zoneId) then
                backupLoaded = true;
                env.currentRun = run;
                env.zoneTbl = zone;
                speedrunTimer.loadSplits(env, zoneId);
                env.runLoaded = true;
            end
        end
        
        if (not backupLoaded) then
            local t = {
                ["startTime"] = nil,
                ["endTime"] = nil,
                ["bosses"] = {},
                ["trash"] = {},
                ["special"] = {},
                ["bossIds"] = {},
                ["trashIds"] = {},
                ["totalBosses"] = 0,
                ["totalSpecials"] = 0,
            };
            
            for key, info in pairs(zoneTbl["special"]) do
                t["special"][key] = {
                    ["name"] = info["name"],
                    ["order"] = info["order"],
                    ["current"] = 0,
                    ["total"] = info["amount"],
                }
                
                t["totalSpecials"] = t["totalSpecials"] + 1;
            end
            
            for key, info in pairs(zoneTbl["bosses"]) do
                local id = info["id"];
                t["bossIds"][id] = true;
                t["bosses"][key] = {
                    ["name"] = info["name"],
                    ["order"] = info["order"],
                    ["current"] = 0,
                    ["total"] = 1,
                    ["completeTime"] = nil,
                }
                t["totalBosses"] = t["totalBosses"] + 1;
            end
            
            for key, info in pairs(zoneTbl["trash"]) do
                t["trash"][key] = {
                    ["name"] = info["name"],
                    ["order"] = info["order"],
                    ["current"] = 0,
                    ["total"] = info["amount"],                
                }
                
                for id, enabled in pairs(info["ids"]) do
                    if (enabled) then
                        t["trashIds"][id] = key;
                    end 
                end
            end
            
            env.currentRun = t;
            env.zoneTbl = zoneTbl;
            env.splits = {};
            env.runLoaded = true;
            
            wa.SaveData(currentRunKey, t);
            wa.SaveData(currentZoneKey, zoneTbl);
            speedrunTimer.loadSplits(env, zoneId);
        end
        return true;
    else
        -- Probably should force reset if your in a valid zone, and the instance id is different
        -- Maybe reset local state here, force reset if your in valid zone and id doesn't match (and setup new state)
        speedrunTimer.resetState(env, true, nil);
        return false;
    end
end

speedrunTimer.loadSplits = function(env, zoneId)
    local splits = wa.GetData(splitsKey);
    if (splits ~= nil and splits[zoneId] ~= nil) then
        env.splits = splits[zoneId];
    end
end

speedrunTimer.backupCurrentRun = function(run)
    wa.SaveData(currentRunKey, run);
end

speedrunTimer.endRun = function(env)
    if (env.runLoaded) then
        local curRun = env.currentRun
        curRun["endTime"] = GetTime();
        
        local complete = true;
        
        local splits = {
            ["zoneId"] = env.zoneTbl["zoneId"],
            ["bosses"] = {},
            ["runTime"] = curRun["endTime"] - curRun["startTime"],
            ["logicVersion"] = logicVersion,
            ["version"] = env.zoneTbl["version"],
        };
        
        for key, info in pairs(curRun["bosses"]) do
            if (info["completeTime"] == nil) then
                complete = false;
                break;
            end
            
            splits["bosses"][key] = info["completeTime"] - curRun["startTime"];
        end
        
        for key, info in pairs(curRun["trash"]) do
            if (info["current"] < info["total"]) then
                complete = false;
                break;
            end
        end
        
        if (complete and octPresent and (env.splits["runTime"] == nil or env.splits["runTime"] > splits["runTime"])) then
            -- Save Backup
            local splitsDb = wa.GetData(splitsKey);
            if (splitsDb == nil) then
                splitsDb = {};
            end
            splitsDb[env.zoneTbl["zoneId"]] = splits;
            wa.SaveData(splitsKey, splitsDb);
        end 
    end
    
end 

speedrunTimer.getNpcIdFromGUID = function(guid)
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

speedrunTimer.customText = function(env)
    local now = GetTime();
    if (env.state.isTimer and env.state.startTime ~= nil) then
        if (env.state.lastUpdate == nil or env.state.lastUpdate + 0.2 < now) then
            env.state.lastUpdate = now;
            env.state.formatted = speedrunTimer.timeToString(now - env.state.startTime);
        end
        
        if (env.state.formatted ~= nil) then
            return env.state.formatted;
        end
    end
    
    return "";
end

wa.RegisterLogic(speedrunTimer);