function [r,ok] = ratioFlag(x,d)
    r = 0;
    ok = false;
    if d == 0
        return
    end
    r = x / d;
    ok = true;
end
