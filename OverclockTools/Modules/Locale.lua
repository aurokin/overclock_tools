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
        ["togc_start"] = "Welcome, champions! You have heard the call of the Argent Crusade and you have boldly answered! It is here, in the Crusaders' Coliseum, that you will face your greatest challenges. Those of you who survive the rigors of the coliseum will join the Argent Crusade on its march to Icecrown Citadel.",
        ["togc_nb_p1_start"] = "Hailing from the deepest, darkest caverns of the Storm Peaks, Gormok the Impaler! Battle on, heroes!",
        ["togc_nb_p2_start"] = "Steel yourselves, heroes, for the twin terrors, Acidmaw and Dreadscale, enter the arena!",
        ["togc_nb_p3_start"] = "The air itself freezes with the introduction of our next combatant, Icehowl! Kill or be killed, champions!",
        ["togc_lj_p1_start"] = "Grand Warlock Wilfred Fizzlebang will summon forth your next challenge. Stand by for his entry.",
        ["togc_fc_p1_start"] = "Our honor has been besmirched! They make wild claims and false accusations against us. I demand justice! Allow my champions to fight in place of your knights, Tirion. We challenge the Horde!",
        ["togc_vt_p1_start"] = "Only by working together will you overcome the final challenge. From the depths of Icecrown come two of the Scourge's most powerful lieutenants: fearsome val'kyr, winged harbingers of the Lich King!",
        ["togc_anub_rp"] = "A mighty blow has been dealt to the Lich King!",
        ["togc_anub_burrow"] = "burrows into the ground",
        ["togc_anub_unburrow"] = "emerges from the ground"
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
        ["togc_start"] = "어서 오게, 용사들이여! 은빛십자군의 부름에 담대히 응한 모두를 환영하네! 바로 이곳, 십자군 원형경기장에서 살아남는 자는 은빛십자군의 일원이 되어 얼음왕관 성채로 진군해 나갈 걸세.",
        ["togc_nb_p1_start"] = "폭풍우 봉우리의 가장 깊고 어두운 동굴에서 온, 꿰뚫는 자 고르목일세! 영웅들이여, 전투에 임하게!",
        ["togc_nb_p2_start"] = "마음을 단단히 먹게, 영웅들이여. 두배의 공패, 산성아귀와 공포비늘이 투기장으로 들어온다네!",
        ["togc_nb_p3_start"] = "다음은, 소개하는 순간 공기마저 얼어붙게 하는 얼음울음일세! 죽이지 않으면 죽을 걸세, 용사들이여!",
        ["togc_lj_p1_start"] = "대흑마법사 윌프레드 피즐뱅이 다음 상대를 소환할 걸세. 기다리고 있게나.",
        ["togc_fc_p1_start"] = "우리의 명예는 짓밟혔다! 호드는 말도 안되는 주장을 하며 거짓으로 우리를 비난했다! 나는 정의를 원한다! 티리온 경, 나의 용사들이 그대의 기사를 대신하여 싸우게 하시오. 우리는 호드에 도전할 것이오!",
        ["togc_vt_p1_start"] = "함께 힘을 모아야만 마지막 도전을 이겨낼 수 있네. 얼음왕관 심연에서 가장 강력한 스컬지 대리인 둘이 왔네. 무시무시한 발키르, 날개를 단 리치 왕의 전령일세!",
        ["togc_anub_rp"] = "리치 왕에게 큰 타격을 주었군!",
        ["togc_anub_burrow"] = "아눕아락이 땅속으로 숨어버립니다!",
        ["togc_anub_unburrow"] = "아눕아락이 땅속에서 모습을 드러냅니다!",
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