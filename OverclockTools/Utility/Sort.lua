local oct = OverclockTools;
local util = oct.Utility;
local SortUtil = {};

SortUtil.compare = function(a, b, asc)
    if (asc) then
        return a <= b;
    else
        return a >= b;
    end
end

SortUtil.getValue = function(a, asc, flipStatic)
    if (a.expirationTime ~= nil) then
        local expT = a.expirationTime;
        if (not asc) then
            return expT * 0.000001; 
        end
        return expT;
    elseif (a.value ~= nil and a.total ~= nil) then
        local per = a.value / a.total;
        
        if (flipStatic) then
            return 1 - per;
        end
        
        return per;
    else
        return nil;
    end 
end

SortUtil.sortMixedGroup = function(a, b, asc, flipStatic)
    local x = SortUtil.getValue(a.region.state, asc, flipStatic);
    local y = SortUtil.getValue(b.region.state, asc, flipStatic);

    return SortUtil.compare(x, y, asc);
end
    
util.SortUtil = SortUtil;