function [y,hit] = floorFlag(x,t)
    if nargin < 2
        t = 2;
    end
    y = x;
    hit = false;
    if x >= t
        return
    end
    y = t;
    hit = true;
end
