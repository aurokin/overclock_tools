local LSM = LibStub:GetLibrary("LibSharedMedia-3.0");
local soundFolder = "Interface\\Addons\\OverclockTools\\Assets\\Sounds\\";

local buildSoundPath = function(soundFolder, soundFileName)
    return string.format("%s%s", soundFolder, soundFileName);
end

LSM:Register("sound", "OCT Double Shine", buildSoundPath(soundFolder, "double_shine.mp3"));
LSM:Register("sound", "OCT Get Milk Darkness", buildSoundPath(soundFolder, "getmilk_darkness.mp3"));
LSM:Register("sound", "OCT Super Metroid Low HP", buildSoundPath(soundFolder, "smetroid_lowhp.mp3"));
LSM:Register("sound", "OCT Super Metroid Enemy Shot", buildSoundPath(soundFolder, "smetroid_enemy_shot.mp3"));
LSM:Register("sound", "OCT Super Metroid Door Open", buildSoundPath(soundFolder, "smetroid_door_open.mp3"));
LSM:Register("sound", "OCT Super Metroid UI Switch", buildSoundPath(soundFolder, "smetroid_ui_switch.mp3"));
LSM:Register("sound", "OCT Super Metroid Beam Charge Start", buildSoundPath(soundFolder, "smetroid_beam_charge_start.mp3"));
LSM:Register("sound", "OCT SMW Item Get", buildSoundPath(soundFolder, "smw_item_get.mp3"));
LSM:Register("sound", "OCT SMW Jump", buildSoundPath(soundFolder, "smw_jump.mp3"));
LSM:Register("sound", "OCT SMW Spin", buildSoundPath(soundFolder, "smw_spin.mp3"));
LSM:Register("sound", "OCT SMW 1up", buildSoundPath(soundFolder, "smw_1up.mp3"));
LSM:Register("sound", "OCT PM Alert", buildSoundPath(soundFolder, "pm_alert.mp3"));
LSM:Register("sound", "OCT PM Chime", buildSoundPath(soundFolder, "pm_chime.mp3"));