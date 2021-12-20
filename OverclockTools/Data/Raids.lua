local oct = OverclockTools;
local data = oct.Data;

local Raids = {};

Raids.Zone = {
    [350] = "Karazhan",
    [330] = "Gruul's Lair",
    [331] = "Magtheridon's Lair",
    [332] = "Serpentshrine Cavern",
    [334] = "Tempest Keep",
    [329] = "Mount Hyjal",
    [339] = "Black Temple",
    [333] = "Zul'Aman",
    [335] = "Sunwell Plateu",
}

Raids.Order = {
    [1] = 350,
    [2] = 330,
    [3] = 331,
    [4] = 332,
    [5] = 334,
    [6] = 329,
    [7] = 339,
    [8] = 333,
    [9] = 335
}

data.Raids = Raids;