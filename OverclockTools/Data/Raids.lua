local oct = OverclockTools;
local data = oct.Data;

local Raids = {};

Raids.Zone = {
    [532] = "Karazhan",
    [565] = "Gruul's Lair",
    [544] = "Magtheridon's Lair",
    [548] = "Serpentshrine Cavern",
    [550] = "Tempest Keep",
    [534] = "Mount Hyjal",
    [564] = "Black Temple",
    [568] = "Zul'Aman",
    [580] = "Sunwell Plateu",
    [603] = "Ulduar",
    [649] = "Trial of the Grand Crusader",
    [631] = "Icecrown Citadel",
}

Raids.Order = {
    [1] = 532,
    [2] = 565,
    [3] = 544,
    [4] = 548,
    [5] = 550,
    [6] = 534,
    [7] = 564,
    [8] = 568,
    [9] = 580,
    [10] = 603,
    [11] = 649,
    [12] = 631,
}

data.Raids = Raids;