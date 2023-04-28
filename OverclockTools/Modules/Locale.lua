local oct = OverclockTools;
local cache = oct.Cache;
local state = oct.State;
local util = oct.Utility;
local Locale = {};

state.l = nil;

local data = {
    ["enUS"] = {
        ["ulduar_fl_turrets_up"] = "Orbital countermeasures enabled",
        ["ulduar_thorim_p2"] = "Impertinent whelps, you dare challenge me atop my pedestal? I will crush you myself!",
        ["ulduar_thorim_p2_short"] = "frigid death",
        ["ulduar_freya_tree_spawn"] = "Lifebinder's Gift",
        ["ulduar_mimiron_p1_start"] = "Now, why would you go and do something like that?",
        ["ulduar_mimiron_p1_end"] = "WONDERFUL! Positively marvelous results!",
        ["ulduar_mimiron_p2_end"] = "Thank you, friends! Your efforts have yielded some fantastic data!",
        ["ulduar_yogg_cloud"] = "begins to boil upon touching",
        ["ulduar_yogg_p2_start"] = "BOW DOWN BEFORE THE GOD OF DEATH!",
        ["ulduar_yogg_p2_portals"] = "Portals open into",
        ["ulduar_yogg_p3_start"] = "Look upon the true face of death",
        ["ulduar_algalon_start"] = "All possible results for this encounter have been calculated.",
    },
    ["koKR"] = {
        ["ulduar_fl_turrets_up"] = "궤도적 방어 장치 활성화",
        ["ulduar_thorim_p2"] = "건방진 젖먹이 같으니... 감히 여기까지 기어올라와 내게 도전해? 내 손으로 쓸어버리겠다!",
        ["ulduar_thorim_p2_short"] = "싸늘한 죽음",
        ["ulduar_freya_tree_spawn"] = "생명의 어머니의 선물",
        ["ulduar_mimiron_p1_start"] = "아니, 대체 왜 그런 짓을 한 게지?",
        ["ulduar_mimiron_p1_end"] = "멋지군! 참으로 경이적인 결과야!",
        ["ulduar_mimiron_p2_end"] = "고맙다, 친구들! 너희 덕분에 멋진 자료를 좀 얻었어!",
        ["ulduar_yogg_cloud"] = "건드리자 불길한 구름이 일렁이기 시작합니다!",
        ["ulduar_yogg_p2_start"] = "죽음의 신 앞에 무릎을 꿇어라!",
        ["ulduar_yogg_p2_portals"] = "요그사론의 마음속으로 가는 차원문이 열립니다!",
        ["ulduar_yogg_p3_start"] = "죽음의 진정한 얼굴을 보아라!",
        ["ulduar_algalon_start"] = "이 전투에서 가능한 결말은 모두 계산되었다.",
    }
}
local default = "enUS";

Locale.getMsg = function(key, defaultMsg)
    if (state.l == nil) then
        local locale = GetLocale();
        if (data[locale] == nil) then
            locale = default;
        end

        state.l = data[locale];
    end

    local msg = state.l[key];
    if (msg == nil) then
        msg = data[default][key];

        if (msg == nil) then
            if (defaultMsg ~= nil) then
                return defaultMsg;
            end
            return "";
        end
    end

    return msg;
end

oct.Modules.Locale = Locale;