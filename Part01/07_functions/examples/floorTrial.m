function [y,hit] = floorTrial(x,t)
    if t == 0
        t = 2;
    end
    y = x;
    if x >= t
        return
    end
    y = t;
    hit = true;
end
